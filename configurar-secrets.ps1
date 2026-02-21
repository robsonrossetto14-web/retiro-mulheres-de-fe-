# Script para configurar os secrets do Supabase (e-mail de aprovação)
#
# ANTES de executar:
#   npx supabase login
#   npx supabase link --project-ref uqqkriieflyazaroszeb
#
# Depois:
#   1. Edite os valores abaixo entre aspas
#   2. Execute: .\configurar-secrets.ps1

# ========== PREENCHA AQUI ==========
$GOOGLE_SCRIPT_WEBHOOK_URL = "https://script.google.com/macros/s/AKfycbzYkJzIvVqUAtz_5bM7KevvjJBjAvznAPy0cYFeGxu7UVC2P1jeUCOWqr5XEdOnLse4Ag/exec"
$GOOGLE_SCRIPT_WEBHOOK_TOKEN = "robson.rossetto14@gmail.com"
$ADMIN_APPROVAL_EMAIL = "robson.rossetto14@gmail.com"
$ADMIN_APPROVAL_BASE_URL = "http://localhost:5173"
# Para produção, use: "https://seu-dominio.vercel.app"
# ==================================

Write-Host "Configurando secrets no Supabase..." -ForegroundColor Cyan

npx supabase secrets set GOOGLE_SCRIPT_WEBHOOK_URL="$GOOGLE_SCRIPT_WEBHOOK_URL"
npx supabase secrets set ADMIN_APPROVAL_EMAIL="$ADMIN_APPROVAL_EMAIL"
npx supabase secrets set ADMIN_APPROVAL_BASE_URL="$ADMIN_APPROVAL_BASE_URL"

if ($GOOGLE_SCRIPT_WEBHOOK_TOKEN -and $GOOGLE_SCRIPT_WEBHOOK_TOKEN -ne "seu_token_ou_deixe_vazio") {
    npx supabase secrets set GOOGLE_SCRIPT_WEBHOOK_TOKEN="$GOOGLE_SCRIPT_WEBHOOK_TOKEN"
}

Write-Host "`nFazendo deploy das funcoes..." -ForegroundColor Cyan
npx supabase functions deploy request-account-approval
npx supabase functions deploy approve-account
npx supabase functions deploy send-email

Write-Host "`nConcluido!" -ForegroundColor Green
