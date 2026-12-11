package handlers

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/antonkosenko/time-of-life/backend/internal/ratelimit"
)

// requestOTPWithLanguage is the shared OTP-request helper with an explicit
// Accept-Language header (empty = header absent).
func requestOTPWithLanguage(t *testing.T, h *Handler, email, header string) *httptest.ResponseRecorder {
	t.Helper()
	body, _ := json.Marshal(map[string]string{"email": email})
	req := httptest.NewRequest(http.MethodPost, "/api/v1/auth/otp/request", bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	if header != "" {
		req.Header.Set("Accept-Language", header)
	}
	w := httptest.NewRecorder()
	h.RequestOTP(w, req)
	return w
}

// TestRequestOTP_RussianEmail_RedCheck is the task 1.2 failing regression:
// an OTP request carrying Accept-Language: ru must yield a Russian subject
// and body. It failed on the previous English-only copy.
func TestRequestOTP_RussianEmail_RedCheck(t *testing.T) {
	store := newTestStore(t)
	sender := &captureSender{}
	h := newTestHandlerWithDependencies(t, store, nil, sender)

	w := requestOTPWithLanguage(t, h, "ivan@example.com", "ru")
	if w.Code != http.StatusAccepted {
		t.Fatalf("expected 202, got %d", w.Code)
	}
	if len(sender.messages) != 1 {
		t.Fatalf("expected one OTP email, got %d", len(sender.messages))
	}
	msg := sender.messages[0]
	if strings.Contains(msg.Subject, "verification code") || msg.Subject == "Your verification code" {
		t.Errorf("expected Russian subject, got English %q", msg.Subject)
	}
	if !strings.Contains(msg.Text, "код") && !strings.Contains(msg.Text, "Код") {
		t.Errorf("expected Russian text body, got: %q", msg.Text)
	}
	if !strings.Contains(msg.HTML, "код") && !strings.Contains(msg.HTML, "Код") {
		t.Errorf("expected Russian HTML body, got: %q", msg.HTML)
	}
}

// TestRequestOTP_LanguageSelection pins the endpoint policy: exact
// case-insensitive match, highest positive q, header-order ties, no
// script/region inference, wildcard/q=0/malformed ignored, English
// fallback — always 202, never a new 4xx for the header.
func TestRequestOTP_LanguageSelection(t *testing.T) {
	tests := []struct {
		name       string
		header     string
		wantMarker string // distinctive subject fragment; "" asserts English
	}{
		{"missing header", "", "Your verification code"},
		{"german", "de", "Einmalcode"},
		{"case-insensitive", "PT-BR", "código de verificação"},
		{"highest q wins", "fr;q=0.5, ja;q=0.9", "確認コード"},
		{"tie keeps header order", "fr, ja", "code de vérification"},
		{"delta example", "zh-Hant, pt-br;q=0.9, es-419;q=0.7, zh-Hans;q=0", "código de verificação"},
		{"zh-Hant is not zh-Hans", "zh-Hant", "Your verification code"},
		{"pt-PT is not pt-BR", "pt-PT", "Your verification code"},
		{"wildcard only", "*", "Your verification code"},
		{"q=0 only", "de;q=0", "Your verification code"},
		{"malformed", "de;q=nope", "Your verification code"},
		{"malformed falls through", "de;q=nope, nl", "verificatiecode"},
		{"bare q param ineligible", "de;q", "Your verification code"},
		{"bare param falls through", "de;q, nl", "verificatiecode"},
		{"out-of-range q cannot outrank", "en;q=1.5, de", "Einmalcode"},
		{"unsupported", "xx-YY", "Your verification code"},
		{"korean", "ko", "확인 코드"},
		{"greek", "el", "κωδικός"},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			store := newTestStore(t)
			sender := &captureSender{}
			h := newTestHandlerWithDependencies(t, store, nil, sender)

			w := requestOTPWithLanguage(t, h, "user@example.com", tc.header)
			if w.Code != http.StatusAccepted {
				t.Fatalf("expected 202, got %d", w.Code)
			}
			if len(sender.messages) != 1 {
				t.Fatalf("expected one OTP email, got %d", len(sender.messages))
			}
			if !strings.Contains(sender.messages[0].Subject, tc.wantMarker) {
				t.Errorf("header %q: expected subject containing %q, got %q",
					tc.header, tc.wantMarker, sender.messages[0].Subject)
			}
			// The emailed code still verifies: localization changes copy only.
			w = verifyOTP(t, h, "user@example.com", capturedOTP(t, sender))
			if w.Code != http.StatusOK {
				t.Errorf("localized email code must verify, got %d", w.Code)
			}
		})
	}
}

// TestRequestOTP_ReviewAddressSuppressesLocalizedMail pins that the enabled
// App Review branch stays send-less whatever hint it carries.
func TestRequestOTP_ReviewAddressSuppressesLocalizedMail(t *testing.T) {
	store := newTestStore(t)
	user := mustCreateVerifiedUser(t, store, "reviewer@example.com")
	cfg, _ := reviewFixture(t, user)
	sender := &captureSender{}
	h := newReviewHandler(t, store, sender, cfg)

	w := requestOTPWithLanguage(t, h, "reviewer@example.com", "ru")
	if w.Code != http.StatusAccepted {
		t.Fatalf("expected 202, got %d", w.Code)
	}
	if len(sender.messages) != 0 {
		t.Errorf("review branch must send no mail, got %d messages", len(sender.messages))
	}
}

// TestRequestOTP_RateLimitKeyIgnoresLanguage pins that the hint does not
// widen the rate-limit key: with a one-shot bucket, a second request for
// the same email in another language is still limited.
func TestRequestOTP_RateLimitKeyIgnoresLanguage(t *testing.T) {
	store := newTestStore(t)
	sender := &captureSender{}
	h := newTestHandlerWithDependencies(t, store, nil, sender)
	h.rateLimiter.OTPRequest = ratelimit.NewTokenBucket(1, 1, time.Minute)

	w := requestOTPWithLanguage(t, h, "limited@example.com", "ru")
	if w.Code != http.StatusAccepted {
		t.Fatalf("expected 202, got %d", w.Code)
	}
	w = requestOTPWithLanguage(t, h, "limited@example.com", "de")
	if w.Code != http.StatusTooManyRequests {
		t.Errorf("expected 429 (language must not widen the key), got %d", w.Code)
	}
}

// TestRequestOTP_LanguagePreservesEnumerationClosure pins that the hint
// changes nothing about the enumeration-closed contract: invalid email is
// still 400 with no mail, valid email is 202 with the same envelope.
func TestRequestOTP_LanguagePreservesEnumerationClosure(t *testing.T) {
	store := newTestStore(t)
	sender := &captureSender{}
	h := newTestHandlerWithDependencies(t, store, nil, sender)

	w := requestOTPWithLanguage(t, h, "not-an-email", "ru")
	if w.Code != http.StatusBadRequest {
		t.Errorf("expected 400 for invalid email, got %d", w.Code)
	}
	if len(sender.messages) != 0 {
		t.Errorf("invalid email must send no mail, got %d messages", len(sender.messages))
	}

	w = requestOTPWithLanguage(t, h, "fresh@example.com", "not-a-language")
	if w.Code != http.StatusAccepted {
		t.Errorf("expected 202, got %d", w.Code)
	}
	var resp map[string]string
	if err := json.NewDecoder(w.Body).Decode(&resp); err != nil {
		t.Fatalf("decode response: %v", err)
	}
	if resp["status"] != "accepted" {
		t.Errorf("expected accepted envelope, got %v", resp)
	}
}
