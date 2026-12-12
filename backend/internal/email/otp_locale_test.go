package email

import (
	"context"
	"strings"
	"testing"
)

// TestOTPCatalog_CoversShippedLocales pins the full catalog: every shipped
// iOS locale resolves to a complete, non-English-colliding message with the
// code alone on its own plain-text line.
func TestOTPCatalog_CoversShippedLocales(t *testing.T) {
	t.Parallel()

	want := map[string]bool{}
	for _, locale := range supportedOTPLocales() {
		if _, ok := otpCatalog[locale]; !ok {
			t.Fatalf("supported locale %q is missing from otpCatalog", locale)
		}
		want[locale] = true
	}
	for locale := range otpCatalog {
		if !want[locale] {
			t.Fatalf("otpCatalog key %q is missing from supportedOTPLocales", locale)
		}
	}

	seenSubjects := map[string]string{}
	for _, locale := range supportedOTPLocales() {
		msg := NewOTPMessageForLocale("user@example.com", "012345", locale)

		if msg.Subject == "" {
			t.Errorf("%s: empty subject", locale)
		}
		if msg.Text == "" || msg.HTML == "" {
			t.Errorf("%s: both bodies must be non-empty", locale)
		}
		if prev, dup := seenSubjects[msg.Subject]; dup {
			t.Errorf("subject %q shared by %s and %s — each locale needs its own copy", msg.Subject, prev, locale)
		} else {
			seenSubjects[msg.Subject] = locale
		}

		// Leading zero preserved, code alone on its own plain-text line.
		found := false
		for _, line := range strings.Split(msg.Text, "\n") {
			if line == "012345" {
				found = true
			}
			if strings.Contains(line, "012345") && strings.TrimSpace(line) != "012345" {
				t.Errorf("%s: code shares a text line %q — must stand alone", locale, line)
			}
		}
		if !found {
			t.Errorf("%s: code 012345 not alone on its own text line, got: %q", locale, msg.Text)
		}
		if !strings.Contains(msg.HTML, "012345") {
			t.Errorf("%s: code missing from HTML body", locale)
		}
	}
}

// TestOTPCatalog_NoExpiryWording guards the design decision: the email never
// states a TTL, so no locale copy may mention minutes or expiry.
func TestOTPCatalog_NoExpiryWording(t *testing.T) {
	t.Parallel()

	markers := []string{"expir", "valid", "minute", "10m", "TTL", "мин", "有效", "有効", "유효", "λήξ"}
	for _, locale := range supportedOTPLocales() {
		msg := NewOTPMessageForLocale("user@example.com", "482103", locale)
		joined := msg.Subject + "\n" + msg.Text + "\n" + msg.HTML
		for _, m := range markers {
			if strings.Contains(strings.ToLower(joined), strings.ToLower(m)) {
				t.Errorf("%s: copy mentions expiry/TTL %q in %q", locale, m, joined)
			}
		}
	}
}

// TestResolveOTPLocale_Matrix pins the header-matching policy: exact
// case-insensitive catalog matches, highest positive q, ties in header
// order, no script/region inference, wildcard/q=0/malformed ignored,
// English fallback — never an error.
func TestResolveOTPLocale_Matrix(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name   string
		header string
		want   string
	}{
		{"missing", "", "en"},
		{"simple ru", "ru", "ru"},
		{"case-insensitive", "PT-br", "pt-BR"},
		{"uppercase region", "ZH-HANS", "zh-Hans"},
		{"highest q wins", "fr;q=0.5, ru;q=0.9", "ru"},
		{"default q is 1", "fr;q=0.9, ru", "ru"},
		{"tie keeps header order", "ru, fr", "ru"},
		{"tie with equal q", "fr;q=0.8, ru;q=0.8", "fr"},
		{"delta example", "zh-Hant, pt-br;q=0.9, es-419;q=0.7, zh-Hans;q=0", "pt-BR"},
		{"zh-Hant is not zh-Hans", "zh-Hant", "en"},
		{"pt-PT is not pt-BR", "pt-PT", "en"},
		{"wildcard ignored", "*, ru;q=0", "en"},
		{"wildcard with eligible match", "*, ru", "ru"},
		{"q=0 ignored", "ru;q=0", "en"},
		{"q=0 falls through", "ru;q=0, fr;q=0.5", "fr"},
		{"unsupported", "xx-YY", "en"},
		{"malformed q", "ru;q=abc", "en"},
		{"malformed q falls through", "ru;q=abc, fr", "fr"},
		{"out-of-range q ignored", "ru;q=1.5", "en"},
		{"out-of-range q cannot outrank", "en;q=1.5, ru", "ru"},
		{"infinite q ignored", "ru;q=+Inf", "en"},
		{"NaN q ignored", "ru;q=NaN", "en"},
		{"negative q ignored", "ru;q=-0.5", "en"},
		{"bare q param ineligible", "de;q", "en"},
		{"bare unknown param ineligible", "de;foo", "en"},
		{"bare param falls through", "de;q, fr", "fr"},
		{"garbage", "!!!", "en"},
		{"empty entries", " , , ru", "ru"},
		{"whitespace", "  ru  ", "ru"},
		{"params after q ignored", "ru;q=0.9;level=1", "ru"},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			if got := ResolveOTPLocale(tc.header); got != tc.want {
				t.Errorf("ResolveOTPLocale(%q) = %q, want %q", tc.header, got, tc.want)
			}
		})
	}
}

// TestNewOTPMessageForLocale_UnknownFallsBackToEnglish pins that an
// unmatched locale renders the complete English message.
func TestNewOTPMessageForLocale_UnknownFallsBackToEnglish(t *testing.T) {
	t.Parallel()

	msg := NewOTPMessageForLocale("user@example.com", "482103", "xx")
	en := NewOTPMessage("user@example.com", "482103")
	if msg != en {
		t.Errorf("unknown locale must render English, got %+v", msg)
	}
}

// TestSESSender_Send_PinsUTF8Charset pins explicit UTF-8 on the subject,
// text, and HTML content parts so localized copy survives transport.
func TestSESSender_Send_PinsUTF8Charset(t *testing.T) {
	t.Parallel()

	fake := &fakeSES{}
	s := &SESSender{client: fake, from: "noreply@example.com", logger: quietLogger()}

	msg := NewOTPMessageForLocale("user@example.com", "012345", "ru")
	if err := s.Send(context.Background(), msg); err != nil {
		t.Fatalf("Send returned error: %v", err)
	}
	simple := fake.input.Content.Simple
	if got := *simple.Subject.Charset; got != "UTF-8" {
		t.Errorf("subject charset = %q, want UTF-8", got)
	}
	if got := *simple.Body.Text.Charset; got != "UTF-8" {
		t.Errorf("text charset = %q, want UTF-8", got)
	}
	if simple.Body.Html == nil {
		t.Fatal("expected HTML body")
	}
	if got := *simple.Body.Html.Charset; got != "UTF-8" {
		t.Errorf("html charset = %q, want UTF-8", got)
	}
	// Non-ASCII subject and leading-zero code survive the fake intact.
	if !strings.Contains(*simple.Subject.Data, "код") && !strings.Contains(*simple.Subject.Data, "Код") {
		t.Errorf("expected Russian subject in SES input, got %q", *simple.Subject.Data)
	}
	if !strings.Contains(*simple.Body.Text.Data, "012345") {
		t.Errorf("expected leading-zero code in SES text, got %q", *simple.Body.Text.Data)
	}
}
