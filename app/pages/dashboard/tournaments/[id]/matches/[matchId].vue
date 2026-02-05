<script setup lang="ts">
import { ArrowLeft, Save } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()

const tournamentId = route.params.id as string
const matchId = route.params.matchId as string

const match = ref<any>(null)
const homeScore = ref(0)
const awayScore = ref(0)
const status = ref<'scheduled' | 'live' | 'finished'>('scheduled')
const loading = ref(false)

onMounted(async () => {
  const { data } = await supabase
    .from('matches')
    .select('*, home_team:home_team_id(id, name, logo_url), away_team:away_team_id(id, name, logo_url)')
    .eq('id', matchId)
    .single()
  
  match.value = data
  if (data) {
    homeScore.value = data.home_score || 0
    awayScore.value = data.away_score || 0
    status.value = data.status || 'scheduled'
  }
})

const handleSave = async () => {
  try {
    loading.value = true
    
    const { error } = await supabase
      .from('matches')
      .update({
        home_score: homeScore.value,
        away_score: awayScore.value,
        status: status.value,
      })
      .eq('id', matchId)

    if (error) throw error

    router.push(`/dashboard/tournaments/${tournamentId}/matches`)
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const markAsFinished = async () => {
  status.value = 'finished'
  await handleSave()
}
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8 max-w-2xl">
      <div class="space-y-6">
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink :to="`/dashboard/tournaments/${tournamentId}/matches`">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Partidos
          </NuxtLink>
        </Button>

        <Card v-if="match">
          <CardHeader class="text-center">
            <CardTitle>Registrar Resultado</CardTitle>
            <CardDescription>Jornada {{ match.round }}</CardDescription>
          </CardHeader>
          <CardContent class="space-y-6">
            <!-- Teams and Score -->
            <div class="flex items-center gap-4">
              <!-- Home Team -->
              <div class="flex-1 text-center">
                <div class="w-20 h-20 mx-auto rounded-full bg-muted flex items-center justify-center overflow-hidden mb-2">
                  <img 
                    v-if="match.home_team?.logo_url" 
                    :src="match.home_team.logo_url" 
                    class="w-full h-full object-cover"
                  />
                </div>
                <p class="font-medium">{{ match.home_team?.name }}</p>
              </div>

              <!-- Score Inputs -->
              <div class="flex items-center gap-2">
                <Input 
                  type="number" 
                  v-model.number="homeScore"
                  min="0"
                  class="w-20 text-center text-2xl font-bold h-16"
                />
                <span class="text-2xl font-bold text-muted-foreground">-</span>
                <Input 
                  type="number" 
                  v-model.number="awayScore"
                  min="0"
                  class="w-20 text-center text-2xl font-bold h-16"
                />
              </div>

              <!-- Away Team -->
              <div class="flex-1 text-center">
                <div class="w-20 h-20 mx-auto rounded-full bg-muted flex items-center justify-center overflow-hidden mb-2">
                  <img 
                    v-if="match.away_team?.logo_url" 
                    :src="match.away_team.logo_url" 
                    class="w-full h-full object-cover"
                  />
                </div>
                <p class="font-medium">{{ match.away_team?.name }}</p>
              </div>
            </div>

            <!-- Status -->
            <div class="space-y-2">
              <Label>Estado del Partido</Label>
              <div class="flex gap-4">
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="scheduled" v-model="status" class="w-4 h-4" />
                  <span>Programado</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="live" v-model="status" class="w-4 h-4" />
                  <span>En vivo</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                  <input type="radio" value="finished" v-model="status" class="w-4 h-4" />
                  <span>Finalizado</span>
                </label>
              </div>
            </div>
          </CardContent>
          <CardFooter class="flex justify-between">
            <Button variant="outline" as-child>
              <NuxtLink :to="`/dashboard/tournaments/${tournamentId}/matches`">Cancelar</NuxtLink>
            </Button>
            <div class="flex gap-2">
              <Button 
                v-if="status !== 'finished'"
                variant="outline"
                class="border-aquamarine-500 text-aquamarine-600"
                :disabled="loading"
                @click="markAsFinished"
              >
                Finalizar Partido
              </Button>
              <Button 
                class="bg-aquamarine-600 hover:bg-aquamarine-700"
                :disabled="loading"
                @click="handleSave"
              >
                <Save class="w-4 h-4 mr-2" />
                {{ loading ? 'Guardando...' : 'Guardar' }}
              </Button>
            </div>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
