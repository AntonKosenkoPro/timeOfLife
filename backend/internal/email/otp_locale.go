package email

import (
	"math"
	"strconv"
	"strings"
)

// otpCopy is the per-locale OTP email copy: the subject line and the
// instruction line shown above the code. Both layouts are shared across
// locales (see NewOTPMessageForLocale); only these two strings vary.
// No expiry wording: the email never states a TTL.
type otpCopy struct {
	Subject     string
	Instruction string
}

// otpCatalog holds the complete OTP copy for every shipped Lifio app
// localization. Keys are exact BCP 47 tags as sent by iOS; matching is
// case-insensitive and exact only — zh-Hant never falls back to zh-Hans
// and pt-PT never falls back to pt-BR. Wording follows the app's auth
// vocabulary (otp.sentTo / validation.otp / error.invalid_otp) per locale.
var otpCatalog = map[string]otpCopy{
	"en": {
		Subject:     "Your verification code",
		Instruction: "Your verification code is:",
	},
	"ru": {
		Subject:     "Ваш код подтверждения",
		Instruction: "Ваш код подтверждения:",
	},
	"zh-Hans": {
		Subject:     "您的验证码",
		Instruction: "您的验证码是：",
	},
	"es-419": {
		Subject:     "Tu código de verificación",
		Instruction: "Tu código de verificación es:",
	},
	"pt-BR": {
		Subject:     "Seu código de verificação",
		Instruction: "Seu código de verificação é:",
	},
	"de": {
		Subject:     "Dein Einmalcode",
		Instruction: "Dein Einmalcode lautet:",
	},
	"el": {
		Subject:     "Ο κωδικός επαλήθευσής σας",
		Instruction: "Ο κωδικός επαλήθευσής σας είναι:",
	},
	"fr": {
		Subject:     "Votre code de vérification",
		Instruction: "Votre code de vérification est :",
	},
	"it": {
		Subject:     "Il tuo codice di verifica",
		Instruction: "Il tuo codice di verifica è:",
	},
	"ja": {
		Subject:     "あなたの確認コード",
		Instruction: "あなたの確認コード：",
	},
	"ko": {
		Subject:     "확인 코드",
		Instruction: "확인 코드는 다음과 같습니다:",
	},
	"nl": {
		Subject:     "Je verificatiecode",
		Instruction: "Je verificatiecode is:",
	},
}

// defaultOTPLocale is the fallback when the request carries no usable
// language hint.
const defaultOTPLocale = "en"

// supportedOTPLocales lists the catalog keys for coverage and documentation.
func supportedOTPLocales() []string {
	return []string{
		"en", "ru", "zh-Hans", "es-419", "pt-BR", "de",
		"el", "fr", "it", "ja", "ko", "nl",
	}
}

// ResolveOTPLocale selects the catalog key for an Accept-Language header
// value on otp/request. It is a best-effort hint, never negotiation:
// exact case-insensitive catalog matches only, highest positive quality
// weight wins (default 1, ties in header order). Wildcard ranges, zero
// weights, unsupported tags, and malformed entries never match; a missing
// or fully ineligible header yields English. It never fails — callers
// always get a usable locale, so the endpoint never 400s on this header.
// The raw header is never logged, stored, or reflected; only the selected
// key leaves this function.
func ResolveOTPLocale(header string) string {
	header = strings.TrimSpace(header)
	if header == "" {
		return defaultOTPLocale
	}
	best := ""
	bestQ := 0.0
	for _, part := range strings.Split(header, ",") {
		part = strings.TrimSpace(part)
		if part == "" {
			continue
		}
		tag, q := parseLanguageRange(part)
		if tag == "" || tag == "*" || strings.Contains(tag, "*") {
			continue
		}
		if q <= 0 {
			continue
		}
		if _, ok := lookupOTPCopy(tag); !ok {
			continue
		}
		if q > bestQ {
			bestQ = q
			best = tag
		}
	}
	if best == "" {
		return defaultOTPLocale
	}
	return canonicalOTPTag(best)
}

// parseLanguageRange splits one Accept-Language range ("pt-BR;q=0.9") into
// its tag and quality weight (default 1). A missing tag, a bare parameter
// ("de;q"), a malformed weight, or a NaN/Infinity/out-of-[0,1] weight
// yields q 0 so the entry never matches: weights outside 0..1 are not
// valid per RFC 9110, and a bare parameter makes the whole entry malformed
// (consistent with the documented ignore-malformed policy). Well-formed
// non-q parameters (";level=1") are tolerated for forward compatibility.
func parseLanguageRange(rangeStr string) (string, float64) {
	segments := strings.Split(rangeStr, ";")
	tag := strings.TrimSpace(segments[0])
	if tag == "" {
		return "", 0
	}
	q := 1.0
	for _, param := range segments[1:] {
		param = strings.TrimSpace(param)
		if param == "" {
			continue
		}
		name, value, found := strings.Cut(param, "=")
		if !found {
			return "", 0
		}
		if !strings.EqualFold(strings.TrimSpace(name), "q") {
			continue
		}
		parsed, err := strconv.ParseFloat(strings.TrimSpace(value), 64)
		if err != nil || math.IsNaN(parsed) || math.IsInf(parsed, 0) || parsed < 0 || parsed > 1 {
			return "", 0
		}
		q = parsed
	}
	return tag, q
}

// lookupOTPCopy reports the catalog entry for tag, case-insensitively.
func lookupOTPCopy(tag string) (otpCopy, bool) {
	if c, ok := otpCatalog[tag]; ok {
		return c, true
	}
	lowered := strings.ToLower(tag)
	for key, c := range otpCatalog {
		if strings.ToLower(key) == lowered {
			return c, true
		}
	}
	return otpCopy{}, false
}

// canonicalOTPTag returns the catalog's canonical key for a matched tag.
func canonicalOTPTag(tag string) string {
	if _, ok := otpCatalog[tag]; ok {
		return tag
	}
	lowered := strings.ToLower(tag)
	for key := range otpCatalog {
		if strings.ToLower(key) == lowered {
			return key
		}
	}
	return defaultOTPLocale
}
