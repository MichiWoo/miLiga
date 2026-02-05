<script setup lang="ts">
import { ArrowLeft, Save, Trash2, Users, Calendar } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()

const tournamentId = route.params.id as string
const tournament = ref<any>(null)
const name = ref('')
const format = ref<'league' | 'bracket'>('league')
const status = ref('upcoming')
const doubleRound = ref(false)
const loading = ref(false)

onMounted(async () => {
  const { data } = await supabase
    .from('tournaments')
    .select('*, seasons(id, name)')
    .eq('id', tournamentId)
    .single()
  
  tournament.value = data
  if (data) {
    name.value = data.name || ''
    format.value = data.format || 'league'
    status.value = data.status || 'upcoming'
    doubleRound.value = data.config?.doubleRound || false
  }
})

const handleUpdate = async () => {
  try {
    loading.value = true
    
    const { error } = await supabase
      .from('tournaments')
      .update({
        name: name.value,
        format: format.value,
        status: status.value,
        config: { doubleRound: doubleRound.value },
      })
      .eq('id', tournamentId)

    if (error) throw error

    router.push(`/dashboard/seasons/${tournament.value?.seasons?.id}/tournaments`)
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const handleDelete = async () => {
  if (!confirm('¿Eliminar este torneo? Se eliminarán todos los partidos y equipos asociados.')) return
  
  await supabase.from('matches').delete().eq('tournament_id', tournamentId)
  await supabase.from('tournament_teams').delete().eq('tournament_id', tournamentId)
  await supabase.from('tournaments').delete().eq('id', tournamentId)
  
  router.push(`/dashboard/seasons/${tournament.value?.seasons?.id}/tournaments`)
}
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8 max-w-2xl">
      <div class="space-y-6">
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink :to="`/dashboard/seasons/${tournament?.seasons?.id || ''}/tournaments`">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Torneos
          </NuxtLink>
        </Button>

        <Card v-if="tournament">
          <CardHeader>
            <CardTitle>Editar Torneo</CardTitle>
            <CardDescription>{{ tournament.seasons?.name }}</CardDescription>
          </CardHeader>
          <CardContent class="space-y-6">
            <div class="space-y-2">
              <Label for="name">Nombre del Torneo *</Label>
              <Input 
                id="name" 
                v-model="name" 
                placeholder="Nombre del torneo" 
              />
            </div>

            <div class="space-y-2">
              <Label>Formato</Label>
              <div class="flex gap-4">
                <label class="flex items-center gap-2 cursor-pointer">
                  <input 
                    type="radio" 
                    value="league" 
                    v-model="format"
                    class="w-4 h-4"
                  />
                  <span>Liga (Todos vs Todos)</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                  <input 
                    type="radio" 
                    value="bracket" 
                    v-model="format"
                    class="w-4 h-4"
                  />
                  <span>Eliminatoria</span>
                </label>
              </div>
            </div>

            <div v-if="format === 'league'" class="flex items-center gap-2">
              <input 
                type="checkbox" 
                id="doubleRound" 
                v-model="doubleRound"
                class="w-4 h-4"
              />
              <Label for="doubleRound" class="cursor-pointer">Ida y Vuelta (2 vueltas)</Label>
            </div>

            <div class="space-y-2">
              <Label>Estado</Label>
              <div class="flex gap-4">
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="upcoming" v-model="status" class="w-4 h-4" />
                  <span>Próximo</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="ongoing" v-model="status" class="w-4 h-4" />
                  <span>En curso</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="finished" v-model="status" class="w-4 h-4" />
                  <span>Finalizado</span>
                </label>
              </div>
            </div>

            <!-- Quick Links -->
            <div class="flex gap-2 pt-4 border-t">
              <Button variant="outline" as-child class="flex-1">
                <NuxtLink :to="`/dashboard/tournaments/${tournamentId}/matches`">
                  <Calendar class="w-4 h-4 mr-2" />
                  Ver Partidos
                </NuxtLink>
              </Button>
            </div>
          </CardContent>
          <CardFooter class="flex justify-between">
            <Button 
              variant="destructive" 
              @click="handleDelete"
            >
              <Trash2 class="w-4 h-4 mr-2" />
              Eliminar
            </Button>
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading || !name"
              @click="handleUpdate"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Guardando...' : 'Guardar' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
