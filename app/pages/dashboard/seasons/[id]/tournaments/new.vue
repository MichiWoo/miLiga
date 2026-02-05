<script setup lang="ts">
import { ArrowLeft, Save, Users } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()

const seasonId = route.params.id as string
const loading = ref(false)
const name = ref('')
const format = ref<'league' | 'bracket'>('league')
const doubleRound = ref(false)
const selectedTeams = ref<string[]>([])

const season = ref<any>(null)
const teams = ref<any[]>([])

onMounted(async () => {
  // Get season
  const { data: seasonData } = await supabase
    .from('seasons')
    .select('*, leagues(id)')
    .eq('id', seasonId)
    .single()
  
  season.value = seasonData

  // Get teams from the league
  if (seasonData?.leagues?.id) {
    const { data: teamsData } = await supabase
      .from('teams')
      .select('id, name, logo_url')
      .eq('league_id', seasonData.leagues.id)
      .order('name')
    
    teams.value = teamsData || []
  }
})

const toggleTeam = (teamId: string) => {
  const index = selectedTeams.value.indexOf(teamId)
  if (index > -1) {
    selectedTeams.value.splice(index, 1)
  } else {
    selectedTeams.value.push(teamId)
  }
}

const selectAll = () => {
  selectedTeams.value = teams.value.map(t => t.id)
}

const deselectAll = () => {
  selectedTeams.value = []
}

const handleCreate = async () => {
  if (!name.value || selectedTeams.value.length < 2) return

  try {
    loading.value = true
    
    // Create tournament
    const { data: tournament, error } = await supabase
      .from('tournaments')
      .insert({
        season_id: seasonId,
        name: name.value,
        format: format.value,
        status: 'upcoming',
        config: { doubleRound: doubleRound.value },
      })
      .select()
      .single()

    if (error) throw error

    // Add teams to tournament
    const teamInserts = selectedTeams.value.map(teamId => ({
      tournament_id: tournament.id,
      team_id: teamId,
    }))

    const { error: teamsError } = await supabase
      .from('tournament_teams')
      .insert(teamInserts)

    if (teamsError) throw teamsError

    router.push(`/dashboard/seasons/${seasonId}/tournaments`)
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
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink :to="`/dashboard/seasons/${seasonId}/tournaments`">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Torneos
          </NuxtLink>
        </Button>

        <Card>
          <CardHeader>
            <CardTitle>Nuevo Torneo</CardTitle>
            <CardDescription>
              Crea un torneo en {{ season?.name || 'esta temporada' }}.
            </CardDescription>
          </CardHeader>
          <CardContent class="space-y-6">
            <div class="space-y-2">
              <Label for="name">Nombre del Torneo *</Label>
              <Input 
                id="name" 
                v-model="name" 
                placeholder="Ej: Liga Principal" 
                required 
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
                class="w-4 h-4 rounded border-gray-300"
              />
              <Label for="doubleRound" class="cursor-pointer">Ida y Vuelta (2 vueltas)</Label>
            </div>

            <div class="space-y-3">
              <div class="flex items-center justify-between">
                <Label>Equipos Participantes *</Label>
                <div class="flex gap-2 text-sm">
                  <button type="button" class="text-aquamarine-600 hover:underline" @click="selectAll">
                    Todos
                  </button>
                  <span class="text-muted-foreground">|</span>
                  <button type="button" class="text-muted-foreground hover:underline" @click="deselectAll">
                    Ninguno
                  </button>
                </div>
              </div>
              
              <div v-if="teams.length === 0" class="p-4 bg-muted rounded-lg text-center text-muted-foreground">
                <Users class="w-8 h-8 mx-auto mb-2" />
                <p>No hay equipos registrados.</p>
                <NuxtLink to="/dashboard/teams/new" class="text-aquamarine-600 hover:underline text-sm">
                  Crear equipo
                </NuxtLink>
              </div>

              <div v-else class="grid grid-cols-2 gap-2 max-h-64 overflow-y-auto">
                <label 
                  v-for="team in teams" 
                  :key="team.id"
                  class="flex items-center gap-3 p-3 rounded-lg border cursor-pointer transition-colors"
                  :class="selectedTeams.includes(team.id) ? 'border-aquamarine-500 bg-aquamarine-50' : 'border-muted hover:bg-muted/50'"
                >
                  <input 
                    type="checkbox" 
                    :value="team.id"
                    :checked="selectedTeams.includes(team.id)"
                    @change="toggleTeam(team.id)"
                    class="w-4 h-4 rounded"
                  />
                  <div class="w-8 h-8 rounded-full bg-muted flex items-center justify-center overflow-hidden">
                    <img 
                      v-if="team.logo_url" 
                      :src="team.logo_url" 
                      :alt="team.name"
                      class="w-full h-full object-cover"
                    />
                    <Users v-else class="w-4 h-4 text-muted-foreground" />
                  </div>
                  <span class="text-sm font-medium truncate">{{ team.name }}</span>
                </label>
              </div>

              <p class="text-sm text-muted-foreground">
                {{ selectedTeams.length }} equipo(s) seleccionado(s)
                <span v-if="selectedTeams.length < 2" class="text-destructive">(mínimo 2)</span>
              </p>
            </div>
          </CardContent>
          <CardFooter class="flex justify-end gap-2">
            <Button variant="outline" as-child>
              <NuxtLink :to="`/dashboard/seasons/${seasonId}/tournaments`">Cancelar</NuxtLink>
            </Button>
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading || !name || selectedTeams.length < 2"
              @click="handleCreate"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Creando...' : 'Crear Torneo' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
