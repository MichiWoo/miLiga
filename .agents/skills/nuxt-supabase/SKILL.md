---
name: nuxt-supabase
description: Use when building Nuxt 3 applications with @nuxtjs/supabase. Covers authentication, database client, SSR cookies, and middleware.
---

# Nuxt Supabase

Integrating Supabase with Nuxt 3 using the official `@nuxtjs/supabase` module.

## Core Composables

| Composable | Description |
|------------|-------------|
| `useSupabaseClient()` | Access the Supabase client instance (PostgreSQL, Storage, Edge Functions). |
| `useSupabaseUser()` | Reactive property to access the currently authenticated user. |
| `useSupabaseAuthClient()` | Specific client for authentication operations. |

## Best Practices

### 1. Route Protection
Use Nuxt middleware to protect routes.

```ts
// middleware/auth.ts
export default defineNuxtRouteMiddleware((to, from) => {
  const user = useSupabaseUser()
  if (!user.value && to.path !== '/login') {
    return navigateTo('/login')
  }
})
```

### 2. Data Fetching (SSR)
Always use `useFetch` or `useAsyncData` to ensure data is fetched on the server and hydrated on the client.

```ts
const client = useSupabaseClient()
const { data: leagues } = await useAsyncData('leagues', async () => {
  const { data } = await client.from('leagues').select('*')
  return data
})
```

### 3. Server-Side Logic
For sensitive operations, use Nitro server routes (`server/api/`).
- Use `serverSupabaseClient(event)` and `serverSupabaseUser(event)` to access Supabase from the server.

## References
- [Nuxt Supabase Docs](https://supabase.nuxtjs.org/)
- [Row Level Security (RLS)](https://supabase.com/docs/guides/auth/row-level-security)
