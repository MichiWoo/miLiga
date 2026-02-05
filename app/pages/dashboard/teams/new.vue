<script setup lang="ts">
import { ArrowLeft, Save } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()
const router = useRouter()

const loading = ref(false)
const name = ref('')
const coachName = ref('')

// Get current user's league
const { data: league } = await useAsyncData('my-league-for-team', async () => {
  const { data: { session } } = await supabase.auth.getSession()
  if (!session?.user) return null
  
  const { data } = await supabase
    .from('leagues')
    .select('id')
    .eq('owner_id', session.user.id)
    .single()
  return data
})

const handleCreateTeam = async () => {
  if (!league.value?.id || !name.value) return

  try {
    loading.value = true
    
    const { error } = await supabase
      .from('teams')
      .insert({
        league_id: league.value.id,
        name: name.value,
        coach_name: coachName.value || null,
      })

    if (error) throw error

    router.push('/dashboard/teams')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8 max-w-2xl">
      <div class="space-y-6">
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink to="/dashboard/teams">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Equipos
          </NuxtLink>
        </Button>

        <Card>
          <CardHeader>
            <CardTitle>Nuevo Equipo</CardTitle>
            <CardDescription>
              Registra un nuevo club en tu liga.
            </CardDescription>
          </CardHeader>
          <CardContent class="space-y-4">
            <div class="space-y-2">
              <Label for="name">Nombre del Equipo *</Label>
              <Input 
                id="name" 
                v-model="name" 
                placeholder="Ej: Los Tigres FC" 
                required 
              />
            </div>

            <div class="space-y-2">
              <Label for="coach">Director Técnico</Label>
              <Input 
                id="coach" 
                v-model="coachName" 
                placeholder="Ej: Juan Pérez" 
              />
            </div>
          </CardContent>
          <CardFooter class="flex justify-end gap-2">
            <Button variant="outline" as-child>
              <NuxtLink to="/dashboard/teams">Cancelar</NuxtLink>
            </Button>
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading || !name"
              @click="handleCreateTeam"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Guardando...' : 'Guardar Equipo' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
