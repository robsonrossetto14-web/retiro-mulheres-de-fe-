# E-mail mostra "enviado" mas não chega

## 1. Verificar pasta de spam

O e-mail pode estar na **spam/lixo eletrônico**. Confira também em "Promoções" (Gmail).

---

## 2. Conferir o endereço de e-mail

Confirme se o e-mail usado na inscrição está correto (sem espaços ou erros de digitação).

---

## 3. Verificar na conta que envia (Google Apps Script)

Os e-mails são enviados pela conta do Google que criou o projeto no Google Apps Script.

1. Acesse o Gmail dessa conta
2. Abra a pasta **Enviados**
3. Veja se o e-mail aparece lá

- **Se aparecer:** o envio está ok; o problema pode ser spam ou filtros no destinatário
- **Se não aparecer:** o Google Script pode estar falhando

---

## 4. Conferir token no Google Script

No `configurar-secrets.ps1` há um possível erro de digitação:

```
$GOOGLE_SCRIPT_WEBHOOK_TOKEN = "robson.rossetto14@gamil.com"
```

Está escrito **gamil** em vez de **gmail**. Se no Google Apps Script a propriedade `WEBHOOK_TOKEN` estiver com `robson.rossetto14@gmail.com`, o token não vai bater e o script pode rejeitar.

**O que fazer:** use o mesmo valor nos dois lugares:
- Supabase: secret `GOOGLE_SCRIPT_WEBHOOK_TOKEN`
- Google Apps Script: Propriedades do script → `WEBHOOK_TOKEN`

Ou remova o token nos dois lados para testar sem validação.

---

## 5. Ver logs no Supabase

1. Acesse [Supabase Dashboard](https://supabase.com/dashboard) → seu projeto
2. Vá em **Edge Functions** → **send-email** → **Logs**
3. Veja se há erros nas últimas execuções

---

## 6. Ver tentativas de envio no banco

No **SQL Editor** do Supabase, rode:

```sql
SELECT * FROM public.email_delivery_attempts
ORDER BY created_at DESC
LIMIT 10;
```

Confira as colunas `error`, `provider_details` e `http_status` para entender o que aconteceu.

---

## Resumo rápido

1. Conferir spam
2. Conferir e-mail da inscrição
3. Verificar pasta Enviados na conta do Google Apps Script
4. Conferir token (gamil vs gmail)
5. Ver logs da função `send-email`
6. Consultar `email_delivery_attempts`
