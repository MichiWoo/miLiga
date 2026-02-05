<script setup lang="ts">
import { ArrowLeft, Save, Trash2 } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()

const teamId = route.params.id as string
const loading = ref(false)
const name = ref('')
const coachName = ref('')

// Fetch team data
const { data: team } = await useAsyncData(`team-${teamId}`, async () => {
  const { data } = await supabase
    .from('teams')
    .select('*')
    .eq('id', teamId)
    .single()
  return data
})

// Populate form
watchEffect(() => {
  if (team.value) {
    name.value = team.value.name || ''
    coachName.value = team.value.coach_name || ''
  }
})

const handleUpdateTeam = async () => {
  if (!name.value) return

  try {
    loading.value = true
    
    const { error } = await supabase
      .from('teams')
      .update({
        name: name.value,
        coach_name: coachName.value || null,
      })
      .eq('id', teamId)

    if (error) throw error

    router.push('/dashboard/teams')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const handleDeleteTeam = async () => {
  if (!confirm('¿Estás seguro de eliminar este equipo? Esta acción no se puede deshacer.')) return

  try {
    await supabase.from('teams').delete().eq('id', teamId)
    router.push('/dashboard/teams')
  } catch (error: any) {
    alert(error.message)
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

        <Card v-if="team">
          <CardHeader>
            <CardTitle>Editar Equipo</CardTitle>
            <CardDescription>
              Modifica la información de {{ team.name }}.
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
          <CardFooter class="flex justify-between">
            <Button variant="destructive" @click="handleDeleteTeam">
              <Trash2 class="w-4 h-4 mr-2" />
              Eliminar
            </Button>
            <div class="flex gap-2">
              <Button variant="outline" as-child>
                <NuxtLink to="/dashboard/teams">Cancelar</NuxtLink>
              </Button>
              <Button 
                class="bg-aquamarine-600 hover:bg-aquamarine-700"
                :disabled="loading || !name"
                @click="handleUpdateTeam"
              >
                <Save class="w-4 h-4 mr-2" />
                {{ loading ? 'Guardando...' : 'Guardar Cambios' }}
              </Button>
            </div>
          </CardFooter>
        </Card>

        <Card v-else class="p-12 text-center">
          <p class="text-muted-foreground">Equipo no encontrado.</p>
        </Card>
      </div>
    </main>
  </div>
</template>
