# Como transformar em app (PWA)

O projeto está configurado como **PWA (Progressive Web App)**. O usuário pode "instalar" o site no celular como se fosse um app.

## Passos para ativar

### 1. Instalar a dependência

```powershell
cd c:\Users\User\retiro_mulheres
npm install
```

### 2. Ícone do app

Para o ícone na tela inicial do celular, copie o logo para a pasta `public/`:

```
Copie: src/assets/logo-mulheres.png
Para:  public/logo-mulheres.png
```

Se o logo não existir em `public/`, o app ainda funciona, mas o ícone pode aparecer genérico.

### 3. Fazer o build e publicar

```powershell
npm run build
```

Depois faça o deploy no Vercel (ou outro host). O PWA só funciona em **HTTPS**.

---

## Como o usuário instala no celular

### Android (Chrome)

1. Acesse o site (ex.: mulheresdefemga.com.br)
2. Toque no menu (⋮) → **"Instalar app"** ou **"Adicionar à tela inicial"**
3. Confirme

### iPhone (Safari)

1. Acesse o site no Safari
2. Toque no botão **Compartilhar** (quadrado com seta)
3. Role e toque em **"Adicionar à Tela de Início"**
4. Confirme

---

## App nas lojas (opcional)

Se quiser publicar na **Google Play** ou **App Store**, é preciso usar **Capacitor** ou **TWA**. Isso exige mais configuração. O PWA já permite instalar direto pelo navegador, sem passar pelas lojas.
