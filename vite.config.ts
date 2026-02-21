import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import { VitePWA } from 'vite-plugin-pwa';

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: 'autoUpdate',
      manifest: {
        name: 'Retiros Mulheres de Fé',
        short_name: 'Mulheres de Fé',
        description: 'Plataforma de gestão de retiros Mulheres de Fé',
        theme_color: '#722F37',
        background_color: '#faf8f5',
        display: 'standalone',
        icons: [
          {
            src: '/logo-mulheres.png',
            sizes: '192x192',
            type: 'image/png',
            purpose: 'any maskable',
          },
          {
            src: '/logo-mulheres.png',
            sizes: '512x512',
            type: 'image/png',
            purpose: 'any maskable',
          },
        ],
      },
    }),
  ],
  optimizeDeps: {
    exclude: ['lucide-react'],
  },
});
