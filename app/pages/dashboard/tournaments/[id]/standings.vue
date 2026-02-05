<script setup lang="ts">
import { ArrowLeft, Trophy } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const supabase = useSupabaseClient()

const tournamentId = route.params.id as string
const tournament = ref<any>(null)
const standings = ref<any[]>([])
const loading = ref(true)

onMounted(async () => {
  try {
    // Get tournament
    const { data: tournamentData } = await supabase
      .from('tournaments')
      .select('*, seasons(id, name)')
      .eq('id', tournamentId)
      .single()
    
    tournament.value = tournamentData

    // Get teams in tournament
    const { data: tournamentTeams } = await supabase
      .from('tournament_teams')
      .select('team_id, teams(id, name, logo_url)')
      .eq('tournament_id', tournamentId)
    
    const teams = tournamentTeams?.map((tt: any) => tt.teams) || []

    // Get all finished matches
    const { data: matches } = await supabase
      .from('matches')
      .select('*')
      .eq('tournament_id', tournamentId)
      .eq('status', 'finished')

    // Calculate standings
    const teamStats: Record<string, any> = {}
    
    teams.forEach((team: any) => {
      teamStats[team.id] = {
        team,
        played: 0,
        won: 0,
        drawn: 0,
        lost: 0,
        goalsFor: 0,
        goalsAgainst: 0,
        goalDifference: 0,
        points: 0,
      }
    })

    matches?.forEach((match: any) => {
      const home = teamStats[match.home_team_id]
      const away = teamStats[match.away_team_id]
      
      if (!home || !away) return

      home.played++
      away.played++
      home.goalsFor += match.home_score
      home.goalsAgainst += match.away_score
      away.goalsFor += match.away_score
      away.goalsAgainst += match.home_score

      if (match.home_score > match.away_score) {
        home.won++
        home.points += 3
        away.lost++
      } else if (match.home_score < match.away_score) {
        away.won++
        away.points += 3
        home.lost++
      } else {
        home.drawn++
        away.drawn++
        home.points += 1
        away.points += 1
      }
    })

    // Calculate goal difference and sort
    Object.values(teamStats).forEach((stats: any) => {
      stats.goalDifference = stats.goalsFor - stats.goalsAgainst
    })

    standings.value = Object.values(teamStats).sort((a: any, b: any) => {
      if (b.points !== a.points) return b.points - a.points
      if (b.goalDifference !== a.goalDifference) return b.goalDifference - a.goalDifference
      return b.goalsFor - a.goalsFor
    })
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8">
      <div class="space-y-6">
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink :to="`/dashboard/tournaments/${tournamentId}/matches`">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Partidos
          </NuxtLink>
        </Button>

        <!-- Header -->
        <div>
          <h1 class="text-2xl font-bold tracking-tight flex items-center gap-2">
            <Trophy class="w-6 h-6 text-aquamarine-600" />
            Tabla de Posiciones
          </h1>
          <p class="text-muted-foreground">{{ tournament?.name }}</p>
        </div>

        <!-- Standings Table -->
        <Card>
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead>
                <tr class="border-b bg-muted/50">
                  <th class="text-left p-4 font-medium">#</th>
                  <th class="text-left p-4 font-medium">Equipo</th>
                  <th class="text-center p-4 font-medium">PJ</th>
                  <th class="text-center p-4 font-medium">G</th>
                  <th class="text-center p-4 font-medium">E</th>
                  <th class="text-center p-4 font-medium">P</th>
                  <th class="text-center p-4 font-medium">GF</th>
                  <th class="text-center p-4 font-medium">GC</th>
                  <th class="text-center p-4 font-medium">DIF</th>
                  <th class="text-center p-4 font-medium text-aquamarine-600">PTS</th>
                </tr>
              </thead>
              <tbody>
                <tr 
                  v-for="(row, index) in standings" 
                  :key="row.team.id"
                  class="border-b last:border-0 hover:bg-muted/30"
                  :class="{ 'bg-aquamarine-50/50': index === 0 }"
                >
                  <td class="p-4 font-medium">{{ index + 1 }}</td>
                  <td class="p-4">
                    <div class="flex items-center gap-3">
                      <div class="w-8 h-8 rounded-full bg-muted flex items-center justify-center overflow-hidden">
                        <img 
                          v-if="row.team.logo_url" 
                          :src="row.team.logo_url" 
                          class="w-full h-full object-cover"
                        />
                      </div>
                      <span class="font-medium">{{ row.team.name }}</span>
                    </div>
                  </td>
                  <td class="text-center p-4">{{ row.played }}</td>
                  <td class="text-center p-4 text-green-600">{{ row.won }}</td>
                  <td class="text-center p-4 text-yellow-600">{{ row.drawn }}</td>
                  <td class="text-center p-4 text-red-600">{{ row.lost }}</td>
                  <td class="text-center p-4">{{ row.goalsFor }}</td>
                  <td class="text-center p-4">{{ row.goalsAgainst }}</td>
                  <td class="text-center p-4">
                    <span :class="row.goalDifference > 0 ? 'text-green-600' : row.goalDifference < 0 ? 'text-red-600' : ''">
                      {{ row.goalDifference > 0 ? '+' : '' }}{{ row.goalDifference }}
                    </span>
                  </td>
                  <td class="text-center p-4 font-bold text-aquamarine-600">{{ row.points }}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </Card>

        <!-- Legend -->
        <div class="text-sm text-muted-foreground">
          <p>PJ: Partidos Jugados | G: Ganados | E: Empates | P: Perdidos | GF: Goles a Favor | GC: Goles en Contra | DIF: Diferencia | PTS: Puntos</p>
        </div>
      </div>
    </main>
  </div>
</template>
