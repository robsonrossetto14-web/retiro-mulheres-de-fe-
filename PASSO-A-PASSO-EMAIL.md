# Passo a passo: configurar e-mail de aprovação

## Parte 1: Google Apps Script (você já criou a pasta)

### 1. Cole o código

No seu projeto no [script.google.com](https://script.google.com), apague o que tiver e cole isto:

```javascript
function doPost(e) {
  var expectedToken = PropertiesService.getScriptProperties().getProperty('WEBHOOK_TOKEN');
  var payload = JSON.parse((e.postData && e.postData.contents) || '{}');
  var subject = payload.subject || 'Mensagem';
  var html = payload.html || '<p>Sem conteudo</p>';
  var to = payload.to;

  if (!to) {
    return ContentService.createTextOutput(JSON.stringify({ error: 'Missing recipient' }))
      .setMimeType(ContentService.MimeType.JSON);
  }

  if (expectedToken) {
    var token = payload.token || '';
    if (token !== expectedToken) {
      return ContentService.createTextOutput(JSON.stringify({ error: 'Unauthorized' }))
        .setMimeType(ContentService.MimeType.JSON);
    }
  }

  MailApp.sendEmail({
    to: to,
    subject: subject,
    htmlBody: html,
    name: 'Mulheres de Fé'
  });

  return ContentService.createTextOutput(JSON.stringify({ ok: true }))
    .setMimeType(ContentService.MimeType.JSON);
}
```

### 2. Faça o deploy

1. Clique em **Implementar** → **Nova implantação**
2. Clique no ícone de engrenagem → escolha **Aplicativo da Web**
3. Descrição: `Envio de e-mails`
4. Execute como: **Eu**
5. Quem tem acesso: **Qualquer pessoa**
6. Clique em **Implantar**
7. **Copie a URL** (algo como `https://script.google.com/macros/s/AKfycb.../exec`)

---

## Parte 2: Configurar no Supabase

### 1. Abra o arquivo `configurar-secrets.ps1`

### 2. Troque só estas 3 linhas:

```powershell
$GOOGLE_SCRIPT_WEBHOOK_URL = "COLE_A_URL_QUE_VOCE_COPIOU"
$ADMIN_APPROVAL_EMAIL = "seu-email@gmail.com"
$ADMIN_APPROVAL_BASE_URL = "http://localhost:5173"
```

(Se usar token, preencha também `$GOOGLE_SCRIPT_WEBHOOK_TOKEN`)

### 3. No terminal, execute:

```powershell
cd c:\Users\User\retiro_mulheres
npx supabase login
npx supabase link --project-ref uqqkriieflyazaroszeb
.\configurar-secrets.ps1
```

---

Pronto. Quando alguém criar conta, o e-mail chega em `ADMIN_APPROVAL_EMAIL`.
