# send-push-notification

Edge Function que envia push notification pelo Firebase Cloud Messaging quando
uma linha nova entra em `public.notifications`.

Secrets obrigatorios no Supabase:

```text
SUPABASE_URL=
RAREGISTER_SUPABASE_SECRET_KEY=
FIREBASE_PROJECT_ID=
FCM_SERVICE_ACCOUNT_JSON=
PUSH_WEBHOOK_SECRET=
```

`RAREGISTER_SUPABASE_SECRET_KEY` deve receber a secret key/admin key do Supabase.
Ela e `FCM_SERVICE_ACCOUNT_JSON` ficam somente no Supabase. Nunca coloque esses
valores no Flutter.

Depois de publicar a funcao, crie um Database Webhook no Supabase:

```text
Table: public.notifications
Events: Insert
Method: POST
URL: https://SEU-PROJETO.supabase.co/functions/v1/send-push-notification
Header: x-raregister-push-secret = mesmo valor de PUSH_WEBHOOK_SECRET
```
