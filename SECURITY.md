# Política de Segurança — RareGister

A segurança da comunidade e dos dados do RareGister é levada a sério. Se você encontrar uma vulnerabilidade, **não abra uma issue pública**.

## Versões suportadas

| Versão | Suporte de segurança |
|---|---|
| Branch `main` e última Release publicada | Sim |
| Versões antigas / APKs de debug antigos | Não |

## Como reportar uma vulnerabilidade

1. **Preferencial (privado no GitHub):** use a aba **Security → Advisories → Report a vulnerability** deste repositório.
2. **Alternativo (e-mail):** envie para `raphael.palhares1006@gmail.com` com o assunto `[SECURITY] RareGister - resumo curto`.

Inclua, se possível:

- Tela, endpoint, tabela/RPC do Supabase ou arquivo envolvido;
- Passos para reproduzir (usando apenas contas de teste próprias);
- Impacto esperado e capturas ou logs sem dados pessoais de terceiros.

## Prazo de resposta

- **Confirmação inicial:** até 72 horas.
- **Avaliação e plano de correção:** até 7 dias corridos, conforme a gravidade.
- **Divulgação coordenada:** pedimos que aguarde a correção antes de publicar detalhes técnicos.

## O que está no escopo

- Falhas de Row Level Security (RLS) no Supabase (leitura, edição ou exclusão de dados de outros usuários);
- Manipulação indevida de XP, nível, contadores ou notificações fora das triggers;
- Bypass de regras de Storage nos buckets `avatars`, `post-images` e `stories` (upload fora de `USER_UUID/...`);
- Vazamento de localização exata do avistamento (o app deve armazenar apenas localização aproximada);
- Exposição de `service_role`, chaves privadas do Firebase ou segredos OAuth no app ou no repositório;
- Falhas em deep links (`raregister://`) ou nas páginas em `netlify-link-site`.

## Fora do escopo

- Uso da chave pública (`SUPABASE_PUBLISHABLE_KEY` / `anon`) no app Flutter, pois ela é pública por design e protegida por RLS;
- Relatórios automatizados sem prova de impacto real;
- Testes de negação de serviço (DoS), spam ou engenharia social contra usuários.
