# Templates de e-mail do RareGister

No Supabase, vá em `Authentication > Emails > Templates`.

Use:

- `confirm_signup.html` em `Confirm signup`
- `reset_password.html` em `Reset password`

Os botões usam `{{ .ConfirmationURL }}`, que é a URL gerada pelo próprio Supabase.

Mantenha suas Redirect URLs configuradas para:

- `https://raregister.netlify.app/auth/callback`
- `https://raregister.netlify.app/reset-password`
- `raregister://login-callback`
- `raregister://reset-password`
