# E-mail de confirmação da inscrição não está enviando

O e-mail de confirmação da ficha de inscrição é enviado pela função **send-email**. Ela usa o mesmo Google Apps Script que o e-mail de aprovação de contas.

## O que fazer

### 1. Fazer deploy da função send-email

Se você já configurou os secrets (GOOGLE_SCRIPT_WEBHOOK_URL, etc.) para o e-mail de aprovação, basta fazer o deploy:

```powershell
cd c:\Users\User\retiro_mulheres
npx supabase functions deploy send-email
```

### 2. Ou rodar o script completo

Execute o `configurar-secrets.ps1` – ele agora inclui o deploy da send-email:

```powershell
.\configurar-secrets.ps1
```

### 3. Verificar os secrets

A send-email usa os mesmos secrets que o request-account-approval:
- `GOOGLE_SCRIPT_WEBHOOK_URL` – URL do seu Google Apps Script
- `GOOGLE_SCRIPT_WEBHOOK_TOKEN` – token (se usar)

Se o e-mail de aprovação de contas já funciona, esses secrets estão corretos e a send-email deve funcionar após o deploy.

---

**Resumo:** O e-mail de inscrição não envia porque a função `send-email` não estava implantada. Execute `npx supabase functions deploy send-email`.
