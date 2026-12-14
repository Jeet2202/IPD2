# 5. Auth, OTP and email

## Accounts and roles

`users` collection, role `customer` | `worker` | `admin`. Passwords are hashed
(never stored/returned). Login accepts email or phone plus password.

## Signup (new user)

```
POST /auth/register {email, phone, password, first_name, last_name, role}
   → 201; user created with is_email_verified=false
   → backend generates a 6-digit OTP, stores only its SHA-256 hash (collection `otps`)
   → emails the OTP in the background
POST /auth/login           → 403 EMAIL_NOT_VERIFIED until verified
POST /auth/verify-email {email, code}
   → wrong code: 400 INVALID_OTP ("N attempt(s) remaining")
   → right code: email verified, user can log in
```

`POST /auth/resend-email-otp {email, purpose}` re-sends (cooldown applies).
Resending for an already-verified user returns a friendly "already verified".

## Login and sessions

`POST /auth/login` → `data.user` and `data.tokens.{access_token, refresh_token}`.
Access tokens are short-lived JWTs; refresh tokens are stored in
`refresh_tokens` and rotated via `POST /auth/refresh`. `logout`,
`logout-all`, `sessions` manage them. Changing or resetting a password revokes
all refresh tokens. Restarting the backend does **not** log anyone out.

## Forgot password

```
POST /auth/forgot-password {email}                       → always 200, same message
   (sends OTP only if the account exists and is active)
POST /auth/verify-password-reset-otp {email, otp_code}   → data.reset_token
POST /auth/reset-password {token, new_password}          → password changed, token single-use
```

## OTP rules (`app/otp/service.py`, settings in `core/config.py`)

| Rule | Default |
|------|---------|
| Length | 6 digits |
| Validity | 5 minutes (`OTP_EXPIRY_MINUTES`) |
| Wrong attempts | 5, then `OTP_MAX_ATTEMPTS_EXCEEDED`; even the right code is refused → request a new OTP |
| Resend cooldown | 60 s (`OTP_RESEND_COOLDOWN_SECONDS`) |
| Max resends per OTP | 3 (`OTP_MAX_RESEND`) |
| Single use | yes; a new OTP invalidates the previous one |

`forgot-password` uses `resend_otp`, so the cooldown and max-resend limits
apply there too. When a limit is hit the email is skipped silently and the
response is unchanged (so it does not reveal whether the account exists); the
OTP already sent stays valid.

## Email delivery — the part that must be configured

Code path: `app/auth/service.py` → `app/email/provider.py` (`SMTPEmailProvider`:
STARTTLS + login on `SMTP_HOST:SMTP_PORT`).

If `SMTP_USERNAME`/`SMTP_PASSWORD` are missing, the OTP is generated but sending
raises `EmailProviderConfigException: SMTP_USERNAME and SMTP_PASSWORD must be
configured`. The API **still returns success** (emails are queued in the
background and failures are only logged), so users silently receive nothing.
**OTP is never printed to the console** and is stored hashed, so it cannot be
recovered.

To enable real mail with Gmail:

1. Turn on 2-Step Verification on the sending Google account.
2. Create an **App Password** (Google Account → Security → App passwords).
3. Put in `backend/.env` (never commit):
   ```
   EMAIL_PROVIDER=smtp
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_USERNAME=<sender@gmail.com>
   SMTP_PASSWORD=<16-char app password>
   FROM_EMAIL=<sender@gmail.com>
   ```
4. Restart the backend. Watch the log for `Email delivered successfully`.

Gmail has daily sending limits and mail may land in spam. For production use a
transactional provider.

Testing OTP without real email: use a local SMTP sink
([09-testing.md](09-testing.md)).

## Admin authentication

Admin API routes depend on `AdminUserDep` → `get_current_admin`
(`app/auth/dependencies.py`): valid access token + active account + role
`admin`, otherwise **401** (no/invalid token) or **403** (not admin), in every
environment. (A previous "dev admin fallback" that granted admin to any request
outside production was removed. Do not reintroduce environment-based bypasses.)

Admin accounts are not created by the public signup. Create/seed them through
the database or a script, and keep their credentials out of the repo.

## Related security facts

- Account creation/login events are written to `auth_audit_logs`.
- JWT secret, issuer and audience come from settings (`JWT_*`).
- Socket.IO auth (`app/sockets/middleware.py`) requires a token; if
  `JWT_SECRET_KEY` is unset it allows a dev user in non-production only.
