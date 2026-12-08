# RareGister

RareGister e um aplicativo Flutter mobile-first para registrar, descobrir e compartilhar carros raros, antigos, esportivos, exoticos, JDM, muscle cars e modificados.

Stack usada: Flutter, Dart, Supabase, `supabase_flutter`, `flutter_riverpod`, `go_router`, `image_picker`, `geolocator`, `flutter_map`, OpenStreetMap, `cached_network_image`, `flutter_secure_storage`, `intl`, `uuid`, `equatable`, `shared_preferences`, `flutter_local_notifications` e validacoes locais.

## Estrutura

```text
lib/
  app/
  core/
    constants/
    errors/
    routing/
    services/
    theme/
    utils/
    widgets/
  features/
    auth/
    feed/
    posts/
    profile/
    explore/
    map/
    notifications/
    settings/
  main.dart
supabase/
  migrations/
  seed.sql
```

## Instalar Flutter

1. Baixe o Flutter SDK em https://docs.flutter.dev/get-started/install.
2. Extraia em uma pasta simples, por exemplo `C:\dev\flutter`.
3. Adicione `C:\dev\flutter\bin` no `PATH`.
4. Abra um novo terminal e rode:

```powershell
flutter --version
flutter doctor
```

## Android SDK

1. Instale o Android Studio.
2. Abra `Settings > Languages & Frameworks > Android SDK`.
3. Instale Android SDK Platform atual, Android SDK Build-Tools, Platform-Tools e Command-line Tools.
4. Aceite licencas:

```powershell
flutter doctor --android-licenses
flutter doctor
```

## Configurar ambiente

Crie um arquivo `.env` na raiz do projeto:

```env
SUPABASE_URL=https://SEU_PROJETO.supabase.co
SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICA
```

Use apenas a publishable/anon key. Nunca coloque `service_role` no app mobile.

## Supabase

1. Abra o dashboard do Supabase.
2. Va em `SQL Editor`.
3. Execute o arquivo:

```text
supabase/migrations/20260718150000_raregister_schema.sql
```

Esse SQL cria:

- tabelas `profiles`, `posts`, `post_images`, `likes`, `comments`, `saved_posts`, `follows`, `notifications`, `reports`, `direct_messages`, `stories`, `story_views`;
- relacionamentos por UUID;
- indices;
- trigger de perfil automatico ao cadastrar usuario;
- triggers de contadores, XP e notificacoes internas;
- RLS em todas as tabelas publicas;
- buckets `avatars`, `post-images` e `stories`;
- politicas de Storage por pasta do usuario.

## Buckets

O SQL cria os buckets automaticamente. Se criar manualmente:

- `avatars`: publico, limite 7 MB, MIME `image/jpeg`, `image/png`, `image/webp`;
- `post-images`: publico, limite 7 MB, MIME `image/jpeg`, `image/png`, `image/webp`.
- `stories`: publico, limite 7 MB, MIME `image/jpeg`, `image/png`, `image/webp`.

Os paths precisam iniciar pelo UUID do usuario, por exemplo:

```text
USER_UUID/avatar-id.jpg
USER_UUID/posts/POST_UUID/image-id.jpg
USER_UUID/stories/story-id.jpg
```

Para habilitar mensagens diretas e stories em um projeto ja criado, rode tambem:

```text
supabase/migrations/006_messages_and_stories.sql
```

Para habilitar videos em posts/stories e data real do avistamento, rode depois:

```text
supabase/migrations/007_videos_theme_and_sighting_date.sql
```

Posts e stories aceitam imagens `JPG`, `PNG`, `WEBP` e videos `MP4`, `MOV`,
`WEBM`. O app salva a data do avistamento em `sighted_at`, separada da data de
publicacao `created_at`.

Para corrigir permissões de DMs/stories em projetos que já rodaram o `006`,
rode:

```text
supabase/migrations/008_fix_direct_messages_permissions.sql
```

Para habilitar vendas nos posts, telefone com DDD, botão de WhatsApp e status
`Vendido`, rode:

```text
supabase/migrations/009_sales_fields.sql
```

## Rodar o app

```powershell
flutter pub get
flutter run -d android
```

Se quiser usar um aparelho fisico:

1. Ative modo desenvolvedor no Android.
2. Ative depuracao USB.
3. Conecte o cabo.
4. Rode:

```powershell
flutter devices
flutter run -d <device-id>
```

## Gerar APK e AAB

APK debug:

```powershell
flutter build apk --debug
```

AAB release:

```powershell
flutter build appbundle --release
```

Para release real, configure assinatura em `android/key.properties` e `android/app/build.gradle.kts`.

## Android

- `applicationId`: `com.onvyk.raregister`
- package Kotlin: `com.onvyk.raregister`
- nome de exibicao: `RareGister`
- permissoes: internet, camera, imagens, localizacao e notificacoes
- splash: `android/app/src/main/res/drawable/launch_background.xml`
- icone temporario: `android/app/src/main/res/drawable/ic_launcher.xml`

## Icone e splash

O projeto inclui um icone temporario original em vetor. Para trocar depois:

1. Gere assets finais em PNG ou use `flutter_launcher_icons`.
2. Substitua os recursos Android.
3. Para splash final, atualize `launch_background.xml` ou use `flutter_native_splash`.

## Recuperacao de senha e deep links

No Supabase Auth:

1. Configure `Site URL`:

```text
https://raregister.netlify.app
```

2. Adicione estes links em `Redirect URLs`:

```text
https://raregister.netlify.app/auth/callback
https://raregister.netlify.app/reset-password
https://raregister.netlify.app/**
raregister://login-callback
```

3. Use `{{ .ConfirmationURL }}` nos templates de confirmação e recuperação.
4. O site `/reset-password` recebe a sessão temporária do Supabase e salva a nova senha com `updateUser`.

## Links compartilhados

O app compartilha publicacoes usando:

```text
https://raregister.netlify.app/posts/ID_DA_PUBLICACAO
```

Publique a pasta `netlify-link-site` no Netlify. Ela cria uma pagina simples
que tenta abrir o app com `raregister://posts/ID_DA_PUBLICACAO`.

Comportamento recomendado:

- quem tem o app instalado pode abrir o post no app;
- quem nao tem o app instalado fica na pagina do Netlify com instrucao;
- visualizar post compartilhado nao exige login;
- curtir, comentar, salvar, seguir e publicar exigem login.

Se o nome `raregister.netlify.app` nao estiver disponivel no Netlify, troque a
URL em `lib/core/utils/share_links.dart` e gere um novo APK.

Para disponibilizar o APK no proprio site, gere o APK e copie para a pasta do
Netlify:

```powershell
flutter build apk --debug
powershell -ExecutionPolicy Bypass -File tools/update_site_apk.ps1
```

O site espera este arquivo:

```text
netlify-link-site/RareGister-app-debug.apk
```

Sempre que o app mudar, gere um novo APK e atualize esse arquivo antes de
reenviar a pasta `netlify-link-site` para o Netlify.

## Notificacoes e push

O app possui notificacoes internas no Supabase para curtidas, comentarios e
novos seguidores. Alem da tela `Notificacoes`, o Flutter tambem verifica
periodicamente notificacoes nao lidas enquanto o app esta aberto ou volta para
frente, mostrando um alerta local no Android.

Push com app fechado foi preparado com Firebase Cloud Messaging:

- o app registra o token do celular em `push_subscriptions`;
- a Edge Function fica em `supabase/functions/send-push-notification`;
- os passos de Firebase, secrets e Database Webhook ficam em
  `supabase/SETUP.md`;
- nao coloque `service_role` nem chave privada do Firebase no Flutter.

## Data e local do avistamento

Ao publicar, use `Data do avistamento` para informar quando o carro foi visto.
Preencha `Cidade` e `UF` com o local real do avistamento.

Ative `Usar localizacao atual aproximada` somente se voce estiver fisicamente
no local onde o carro foi visto. Se o avistamento foi em outra cidade ou em uma
data passada, deixe essa opcao desligada e preencha cidade/UF manualmente.

Para capitais conhecidas, como `Curitiba/PR`, o app usa uma coordenada
aproximada da cidade para o mapa sem precisar de API paga do Maps.

## Confirmacao de e-mail

No dashboard Supabase:

1. Va em `Authentication > Providers > Email`.
2. Ative `Confirm email`.
3. Configure os templates.

O app mostra mensagem de sucesso apos cadastro e respeita a sessao retornada pelo Supabase.

## Google Sign-In

O app implementa Google Sign-In via Supabase OAuth usando navegador externo no Android.

No Supabase:

1. Va em `Authentication > Providers > Google`.
2. Ative o provedor Google.
3. Copie a `Callback URL` mostrada pelo Supabase, normalmente:

```text
https://SEU_PROJETO.supabase.co/auth/v1/callback
```

4. Preencha `Client ID` e `Client Secret` do cliente OAuth Web criado no Google Cloud.
5. Em `Authentication > URL Configuration`, adicione em `Redirect URLs`:

```text
raregister://login-callback
raregister:///login-callback
```

No Google Cloud:

1. Configure a tela de consentimento OAuth.
2. Crie uma credencial `OAuth client ID` do tipo `Web application`.
3. Em `Authorized redirect URIs`, adicione a callback do Supabase:

```text
https://SEU_PROJETO.supabase.co/auth/v1/callback
```

4. Copie o `Client ID` e o `Client Secret` desse cliente Web para o provedor Google no Supabase.

Nao ative `Custom URI scheme` no Google Cloud para este fluxo. Os deep links abaixo sao usados pelo Supabase para devolver a sessao ao app:

```text
raregister://login-callback
raregister:///login-callback
```

Para uma futura implementacao nativa com Google SDK/ID token, use:

```text
Package name: com.onvyk.raregister
SHA-1 debug: D1:29:99:1A:9D:A4:97:F9:1E:84:9E:1E:C7:B8:3D:36:4F:CC:8C:8D
```

Para builds assinados fora do debug, obtenha o SHA-1 da chave usada:

```powershell
cd android
.\gradlew signingReport
```

Para Google Play, use o SHA-1 informado em `Play Console > Protected with Play > Play Store protection > Manage Play app signing`.

Nunca coloque `Client Secret` ou `service_role` dentro do app. O segredo do Google fica apenas no Supabase.

## Excluir conta

Exclusao segura de conta exige backend privilegiado, por exemplo Supabase Edge Function usando `service_role` somente no servidor.

Nunca implemente exclusao de `auth.users` diretamente no app, porque isso exigiria uma chave administrativa no dispositivo.

## Segurança aplicada

- RLS ativo em todas as tabelas publicas.
- Escrita sempre vinculada a `auth.uid()`.
- `profiles` nao permite update livre de XP, nivel ou contadores.
- Likes, salvos e follows impedem duplicidade.
- Usuario nao segue a si mesmo.
- Posts deletados viram `status = deleted`.
- Notificacoes sao geradas por triggers, nao pelo app.
- Reports nao sao publicos.
- Storage permite upload apenas em pasta do proprio usuario.
- Localizacao exata nao e salva: o app arredonda e aplica pequeno deslocamento aleatorio.

## Comandos de qualidade

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

## Observacoes atuais

- O app nao inclui dados falsos no feed final; ele depende das tabelas reais no Supabase.
- Pins no mapa aparecem apenas para posts com localizacao aproximada.
- Push com app fechado depende de configurar Firebase e publicar a Edge Function.
- Exclusao definitiva de conta fica para Edge Function segura.
