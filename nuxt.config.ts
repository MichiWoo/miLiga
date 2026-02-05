// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2025-07-15',
  devtools: { enabled: true },
  css: ['~/assets/css/tailwind.css'],
  modules: [
    '@nuxt/test-utils',
    '@nuxtjs/supabase',
    'shadcn-nuxt',
    '@nuxtjs/tailwindcss'
  ],
  shadcn: {
    prefix: '',
    componentDir: './app/components/ui'
  },
  supabase: {
    redirect: false
  }
})