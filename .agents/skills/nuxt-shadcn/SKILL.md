---
name: nuxt-shadcn
description: Use when building UI with shadcn-vue in a Nuxt 3 project. Covers the shadcn-nuxt module, tailwind integration, and auto-imports.
---

# Nuxt Shadcn-Vue

Integration of `shadcn-vue` into Nuxt 3 using the `shadcn-nuxt` module.

## Setup

1. Install the module: `npx nuxi@latest module add shadcn-nuxt`
2. Configure `nuxt.config.ts`:

```ts
export default defineNuxtConfig({
  modules: ['@nuxtjs/tailwindcss', 'shadcn-nuxt'],
  shadcn: {
    /**
     * Prefix for all the imported components
     */
    prefix: '',
    /**
     * Directory that the component lives in.
     * @default "./components/ui"
     */
    componentDir: './components/ui'
  }
})
```

## Usage

- Components in `components/ui` are **auto-imported**. No need to manually import `Button`, `Card`, etc.
- Use `shadcn-vue` CLI to add new components: `npx shadcn-vue@latest add button`

## Best Practices

- **Theming:** Use `assets/css/tailwind.css` for global styles and shadcn variables.
- **Prefixing:** If you have existing components with similar names, use the `prefix` option in `nuxt.config.ts`.
- **Hydration:** Ensure components that use browser APIs (like Dialog or Popover) are wrapped in `<ClientOnly>` if they cause hydration mismatches.

## References
- [shadcn-vue Docs](https://www.shadcn-vue.com/docs/installation/nuxt.html)
- [shadcn-nuxt GitHub](https://github.com/ZoliSync/shadcn-nuxt)
