# Desativar confirmação de e-mail no Supabase

O erro "E-mail ainda não confirmado" acontece porque o Supabase exige que o usuário confirme o e-mail antes de fazer login. Como vocês usam **aprovação manual pelo admin**, essa confirmação não é necessária.

## Passos

1. Acesse o [Supabase Dashboard](https://supabase.com/dashboard)
2. Selecione o projeto **Mulheres de Fé** (uqqkriieflyazaroszeb)
3. No menu lateral, vá em **Authentication** → **Providers**
4. Clique em **Email**
5. Desative a opção **"Confirm email"** (ou "Confirmar e-mail")
6. Clique em **Save**

![Localização: Authentication → Providers → Email → Confirm email OFF]

Depois disso, quando o admin aprovar a conta pelo link do e-mail, o usuário poderá fazer login normalmente sem precisar confirmar o e-mail antes.
