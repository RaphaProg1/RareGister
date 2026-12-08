# RareGister Link Site

Mini site estático para links compartilhados do RareGister.

## Como publicar no Netlify sem pagar

1. Acesse `https://app.netlify.com/drop`.
2. Arraste a pasta `netlify-link-site` para a área de upload.
3. Aguarde o deploy terminar.
4. Abra `Site configuration > Change site name`.
5. Tente usar o nome `raregister`.
6. Se estiver livre, a URL final será:

```text
https://raregister.netlify.app
```

Se o nome não estiver livre, escolha outro, por exemplo:

```text
https://raregister-links.netlify.app
```

Nesse caso, atualize a URL no app Flutter em:

```text
lib/core/utils/share_links.dart
```

## Como atualizar o site e o APK

Sempre que gerar um novo APK, copie o arquivo para esta pasta com o nome:

```text
RareGister-app-release.apk
```

Ou rode, na raiz do projeto Flutter:

```powershell
powershell -ExecutionPolicy Bypass -File tools/update_site_apk.ps1
```

Depois faça um novo deploy da pasta `netlify-link-site` no Netlify.

Se mudar textos, prints, seções ou recursos exibidos na página inicial, edite
`index.html` nesta mesma pasta e faça um novo deploy no Netlify. A página inicial
mostra o app, prints reais, download, novidades, anúncios gratuitos, vendas,
status, termos e privacidade.

## Preview real de post compartilhado

O site funciona sem configurar Supabase. Se quiser mostrar marca, modelo,
descrição, foto, curtidas, comentários e status de venda na página `/posts/ID`, copie:

```text
site-config.example.js
```

para:

```text
site-config.js
```

Depois preencha `supabaseUrl` e `publishableKey`. Use apenas a chave pública
publishable/anon. Nunca use `service_role` no site.

Com `site-config.js` configurado:

- qualquer pessoa vê a publicação sem login;
- curtir exige login por e-mail e senha;
- comentar exige login por e-mail e senha;
- salvar, seguir e publicar continuam no app.

Para o status de venda aparecer, execute também:

```text
supabase/migrations/009_sales_fields.sql
```

## Como funciona

- Quem tem o app instalado toca no link `https://raregister.netlify.app/posts/ID`.
- O site mostra a publicação no navegador.
- A pessoa pode fazer login no site para curtir e comentar.
- A pessoa pode abrir o app para salvar, seguir, publicar ou usar a experiência completa.
- A página inicial mostra o download e as novidades atuais do app.
- Os anúncios gratuitos do app aparecem explicados na seção `Anúncios`.

## Regras de login recomendadas

- Ver publicação compartilhada: sem login.
- Curtir: precisa login.
- Comentar: precisa login.
- Salvar: precisa login.
- Seguir: precisa login.
- Publicar: precisa login.
