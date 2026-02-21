# Como deixar o Mulheres de Fé diferente do Homens de Fé

## O que já está diferente

- **Cores:** tema rosa/vinho (wine, cream, rose) em vez do tema escuro
- **Textos:** Bem-vinda, Inscritas, etc. (feminino)
- **Supabase:** projeto separado (uqqkriieflyazaroszeb)
- **Título:** "Retiros Mulheres de Fé"
- **E-mails:** assinados como "Mulheres de Fé"

---

## O que você pode personalizar

### 1. Logo próprio

Substitua o arquivo em `src/assets/logo-mulheres.png` pelo logo oficial das Mulheres de Fé.

Se ainda estiver usando o logo do Homens de Fé, troque por um logo exclusivo.

### 2. Imagem de fundo

Coloque `fundo-mulheres.jpg` na pasta `public/`. O CSS já está configurado para usar esse arquivo.

Use uma imagem que combine com a identidade (ex.: flores, natureza).

### 3. Imagem para redes sociais

No `index.html`, as tags `og:image` e `twitter:image` ainda apontam para uma imagem genérica. Para links compartilhados no WhatsApp/Facebook ficarem com a cara do Mulheres de Fé:

1. Crie ou escolha uma imagem (ex.: 1200x630 px)
2. Hospede em algum lugar público (ex.: Vercel, Imgur)
3. Atualize no `index.html`:

```html
<meta property="og:image" content="URL_DA_SUA_IMAGEM" />
<meta name="twitter:image" content="URL_DA_SUA_IMAGEM" />
```

### 4. Domínio próprio

Use um domínio específico, por exemplo:
- Homens de Fé: `homensdefe.com.br` ou similar
- Mulheres de Fé: `mulheresdefe.com.br` ou `retirosmulheresdefe.com.br`

Configure no Vercel em **Settings** → **Domains**.

### 5. Favicon

Substitua o `vite.svg` em `public/` por um ícone das Mulheres de Fé e atualize no `index.html`:

```html
<link rel="icon" type="image/png" href="/favicon-mulheres.png" />
```

### 6. Logo nos e-mails

Configure o secret `EMAIL_LOGO_URL` no Supabase com a URL pública do logo para os e-mails enviados:

```powershell
npx supabase secrets set EMAIL_LOGO_URL="https://seu-dominio.com/logo-mulheres.png"
```

---

## Resumo

| Item              | Onde alterar                          |
|-------------------|----------------------------------------|
| Logo do site      | `src/assets/logo-mulheres.png`        |
| Fundo da tela     | `public/fundo-mulheres.jpg`            |
| Imagem redes sociais | `index.html` (og:image, twitter:image) |
| Favicon           | `public/` + `index.html`               |
| Domínio           | Vercel → Domains                       |
| Logo nos e-mails  | Secret `EMAIL_LOGO_URL`               |
