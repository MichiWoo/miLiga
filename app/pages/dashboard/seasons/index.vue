<script setup lang="ts">
import { Plus, Calendar, MoreVertical, Pencil, Trash2, CheckCircle, Circle } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()

const league = ref<any>(null)
const seasons = ref<any[]>([])
const loading = ref(true)

onMounted(async () => {
  try {
    const { data: { session } } = await supabase.auth.getSession()
    if (!session?.user) return

    // Get league
    const { data: leagueData } = await supabase
      .from('leagues')
      .select('id, name')
      .eq('owner_id', session.user.id)
      .single()
    
    league.value = leagueData

    // Get seasons
    if (leagueData?.id) {
      const { data: seasonsData } = await supabase
        .from('seasons')
        .select('*')
        .eq('league_id', leagueData.id)
        .order('created_at', { ascending: false })
      
      seasons.value = seasonsData || []
    }
  } finally {
    loading.value = false
  }
})

const refreshSeasons = async () => {
  if (!league.value?.id) return
  const { data } = await supabase
    .from('seasons')
    .select('*')
    .eq('league_id', league.value.id)
    .order('created_at', { ascending: false })
  seasons.value = data || []
}

const deleteSeason = async (seasonId: string) => {
  if (!confirm('¿Eliminar esta temporada? Se eliminarán todos sus torneos y partidos.')) return
  
  await supabase.from('seasons').delete().eq('id', seasonId)
  refreshSeasons()
}

const toggleActive = async (season: any) => {
  await supabase
    .from('seasons')
    .update({ is_active: !season.is_active })
    .eq('id', season.id)
  refreshSeasons()
}

const formatDate = (date: string) => {
  if (!date) return '-'
  return new Date(date).toLocaleDateString('es-MX', { day: 'numeric', month: 'short', year: 'numeric' })
}
</script>

<template>
  <div class="min-h-screen bg-muted/20">
    <Navbar />
    
    <main class="container py-8">
      <div class="space-y-6">
        <!-- Header -->
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <h1 class="text-2xl font-bold tracking-tight">Temporadas</h1>
            <p class="text-muted-foreground">Organiza tu liga por períodos.</p>
          </div>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink to="/dashboard/seasons/new">
              <Plus class="w-4 h-4 mr-2" />
              Nueva Temporada
            </NuxtLink>
          </Button>
        </div>

        <!-- Seasons List -->
        <div v-if="seasons.length > 0" class="grid gap-4">
          <Card v-for="season in seasons" :key="season.id" class="hover:shadow-md transition-shadow">
            <CardHeader class="flex flex-row items-center justify-between space-y-0">
              <div class="flex items-center gap-4">
                <div 
                  class="w-12 h-12 rounded-lg flex items-center justify-center"
                  :class="season.is_active ? 'bg-aquamarine-100 text-aquamarine-600' : 'bg-muted text-muted-foreground'"
                >
                  <Calendar class="w-6 h-6" />
                </div>
                <div>
                  <div class="flex items-center gap-2">
                    <CardTitle class="text-lg">{{ season.name }}</CardTitle>
                    <span 
                      v-if="season.is_active" 
                      class="text-xs bg-aquamarine-100 text-aquamarine-700 px-2 py-0.5 rounded-full"
                    >
                      Activa
                    </span>
                  </div>
                  <CardDescription>
                    {{ formatDate(season.start_date) }} - {{ formatDate(season.end_date) }}
                  </CardDescription>
                </div>
              </div>
              
              <div class="flex items-center gap-2">
                <Button 
                  variant="ghost" 
                  size="sm"
                  @click="toggleActive(season)"
                  :title="season.is_active ? 'Desactivar' : 'Activar'"
                >
                  <CheckCircle v-if="season.is_active" class="w-4 h-4 text-aquamarine-600" />
                  <Circle v-else class="w-4 h-4" />
                </Button>
                
                <DropdownMenu>
                  <DropdownMenuTrigger as-child>
                    <Button variant="ghost" size="icon" class="h-8 w-8">
                      <MoreVertical class="w-4 h-4" />
                    </Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem as-child>
                      <NuxtLink :to="`/dashboard/seasons/${season.id}`">
                        <Pencil class="w-4 h-4 mr-2" />
                        Editar
                      </NuxtLink>
                    </DropdownMenuItem>
                    <DropdownMenuItem as-child>
                      <NuxtLink :to="`/dashboard/seasons/${season.id}/tournaments`">
                        <Calendar class="w-4 h-4 mr-2" />
                        Ver Torneos
                      </NuxtLink>
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem class="text-destructive" @click="deleteSeason(season.id)">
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
          <Calendar class="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <h3 class="text-lg font-semibold">No hay temporadas</h3>
          <p class="text-muted-foreground mb-4">Crea tu primera temporada para organizar torneos.</p>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink to="/dashboard/seasons/new">
              <Plus class="w-4 h-4 mr-2" />
              Crear Temporada
            </NuxtLink>
          </Button>
        </Card>
      </div>
    </main>
  </div>
</template>
