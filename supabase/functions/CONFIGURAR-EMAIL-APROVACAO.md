# Configurar e-mail de aprovação de contas (Mulheres de Fé)

Quando alguém cria uma conta nova, o administrador recebe um e-mail com o link para liberar o acesso. Para isso funcionar no novo projeto:

## 1. Fazer deploy das Edge Functions

No terminal, na pasta do projeto:

```bash
supabase login
supabase link --project-ref uqqkriieflyazaroszeb
supabase functions deploy request-account-approval
supabase functions deploy approve-account
```

## 2. Configurar os secrets no Supabase

No [Supabase Dashboard](https://supabase.com/dashboard) → seu projeto → **Project Settings** → **Edge Functions** → **Secrets**, adicione:

| Secret | Descrição | Exemplo |
|--------|-----------|---------|
| `GOOGLE_SCRIPT_WEBHOOK_URL` | URL do Google Apps Script que envia e-mails | `https://script.google.com/macros/s/xxx/exec` |
| `GOOGLE_SCRIPT_WEBHOOK_TOKEN` | (Opcional) Token de segurança | `seu_token_secreto` |
| `ADMIN_APPROVAL_EMAIL` | **Seu e-mail** – onde recebe os pedidos de aprovação | `seu-email@gmail.com` |
| `ADMIN_APPROVAL_BASE_URL` | URL da aplicação (para o link de aprovação) | `https://seu-site.vercel.app` ou `http://localhost:5173` |

Ou via terminal:

```bash
supabase secrets set GOOGLE_SCRIPT_WEBHOOK_URL="https://script.google.com/macros/s/SEU_ID/exec"
supabase secrets set ADMIN_APPROVAL_EMAIL="seu-email@gmail.com"
supabase secrets set ADMIN_APPROVAL_BASE_URL="https://seu-dominio.com"
```

## 3. Google Apps Script (para enviar e-mails)

Se ainda não tiver, crie um projeto no [Google Apps Script](https://script.google.com):

1. **Novo projeto** → cole o código do `supabase/functions/README.md` (função `doPost`)
2. **Implementar** → **Nova implantação** → **Aplicativo da Web**
3. Execute como: **Eu** | Acesso: **Qualquer pessoa**
4. Copie a URL e use em `GOOGLE_SCRIPT_WEBHOOK_URL`

## 4. Reutilizar o webhook do Homens de Fé

Se já usa o Google Apps Script do Homens de Fé, pode usar o **mesmo** `GOOGLE_SCRIPT_WEBHOOK_URL` e `GOOGLE_SCRIPT_WEBHOOK_TOKEN`. Só precisa definir `ADMIN_APPROVAL_EMAIL` e `ADMIN_APPROVAL_BASE_URL` para o projeto Mulheres de Fé.

---

**Resumo:** O e-mail não chega porque os secrets ainda não estão configurados no novo projeto Supabase (uqqkriieflyazaroszeb). Configure `GOOGLE_SCRIPT_WEBHOOK_URL`, `ADMIN_APPROVAL_EMAIL` e `ADMIN_APPROVAL_BASE_URL`.
