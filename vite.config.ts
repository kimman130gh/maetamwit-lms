import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import { VitePWA } from 'vite-plugin-pwa';

// ใช้ './' เพื่อให้โฮสต์บน GitHub Pages ได้ทั้ง root domain และ subpath (/maetamwit-lms/)
export default defineConfig({
  base: './',
  plugins: [
    react(),
    tailwindcss(),
    VitePWA({
      registerType: 'autoUpdate',
      includeAssets: ['icons/icon.svg'],
      manifest: {
        id: './',
        name: 'Maetamwit LMS — ห้องเรียนออนไลน์ไร้กระดาษ',
        short_name: 'Maetamwit LMS',
        description: 'ระบบการเรียนการสอนออนไลน์ไร้กระดาษพร้อมใบงานอัตโนมัติ โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
        theme_color: '#0f2a55',
        background_color: '#f8fafc',
        display: 'standalone',
        orientation: 'any',
        start_url: './',
        scope: './',
        lang: 'th',
        icons: [
          {
            src: 'icons/icon.svg',
            sizes: 'any',
            type: 'image/svg+xml',
            purpose: 'any maskable',
          },
        ],
      },
      workbox: {
        globPatterns: ['**/*.{js,css,html,ico,png,svg,woff2}'],
        cleanupOutdatedCaches: true,
        clientsClaim: true,
        skipWaiting: true,
        navigateFallback: 'index.html',
      },
    }),
  ],
});
