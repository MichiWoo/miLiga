<script setup lang="ts">
import { Settings, Plus, Trophy } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()

const { data: league } = await useAsyncData('my-league', async () => {
  const { data: { session } } = await supabase.auth.getSession()
  
  if (!session?.user) return null
  
  const { data } = await supabase
    .from('leagues')
    .select('*')
    .eq('owner_id', session.user.id)
    .single()
  return data
})
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8">
      <div v-if="league" class="space-y-8">
        <header class="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
          <div>
            <h1 class="text-3xl font-bold tracking-tight text-aquamarine-800">Panel de {{ league.name }}</h1>
            <p class="text-muted-foreground">Bienvenido al centro de mando de tu liga.</p>
          </div>
          <div class="flex gap-2">
            <Button variant="outline" size="sm">
              <Settings class="w-4 h-4 mr-2" />
              Ajustes
            </Button>
            <Button size="sm" class="bg-aquamarine-600 hover:bg-aquamarine-700">
              <Plus class="w-4 h-4 mr-2" />
              Nuevo Torneo
            </Button>
          </div>
        </header>

        <!-- Dynamic Grid Stats (Placeholder) -->
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <Card v-for="i in 4" :key="i" class="border-none shadow-sm">
            <CardHeader class="pb-2">
              <CardDescription>Métrica {{ i }}</CardDescription>
              <CardTitle class="text-2xl">0</CardTitle>
            </CardHeader>
          </Card>
        </div>

        <!-- Quick Actions / Status -->
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
          <Card class="lg:col-span-2">
            <CardHeader>
              <CardTitle>Actividad Reciente</CardTitle>
              <CardDescription>Aquí aparecerán tus próximos partidos y resultados.</CardDescription>
            </CardHeader>
            <CardContent class="h-[300px] flex items-center justify-center text-muted-foreground border-t">
              Aún no hay actividad registrada.
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Configuración Rápida</CardTitle>
            </CardHeader>
            <CardContent class="space-y-4">
              <NuxtLink to="/dashboard/teams" class="flex items-center gap-3 p-3 rounded-lg border border-aquamarine-100 bg-aquamarine-50/50 hover:bg-aquamarine-100 transition-colors cursor-pointer">
                <div class="w-8 h-8 rounded-full bg-aquamarine-200 flex items-center justify-center text-aquamarine-700">1</div>
                <div class="flex-1">
                  <p class="text-sm font-medium">Registrar Equipos</p>
                  <p class="text-xs text-muted-foreground">Añade los primeros clubes.</p>
                </div>
              </NuxtLink>
              <NuxtLink to="/dashboard/seasons" class="flex items-center gap-3 p-3 rounded-lg border border-pale-sky-100 bg-pale-sky-50/50 hover:bg-pale-sky-100 transition-colors cursor-pointer">
                <div class="w-8 h-8 rounded-full bg-pale-sky-200 flex items-center justify-center text-pale-sky-700">2</div>
                <div class="flex-1">
                  <p class="text-sm font-medium">Crear Temporada</p>
                  <p class="text-xs text-muted-foreground">Prepara el calendario.</p>
                </div>
              </NuxtLink>
            </CardContent>
          </Card>
        </div>
      </div>

      <div v-else class="flex flex-col items-center justify-center h-[60vh] text-center space-y-4">
        <Card class="max-w-md p-8">
          <Trophy class="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <h2 class="text-xl font-bold">Parece que aún no tienes una liga</h2>
          <p class="text-muted-foreground py-2">
            Para empezar a gestionar torneos, primero debes configurar tu organización.
          </p>
          <Button class="mt-4 bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink to="/setup-league">Empezar ahora</NuxtLink>
          </Button>
        </Card>
      </div>
    </main>
  </div>
</template>
