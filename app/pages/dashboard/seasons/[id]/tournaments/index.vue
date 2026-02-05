<script setup lang="ts">
import { ArrowLeft, Plus, Trophy, MoreVertical, Pencil, Trash2, Play, CheckCircle, Clock } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const supabase = useSupabaseClient()

const seasonId = route.params.id as string
const season = ref<any>(null)
const tournaments = ref<any[]>([])
const loading = ref(true)

onMounted(async () => {
  try {
    // Get season
    const { data: seasonData } = await supabase
      .from('seasons')
      .select('*')
      .eq('id', seasonId)
      .single()
    
    season.value = seasonData

    // Get tournaments
    const { data: tournamentsData } = await supabase
      .from('tournaments')
      .select('*')
      .eq('season_id', seasonId)
      .order('created_at', { ascending: false })
    
    tournaments.value = tournamentsData || []
  } finally {
    loading.value = false
  }
})

const refreshTournaments = async () => {
  const { data } = await supabase
    .from('tournaments')
    .select('*')
    .eq('season_id', seasonId)
    .order('created_at', { ascending: false })
  tournaments.value = data || []
}

const deleteTournament = async (tournamentId: string) => {
  if (!confirm('¿Eliminar este torneo? Se eliminarán todos sus partidos.')) return
  
  await supabase.from('tournaments').delete().eq('id', tournamentId)
  refreshTournaments()
}

const getStatusConfig = (status: string) => {
  const configs: Record<string, { label: string; color: string; icon: any }> = {
    upcoming: { label: 'Próximo', color: 'bg-yellow-100 text-yellow-700', icon: Clock },
    ongoing: { label: 'En curso', color: 'bg-aquamarine-100 text-aquamarine-700', icon: Play },
    finished: { label: 'Finalizado', color: 'bg-gray-100 text-gray-700', icon: CheckCircle },
  }
  return configs[status] || configs.upcoming
}

const getFormatLabel = (format: string) => {
  return format === 'league' ? 'Liga' : 'Eliminatoria'
}
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8">
      <div class="space-y-6">
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink to="/dashboard/seasons">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Temporadas
          </NuxtLink>
        </Button>

        <!-- Header -->
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <h1 class="text-2xl font-bold tracking-tight">
              Torneos de {{ season?.name || '...' }}
            </h1>
            <p class="text-muted-foreground">Gestiona los torneos de esta temporada.</p>
          </div>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink :to="`/dashboard/seasons/${seasonId}/tournaments/new`">
              <Plus class="w-4 h-4 mr-2" />
              Nuevo Torneo
            </NuxtLink>
          </Button>
        </div>

        <!-- Tournaments List -->
        <div v-if="tournaments.length > 0" class="grid gap-4">
          <Card v-for="tournament in tournaments" :key="tournament.id" class="hover:shadow-md transition-shadow">
            <CardHeader class="flex flex-row items-center justify-between space-y-0">
              <div class="flex items-center gap-4">
                <div class="w-12 h-12 rounded-lg bg-pale-sky-100 text-pale-sky-600 flex items-center justify-center">
                  <Trophy class="w-6 h-6" />
                </div>
                <div>
                  <div class="flex items-center gap-2">
                    <CardTitle class="text-lg">{{ tournament.name }}</CardTitle>
                    <span 
                      class="text-xs px-2 py-0.5 rounded-full"
                      :class="getStatusConfig(tournament.status).color"
                    >
                      {{ getStatusConfig(tournament.status).label }}
                    </span>
                  </div>
                  <CardDescription>
                    Formato: {{ getFormatLabel(tournament.format) }}
                  </CardDescription>
                </div>
              </div>
              
              <div class="flex items-center gap-2">
                <DropdownMenu>
                  <DropdownMenuTrigger as-child>
                    <Button variant="ghost" size="icon" class="h-8 w-8">
                      <MoreVertical class="w-4 h-4" />
                    </Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem as-child>
                      <NuxtLink :to="`/dashboard/tournaments/${tournament.id}`">
                        <Pencil class="w-4 h-4 mr-2" />
                        Editar
                      </NuxtLink>
                    </DropdownMenuItem>
                    <DropdownMenuItem as-child>
                      <NuxtLink :to="`/dashboard/tournaments/${tournament.id}/matches`">
                        <Trophy class="w-4 h-4 mr-2" />
                        Ver Partidos
                      </NuxtLink>
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem class="text-destructive" @click="deleteTournament(tournament.id)">
                      <Trash2 class="w-4 h-4 mr-2" />
                      Eliminar
                    </DropdownMenuItem>
                  </DropdownMenuContent>
                </DropdownMenu>
              </div>
            </CardHeader>
          </Card>
        </div>

        <!-- Empty State -->
        <Card v-else class="p-12 text-center">
          <Trophy class="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <h3 class="text-lg font-semibold">No hay torneos</h3>
          <p class="text-muted-foreground mb-4">Crea tu primer torneo en esta temporada.</p>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink :to="`/dashboard/seasons/${seasonId}/tournaments/new`">
              <Plus class="w-4 h-4 mr-2" />
              Crear Torneo
            </NuxtLink>
          </Button>
        </Card>
      </div>
    </main>
  </div>
</template>
