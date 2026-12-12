// Package email provides an interface and implementations for sending
// transactional emails (OTP verification, and future emails).
package email

import (
	"context"
	"fmt"
	"log/slog"
	"strings"

	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/service/sesv2"
	"github.com/aws/aws-sdk-go-v2/service/sesv2/types"
)

// Message is a transactional email. The From address is fixed by the sender
// (SESSenderConfig.From), so it is not part of the message.
type Message struct {
	To      string
	Subject string
	Text    string // plain-text body; required (iOS reads the OTP from here)
	HTML    string // optional HTML body
}

// Sender sends a transactional email.
type Sender interface {
	Send(ctx context.Context, msg Message) error
}

// otpCharset is pinned on every SES content part so non-ASCII subjects
// and bodies survive transport uncorrupted.
const otpCharset = "UTF-8"

// NewOTPMessage renders the shared OTP layouts in English. It stays as the
// locale-agnostic entry point; NewOTPMessageForLocale renders a resolved
// catalog locale.
func NewOTPMessage(to, code string) Message {
	return NewOTPMessageForLocale(to, code, defaultOTPLocale)
}

// NewOTPMessageForLocale renders the shared plain-text and HTML OTP layouts
// for a catalog locale (unknown locales fall back to English). The code is
// an opaque six-character ASCII string — leading zeros preserved, never
// re-spaced or re-digitized — alone on its own plain-text line (iOS
// .oneTimeCode autofill) and visually distinct in HTML.
func NewOTPMessageForLocale(to, code, locale string) Message {
	entry, ok := lookupOTPCopy(locale)
	if !ok {
		entry = otpCatalog[defaultOTPLocale]
	}

	return Message{
		To:      to,
		Subject: entry.Subject,
		Text:    entry.Instruction + "\n" + code + "\n",
		HTML: "<!DOCTYPE html>\n" +
			"<html>\n" +
			"<head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"></head>\n" +
			"<body style=\"font-family:-apple-system,Helvetica,Arial,sans-serif;font-size:16px;color:#111;\">\n" +
			"  <p>" + entry.Instruction + "</p>\n" +
			"  <p style=\"font-size:32px;letter-spacing:4px;font-family:monospace;\">" + code + "</p>\n" +
			"</body>\n" +
			"</html>\n",
	}
}

// ---------- ConsoleSender ----------

// ConsoleSender prints emails to stdout (for development/testing).
type ConsoleSender struct {
	logger *slog.Logger
}

// NewConsoleSender creates a new ConsoleSender.
func NewConsoleSender(logger *slog.Logger) *ConsoleSender {
	return &ConsoleSender{logger: logger}
}

// Send prints the email to stdout.
func (s *ConsoleSender) Send(_ context.Context, msg Message) error {
	s.logger.Info("sending email", "to", msg.To, "subject", msg.Subject)
	fmt.Printf("To: %s\nSubject: %s\n\n%s\n", msg.To, msg.Subject, msg.Text)
	return nil
}

// ---------- SESSender ----------

// sesAPI wraps the single sesv2.Client method we use, so SESSender is
// unit-testable with a fake.
type sesAPI interface {
	SendEmail(ctx context.Context, params *sesv2.SendEmailInput, optFns ...func(*sesv2.Options)) (*sesv2.SendEmailOutput, error)
}

// SESSender sends emails via the AWS SES v2 API.
type SESSender struct {
	client sesAPI
	from   string
	logger *slog.Logger
}

// SESSenderConfig holds configuration for SESSender.
type SESSenderConfig struct {
	AccessKeyID     string
	SecretAccessKey string
	Region          string
	From            string
	Logger          *slog.Logger
}

// NewSESSender creates a new SESSender. All fields are required.
func NewSESSender(cfg SESSenderConfig) (*SESSender, error) {
	var missing []string
	if cfg.AccessKeyID == "" {
		missing = append(missing, "AWS_ACCESS_KEY_ID")
	}
	if cfg.SecretAccessKey == "" {
		missing = append(missing, "AWS_SECRET_ACCESS_KEY")
	}
	if cfg.Region == "" {
		missing = append(missing, "AWS_REGION")
	}
	if cfg.From == "" {
		missing = append(missing, "SES_FROM")
	}
	if len(missing) > 0 {
		return nil, fmt.Errorf("missing required SES config: %s", strings.Join(missing, ", "))
	}

	client := sesv2.New(sesv2.Options{
		Region:      cfg.Region,
		Credentials: credentials.NewStaticCredentialsProvider(cfg.AccessKeyID, cfg.SecretAccessKey, ""),
	})

	return &SESSender{
		client: client,
		from:   cfg.From,
		logger: cfg.Logger,
	}, nil
}

// Send sends an email via the AWS SES v2 API. Every content part pins
// UTF-8 so localized subjects and bodies survive transport uncorrupted.
func (s *SESSender) Send(ctx context.Context, msg Message) error {
	charset := otpCharset
	input := &sesv2.SendEmailInput{
		FromEmailAddress: &s.from,
		Destination: &types.Destination{
			ToAddresses: []string{msg.To},
		},
		Content: &types.EmailContent{
			Simple: &types.Message{
				Subject: &types.Content{Data: &msg.Subject, Charset: &charset},
				Body: &types.Body{
					Text: &types.Content{Data: &msg.Text, Charset: &charset},
				},
			},
		},
	}
	if msg.HTML != "" {
		input.Content.Simple.Body.Html = &types.Content{Data: &msg.HTML, Charset: &charset}
	}

	if _, err := s.client.SendEmail(ctx, input); err != nil {
		return fmt.Errorf("send via SES: %w", err)
	}

	s.logger.Info("email sent via SES", "to", msg.To)
	return nil
}

// ---------- Factory ----------

// SenderConfig holds configuration for selecting and constructing a Sender.
type SenderConfig struct {
	Backend            string // "console" (default) or "ses"
	AWSAccessKeyID     string
	AWSSecretAccessKey string
	AWSRegion          string
	SESFrom            string
	Logger             *slog.Logger
}

// NewSender creates the appropriate Sender based on Backend. Supported values:
// "console" (default) and "ses". Misconfiguration (incomplete SES
// credentials) is returned as an error ALONGSIDE a console fallback, so the
// caller must acknowledge it explicitly instead of silently running without
// real email delivery.
func NewSender(cfg SenderConfig) (Sender, error) {
	logger := cfg.Logger
	if logger == nil {
		logger = slog.Default()
	}

	switch strings.ToLower(cfg.Backend) {
	case "ses":
		s, err := NewSESSender(SESSenderConfig{
			AccessKeyID:     cfg.AWSAccessKeyID,
			SecretAccessKey: cfg.AWSSecretAccessKey,
			Region:          cfg.AWSRegion,
			From:            cfg.SESFrom,
			Logger:          logger,
		})
		if err != nil {
			return NewConsoleSender(logger), fmt.Errorf("new sender: %w", err)
		}
		return s, nil
	default:
		return NewConsoleSender(logger), nil
	}
}
