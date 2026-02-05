<script setup lang="ts">
import { ArrowLeft, Plus, Calendar, Play, CheckCircle, Clock, Trophy, RefreshCw } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const supabase = useSupabaseClient()

const tournamentId = route.params.id as string
const tournament = ref<any>(null)
const matches = ref<any[]>([])
const teams = ref<any[]>([])
const loading = ref(true)
const generating = ref(false)

onMounted(async () => {
  await loadData()
})

const loadData = async () => {
  try {
    loading.value = true
    
    // Get tournament with season info
    const { data: tournamentData } = await supabase
      .from('tournaments')
      .select('*, seasons(id, name, leagues(id))')
      .eq('id', tournamentId)
      .single()
    
    tournament.value = tournamentData

    // Get teams in tournament
    const { data: tournamentTeams } = await supabase
      .from('tournament_teams')
      .select('team_id, teams(id, name, logo_url)')
      .eq('tournament_id', tournamentId)
    
    teams.value = tournamentTeams?.map((tt: any) => tt.teams) || []

    // Get matches
    const { data: matchesData } = await supabase
      .from('matches')
      .select('*, home_team:home_team_id(id, name, logo_url), away_team:away_team_id(id, name, logo_url)')
      .eq('tournament_id', tournamentId)
      .order('round')
      .order('date')
    
    matches.value = matchesData || []
  } finally {
    loading.value = false
  }
}

const generateFixture = async () => {
  if (teams.value.length < 2) {
    alert('Se necesitan al menos 2 equipos para generar el fixture')
    return
  }
  
  if (matches.value.length > 0) {
    if (!confirm('Ya existen partidos. ¿Deseas regenerar el fixture? Los partidos actuales se eliminarán.')) {
      return
    }
    // Delete existing matches
    await supabase.from('matches').delete().eq('tournament_id', tournamentId)
  }

  try {
    generating.value = true
    
    const isDoubleRound = tournament.value?.config?.doubleRound || false
    
    // Round-robin algorithm
    const teamList = [...teams.value]
    const numTeams = teamList.length
    const isOdd = numTeams % 2 !== 0
    
    if (isOdd) {
      teamList.push(null) // bye
    }
    
    const numRounds = teamList.length - 1
    const matchesPerRound = teamList.length / 2
    const firstLegMatches: any[] = []
    
    for (let round = 0; round < numRounds; round++) {
      for (let match = 0; match < matchesPerRound; match++) {
        const home = teamList[match]
        const away = teamList[teamList.length - 1 - match]
        
        if (home && away) {
          firstLegMatches.push({
            tournament_id: tournamentId,
            home_team_id: home.id,
            away_team_id: away.id,
            round: round + 1,
            status: 'scheduled',
          })
        }
      }
      
      // Rotate teams (keep first team fixed)
      const last = teamList.pop()
      teamList.splice(1, 0, last)
    }
    
    // Create all matches (first leg + second leg if double round)
    let allMatches = [...firstLegMatches]
    
    if (isDoubleRound) {
      // Add second leg matches with swapped home/away
      const secondLegMatches = firstLegMatches.map(m => ({
        tournament_id: tournamentId,
        home_team_id: m.away_team_id,
        away_team_id: m.home_team_id,
        round: m.round + numRounds,
        status: 'scheduled',
      }))
      allMatches = [...firstLegMatches, ...secondLegMatches]
    }
    
    // Insert matches
    const { error } = await supabase.from('matches').insert(allMatches)
    
    if (error) throw error
    
    await loadData()
  } catch (error: any) {
    alert(error.message)
  } finally {
    generating.value = false
  }
}

const getStatusConfig = (status: string) => {
  const configs: Record<string, { label: string; color: string; icon: any }> = {
    scheduled: { label: 'Programado', color: 'bg-yellow-100 text-yellow-700', icon: Clock },
    live: { label: 'En vivo', color: 'bg-red-100 text-red-700', icon: Play },
    finished: { label: 'Finalizado', color: 'bg-green-100 text-green-700', icon: CheckCircle },
    cancelled: { label: 'Cancelado', color: 'bg-gray-100 text-gray-500', icon: Clock },
  }
  return configs[status] || configs.scheduled
}

const groupedMatches = computed(() => {
  const groups: Record<number, any[]> = {}
  matches.value.forEach(match => {
    const round = match.round || 1
    if (!groups[round]) groups[round] = []
    groups[round].push(match)
  })
  return groups
})
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8">
      <div class="space-y-6">
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink :to="`/dashboard/seasons/${tournament?.seasons?.id || ''}/tournaments`">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Torneos
          </NuxtLink>
        </Button>

        <!-- Header -->
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <h1 class="text-2xl font-bold tracking-tight">
              Partidos de {{ tournament?.name || '...' }}
            </h1>
            <p class="text-muted-foreground">
              {{ teams.length }} equipos • {{ matches.length }} partidos
            </p>
          </div>
          <div class="flex gap-2">
            <Button 
              variant="outline"
              :disabled="generating || teams.length < 2"
              @click="generateFixture"
            >
              <RefreshCw class="w-4 h-4 mr-2" :class="generating ? 'animate-spin' : ''" />
              {{ matches.length > 0 ? 'Regenerar' : 'Generar' }} Fixture
            </Button>
            <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
              <NuxtLink :to="`/dashboard/tournaments/${tournamentId}/standings`">
                <Trophy class="w-4 h-4 mr-2" />
                Tabla
              </NuxtLink>
            </Button>
          </div>
        </div>

        <!-- Matches by Round -->
        <div v-if="Object.keys(groupedMatches).length > 0" class="space-y-6">
          <Card v-for="(roundMatches, round) in groupedMatches" :key="round">
            <CardHeader class="pb-3">
              <CardTitle class="text-lg">Jornada {{ round }}</CardTitle>
            </CardHeader>
            <CardContent class="space-y-3">
              <NuxtLink 
                v-for="match in roundMatches" 
                :key="match.id"
                :to="`/dashboard/tournaments/${tournamentId}/matches/${match.id}`"
                class="flex items-center gap-4 p-4 rounded-lg border hover:bg-muted/50 transition-colors"
              >
                <!-- Home Team -->
                <div class="flex-1 flex items-center justify-end gap-3">
                  <span class="font-medium text-right">{{ match.home_team?.name || 'TBD' }}</span>
                  <div class="w-10 h-10 rounded-full bg-muted flex items-center justify-center overflow-hidden">
                    <img 
                      v-if="match.home_team?.logo_url" 
                      :src="match.home_team.logo_url" 
                      class="w-full h-full object-cover"
                    />
                  </div>
                </div>

                <!-- Score -->
                <div class="flex-shrink-0 w-24 text-center">
                  <div v-if="match.status === 'finished'" class="text-2xl font-bold">
                    {{ match.home_score }} - {{ match.away_score }}
                  </div>
                  <div v-else class="text-sm text-muted-foreground">
                    <span 
                      class="px-2 py-1 rounded-full text-xs"
                      :class="getStatusConfig(match.status).color"
                    >
                      {{ getStatusConfig(match.status).label }}
                    </span>
                  </div>
                </div>

                <!-- Away Team -->
                <div class="flex-1 flex items-center gap-3">
                  <div class="w-10 h-10 rounded-full bg-muted flex items-center justify-center overflow-hidden">
                    <img 
                      v-if="match.away_team?.logo_url" 
                      :src="match.away_team.logo_url" 
                      class="w-full h-full object-cover"
                    />
                  </div>
                  <span class="font-medium">{{ match.away_team?.name || 'TBD' }}</span>
                </div>
              </NuxtLink>
            </CardContent>
          </Card>
        </div>

        <!-- Empty State -->
        <Card v-else class="p-12 text-center">
          <Calendar class="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <h3 class="text-lg font-semibold">No hay partidos</h3>
          <p class="text-muted-foreground mb-4">
            Genera el fixture para crear los partidos automáticamente.
          </p>
          <Button 
            class="bg-aquamarine-600 hover:bg-aquamarine-700"
            :disabled="generating || teams.length < 2"
            @click="generateFixture"
          >
            <RefreshCw class="w-4 h-4 mr-2" :class="generating ? 'animate-spin' : ''" />
            Generar Fixture
          </Button>
        </Card>
      </div>
    </main>
  </div>
</template>
