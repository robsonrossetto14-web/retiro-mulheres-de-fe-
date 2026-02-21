# Colocar o Retiro Mulheres de Fé online

O projeto já está preparado para Vercel (arquivo `vercel.json` existe).

## 1. Criar conta e conectar o repositório

1. Acesse [vercel.com](https://vercel.com) e faça login (pode usar GitHub)
2. Clique em **Add New** → **Project**
3. Importe o repositório do projeto (ou faça upload)
4. Se o projeto ainda não estiver no GitHub, crie um repositório e envie o código

## 2. Configurar variáveis de ambiente

No Vercel, ao criar o projeto ou em **Settings** → **Environment Variables**, adicione:

| Nome | Valor |
|------|-------|
| `VITE_SUPABASE_URL` | `https://uqqkriieflyazaroszeb.supabase.co` |
| `VITE_SUPABASE_ANON_KEY` | Sua chave anon do Supabase |

A chave anon está em: Supabase Dashboard → **Project Settings** → **API** → **Project API keys** → **anon public**

## 3. Fazer o deploy

Clique em **Deploy**. O Vercel vai rodar `npm run build` e publicar o site.

## 4. Atualizar o link de aprovação

Depois do deploy, você terá uma URL como `https://retiro-mulheres.vercel.app`.

Atualize o secret no Supabase para o link de aprovação funcionar em produção:

```powershell
npx supabase secrets set ADMIN_APPROVAL_BASE_URL="https://SEU-DOMINIO.vercel.app"
```

Ou edite o `configurar-secrets.ps1` e rode novamente com a URL de produção.

## 5. (Opcional) Configurar domínio próprio

No Vercel: **Settings** → **Domains** → adicione seu domínio (ex: `retirosmulheresdefe.com.br`).

---

## Resumo

1. Criar projeto no Vercel
2. Adicionar `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY`
3. Fazer deploy
4. Atualizar `ADMIN_APPROVAL_BASE_URL` com a URL de produção
