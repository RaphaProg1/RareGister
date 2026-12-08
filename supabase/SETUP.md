# Configuracao do Supabase para o RareGister

Execute tudo no painel do Supabase em `SQL Editor`, usando a publishable/anon key no aplicativo. Nao coloque `service_role` no Flutter.

## 1. Primeiro SQL

Execute primeiro:

```text
supabase/migrations/001_initial_schema.sql
```

Esse arquivo cria as extensoes, tabelas, chaves estrangeiras, indices, constraints, timestamps, trigger de `updated_at`, trigger de criacao automatica de perfil e triggers de contadores, XP e notificacoes internas.

## 2. Depois

Execute em seguida:

```text
supabase/migrations/002_rls_policies.sql
```

Esse arquivo ativa RLS em todas as tabelas publicas, cria as policies e limita updates por coluna para impedir alteracao direta de XP, nivel e contadores pelo app.

Depois execute:

```text
supabase/migrations/003_storage_policies.sql
```

Esse arquivo cria/configura os buckets e aplica as policies de Storage.

Se voce ja rodou os tres arquivos antes de testar likes, comentarios, salvos
ou apagar publicacao, execute tambem:

```text
supabase/migrations/004_fix_social_action_triggers.sql
```

Esse arquivo corrige triggers de contadores/notificacoes que afetam curtidas,
comentarios, salvos, follows e remocao logica de publicacoes.

Depois execute:

```text
supabase/migrations/005_fix_delete_reset_and_links.sql
```

Esse arquivo adiciona a funcao segura `delete_own_post`, usada pelo app para
apagar publicacoes sem expor `service_role` e sem violar RLS.

Por ultimo, para mensagens diretas e stories, execute:

```text
supabase/migrations/006_messages_and_stories.sql
```

Esse arquivo cria `direct_messages`, `stories`, `story_views`, RLS dessas
tabelas e o bucket publico `stories`.

Depois, para habilitar videos e data real do avistamento, execute:

```text
supabase/migrations/007_videos_theme_and_sighting_date.sql
```

Esse arquivo adiciona `posts.sighted_at`, `post_images.media_type`,
`stories.media_type` e libera videos `MP4`, `MOV` e `WEBM` nos buckets
`post-images` e `stories`.

Depois, para corrigir permissões de DMs e stories em projetos que já rodaram o
`006`, execute:

```text
supabase/migrations/008_fix_direct_messages_permissions.sql
```

Esse arquivo garante os `GRANT`s necessários para usuários autenticados
lerem e enviarem mensagens diretas e acessarem stories sem expor `service_role`.

Depois, para habilitar vendas com WhatsApp e status vendido, execute:

```text
supabase/migrations/009_sales_fields.sql
```

Esse arquivo adiciona `posts.is_for_sale`, `posts.sale_phone` e
`posts.is_sold`, cria índice para anúncios ativos e libera update dessas
colunas apenas dentro das policies já protegidas de autoria.

Depois, para habilitar eventos, turbinamentos, conquistas e destaques mensais,
execute:

```text
supabase/migrations/010_growth_events_ads_highlights.sql
```

Se você já tinha executado uma versão anterior da `010`, rode esse arquivo de
novo para garantir eventos, conquistas, anúncios e destaques mensais.

Alternativa recomendada para projeto que já tinha a `010`: execute apenas:

```text
supabase/migrations/011_ads_media_links.sql
```

Depois, para liberar admin/verificado, manter anúncios gratuitos por enquanto e fazer novos usuários seguirem o perfil admin, execute:

```text
supabase/migrations/012_admin_verified_free_ads.sql
```

Antes de rodar em produção, troque o UUID zero dentro de `raregister_admin_user_id()` pelo seu UUID real do Supabase Auth. Se deixar zero, a migration é segura, mas não marca ninguém como admin e não cria follows automáticos.

Depois, para permitir que cada usuário edite ou remova o próprio anúncio, execute:

```text
supabase/migrations/013_boost_owner_edit_delete.sql
```

Depois, para liberar respostas, fixar comentários, curtir comentários, apagar
comentários pelo dono do post, selos no perfil e a base para push futuro,
execute:

```text
supabase/migrations/014_comments_badges_push_support.sql
```

Depois, para liberar anexos em mensagens diretas, execute:

```text
supabase/migrations/015_direct_message_attachments.sql
```

Esse arquivo adiciona campos de anexo em `direct_messages` e cria o bucket
privado `message-files`, usado para imagens, videos, PDFs e TXT nas DMs.

Depois, para liberar os selos Fundador e Colaborador, execute:

```text
supabase/migrations/016_founder_collaborator_badges.sql
```

Esse arquivo marca seu UUID como Fundador, impede qualquer outro usuário de
receber esse selo e cria a função segura usada pelo painel admin para ativar ou
remover o selo Colaborador.

Depois, para inserir alguns selos semanais e mensais iniciais de julho/2026,
execute:

```text
supabase/migrations/017_seed_july_2026_awards.sql
```

Esse arquivo adiciona selos de destaque para o seu UUID. Ele pode ser rodado
mais de uma vez sem duplicar os mesmos selos.

## Push com app fechado

O app agora registra o token do celular na tabela `push_subscriptions` quando o
usuario faz login e deixa notificacoes ativadas.

Para o push aparecer com o app fechado, ainda precisa configurar Firebase:

1. Crie um projeto no Firebase.
2. Adicione um app Android com o pacote:

```text
com.onvyk.raregister
```

3. Baixe o arquivo `google-services.json` e coloque em:

```text
android/app/google-services.json
```

O Gradle ja esta configurado para usar esse arquivo automaticamente quando ele
existir. Nao precisa adicionar Firebase Analytics agora.

4. Copie as chaves publicas do Firebase para o `.env` do Flutter:

```text
FIREBASE_PROJECT_ID=
FIREBASE_MESSAGING_SENDER_ID=
FIREBASE_STORAGE_BUCKET=
FIREBASE_ANDROID_API_KEY=
FIREBASE_ANDROID_APP_ID=
```

5. No Firebase, va em `Project settings > Service accounts`.
6. Gere uma chave privada do Firebase Admin.
7. No Supabase, va em `Edge Functions > Secrets` e adicione:

```text
FIREBASE_PROJECT_ID=
FCM_SERVICE_ACCOUNT_JSON=
PUSH_WEBHOOK_SECRET=
```

`FCM_SERVICE_ACCOUNT_JSON` deve receber o JSON completo da chave privada do
Firebase Admin. Esse segredo nunca deve ir no app.

8. Publique a Edge Function:

```text
supabase functions deploy send-push-notification
```

9. No Supabase, crie um Database Webhook:

```text
Table: public.notifications
Events: Insert
Method: POST
URL: https://SEU-PROJETO.supabase.co/functions/v1/send-push-notification
Headers:
  x-raregister-push-secret: o mesmo valor de PUSH_WEBHOOK_SECRET
```

Depois disso, quando uma curtida, comentario ou seguidor criar uma notificacao
interna, o Supabase chama a Edge Function e o Firebase envia o push para o
celular mesmo com o app fechado.

## Templates de e-mail

Os modelos bonitos ficam em:

```text
supabase/email_templates/confirm_signup.html
supabase/email_templates/reset_password.html
```

Cole o HTML no Supabase em `Authentication > Emails > Templates`.

Esse arquivo cria `car_events`, `boost_requests`, `achievement_awards`,
`monthly_highlight_snapshots`, novas policies RLS e tipos extras de
notificações internas.

## 3. Como criar os buckets

O arquivo `003_storage_policies.sql` cria automaticamente:

```text
avatars
post-images
```

O arquivo `006_messages_and_stories.sql` cria automaticamente:

```text
stories
```

O arquivo `015_direct_message_attachments.sql` cria automaticamente:

```text
message-files
```

Se preferir criar manualmente no Dashboard:

1. Va em `Storage`.
2. Clique em `New bucket`.
3. Crie `avatars`.
4. Crie `post-images`.
5. Depois rode `003_storage_policies.sql` mesmo assim para aplicar limites e policies.

## 4. Buckets publicos

Sim. Os dois buckets devem ser publicos para facilitar avatar, feed, mapa e detalhes de publicacao:

```text
avatars: public
post-images: public
stories: public
message-files: private
```

Mesmo publicos para leitura, uploads continuam protegidos:

- apenas usuarios autenticados enviam;
- o primeiro segmento do path precisa ser o UUID do usuario;
- extensoes aceitas para imagem: `jpg`, `jpeg`, `png`, `webp`;
- extensoes aceitas para video: `mp4`, `mov`, `webm`;
- limite: 7 MB por imagem e 50 MB por video.

## 5. Como testar cadastro

1. Configure o `.env` do Flutter:

```env
SUPABASE_URL=https://SEU_PROJETO.supabase.co
SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICA
```

2. Rode o app.
3. Abra `Cadastro`.
4. Informe nome, username, e-mail e senha.
5. Cadastre.

Se a confirmacao de e-mail estiver ativada, confirme o e-mail antes de testar login.

## Recuperacao de senha

Em `Authentication > URL Configuration`, configure:

```text
Site URL: https://raregister.netlify.app
```

Em `Redirect URLs`, adicione:

```text
https://raregister.netlify.app/auth/callback
https://raregister.netlify.app/reset-password
https://raregister.netlify.app/**
raregister://login-callback
```

O app envia o e-mail de recuperacao usando
`https://raregister.netlify.app/reset-password`. Ao tocar no link, o site abre
uma tela propria para escolher a nova senha, sem depender de `service_role`.

## 6. Verificar se o profile foi criado automaticamente

Depois do cadastro, rode no `SQL Editor`:

```sql
select
  id,
  username,
  display_name,
  level,
  xp,
  created_at
from public.profiles
order by created_at desc
limit 10;
```

O `id` deve ser igual ao ID do usuario em `Authentication > Users`.

## 7. Como testar upload

1. Entre no app com usuario autenticado.
2. Abra `Publicar`.
3. Escolha imagem da galeria ou camera.
4. Publique.
5. No Supabase, va em `Storage > post-images`.

Para testar stories:

1. Rode `006_messages_and_stories.sql` e `007_videos_theme_and_sighting_date.sql`.
2. Entre no app.
3. No topo do Feed, toque em `Seu story`.
4. Selecione uma imagem ou video e publique.
5. No Supabase, confira `Table Editor > stories` e `Storage > stories`.

Para testar data/local do avistamento:

1. Abra `Publicar`.
2. Escolha `Data do avistamento`.
3. Preencha `Cidade` e `UF` do local onde o carro foi visto.
4. So ative `Usar localizacao atual aproximada` se voce estiver fisicamente no local do avistamento agora.
5. Se preencher uma capital conhecida, como `Curitiba` e `PR`, o app usa uma coordenada aproximada da cidade para o mapa sem depender de API paga.

Para testar DM:

1. Rode `006_messages_and_stories.sql`, `007_videos_theme_and_sighting_date.sql` e `008_fix_direct_messages_permissions.sql`.
2. Tenha dois usuarios cadastrados.
3. Abra o perfil do outro usuario.
4. Toque em `Mensagem`.
5. Envie uma mensagem.
6. No Supabase, confira `Table Editor > direct_messages`.

Para testar venda:

1. Rode tambem `009_sales_fields.sql`.
2. Abra `Publicar`.
3. Ative `Anunciar este carro para venda`.
4. Informe telefone com DDD, por exemplo `11999998888`.
5. Publique e abra o detalhe do post.
6. Em outro usuário, o botão `Negociar no WhatsApp` deve abrir `wa.me` com a mensagem pronta.
7. No usuario dono do post, toque em `Marcar como vendido` e confira o selo `Vendido`.

No Supabase, confira:

```sql
select id, make, model, is_for_sale, is_sold, sale_phone
from public.posts
order by created_at desc
limit 10;
```

O path deve seguir este formato:

```text
USER_UUID/posts/POST_UUID/ARQUIVO_UNICO.jpg
```

Para avatar:

```text
USER_UUID/avatar-ARQUIVO_UNICO.jpg
```

Teste negativo: tente enviar arquivo para uma pasta que nao comece com o UUID do usuario. A policy deve bloquear.

## 8. Como testar curtida

1. Crie uma publicacao com um usuario.
2. Entre com outro usuario.
3. Curta a publicacao.
4. Verifique:

```sql
select * from public.likes order by created_at desc limit 10;
select id, likes_count from public.posts order by created_at desc limit 10;
select * from public.notifications order by created_at desc limit 10;
```

Tentar curtir duas vezes o mesmo post com o mesmo usuario deve falhar pela chave primaria `(user_id, post_id)`.

## 9. Como testar comentario

1. Abra uma publicacao.
2. Envie um comentario.
3. Verifique:

```sql
select * from public.comments order by created_at desc limit 10;
select id, comments_count from public.posts order by created_at desc limit 10;
select * from public.notifications order by created_at desc limit 10;
```

O comentario deve ter `user_id` igual ao usuario logado, e o contador deve atualizar por trigger.

## 10. Como verificar as policies RLS

No Supabase, confira:

```sql
select
  schemaname,
  tablename,
  rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in (
    'profiles',
    'posts',
    'post_images',
    'likes',
    'comments',
    'saved_posts',
    'follows',
    'notifications',
    'reports'
  );
```

Todas devem retornar `rowsecurity = true`.

Para listar policies:

```sql
select
  schemaname,
  tablename,
  policyname,
  cmd,
  roles
from pg_policies
where schemaname = 'public'
order by tablename, policyname;
```

Teste pratico recomendado:

1. Usuario A cria um post.
2. Usuario B tenta editar ou apagar o post do Usuario A pelo app ou por request autenticada.
3. A operacao deve falhar.
4. Usuario B consegue curtir, salvar, comentar e denunciar usando o proprio `user_id`.
5. Usuario B nao consegue ler `saved_posts`, `notifications` ou `reports` do Usuario A.

## Correspondencia com Flutter

O app usa exatamente estes nomes:

```text
profiles
posts
post_images
likes
comments
saved_posts
follows
notifications
reports
avatars
post-images
```

As categorias e raridades tambem precisam bater com os checks do banco:

```text
Classico, Esportivo, Supercarro, Hipercarro, JDM, Muscle, Luxo, Modificado, Off-road, Prototipo, Outro
Comum, Incomum, Raro, Muito raro, Lendario
```
