<script setup lang="ts">
const user = useSupabaseUser()
const router = useRouter()

// Protected route logic
if (!user.value) {
  router.push('/auth')
}
</script>

<template>
  <div class="p-8">
    <h1 class="text-2xl font-bold">Dashboard</h1>
    <p v-if="user">Bienvenido, {{ user.email }}</p>
  </div>
</template>
