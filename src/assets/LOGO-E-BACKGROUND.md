# Identidade Visual - Retiro Mulheres de Fé

## Logo

**Onde substituir:** Coloque o arquivo `logo-mulheres.png` em `src/assets/`.

O código já está configurado para usar este arquivo nos seguintes componentes:
- `src/components/Auth.tsx` (linha 6)
- `src/components/Admindashboard.tsx` (linha 8)
- `src/components/PublicRegistration.tsx` (linha 7)

**Arquivo atual:** Uma cópia temporária de `logo-homens-de-fe.png` foi criada como `logo-mulheres.png`. Substitua pelo novo logo quando estiver pronto.

---

## Imagem de Fundo

**Onde substituir:** Coloque `background.jpg` em `src/assets/` para uma imagem floral leve e clara.

**Arquivo de estilos:** `src/index.css` (linha 19)

Atualmente usa `app-background.png` como placeholder. Para usar sua imagem floral:
1. Adicione `background.jpg` em `src/assets/`
2. Em `src/index.css`, altere a linha:
   ```css
   background-image: url('./assets/background.jpg');
   ```
