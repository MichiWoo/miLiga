<script setup lang="ts">
import { Plus, Users, Search, MoreVertical, Pencil, Trash2 } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()

const league = ref<any>(null)
const teams = ref<any[]>([])
const loading = ref(true)

onMounted(async () => {
  try {
    const { data: { session } } = await supabase.auth.getSession()
    if (!session?.user) return

    const { data: leagueData } = await supabase
      .from('leagues')
      .select('id, name')
      .eq('owner_id', session.user.id)
      .single()
    
    league.value = leagueData

    if (leagueData?.id) {
      const { data: teamsData } = await supabase
        .from('teams')
        .select('*')
        .eq('league_id', leagueData.id)
        .order('name')
      
      teams.value = teamsData || []
    }
  } catch (error) {
    console.error('Error loading teams:', error)
  } finally {
    loading.value = false
  }
})

const searchQuery = ref('')
const filteredTeams = computed(() => {
  if (!teams.value) return []
  if (!searchQuery.value) return teams.value
  return teams.value.filter((team: any) => 
    team.name.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
})

const refreshTeams = async () => {
  if (!league.value?.id) return
  const { data } = await supabase
    .from('teams')
    .select('*')
    .eq('league_id', league.value.id)
    .order('name')
  teams.value = data || []
}

const deleteTeam = async (teamId: string) => {
  if (!confirm('¿Estás seguro de eliminar este equipo?')) return
  
  await supabase.from('teams').delete().eq('id', teamId)
  refreshTeams()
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
            <h1 class="text-2xl font-bold tracking-tight">Equipos</h1>
            <p class="text-muted-foreground">Gestiona los clubes de tu liga.</p>
          </div>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink to="/dashboard/teams/new">
              <Plus class="w-4 h-4 mr-2" />
              Nuevo Equipo
            </NuxtLink>
          </Button>
        </div>

        <!-- Search -->
        <div class="relative max-w-sm">
          <Search class="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
          <Input 
            v-model="searchQuery" 
            placeholder="Buscar equipos..." 
            class="pl-10"
          />
        </div>

        <!-- Teams Grid -->
        <div v-if="filteredTeams.length > 0" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          <Card v-for="team in filteredTeams" :key="team.id" class="hover:shadow-md transition-shadow">
            <CardHeader class="flex flex-row items-center justify-between space-y-0 pb-2">
              <div class="flex items-center gap-3">
                <div class="w-12 h-12 rounded-full bg-aquamarine-100 flex items-center justify-center">
                  <img 
                    v-if="team.logo_url" 
                    :src="team.logo_url" 
                    :alt="team.name"
                    class="w-10 h-10 rounded-full object-cover"
                  />
                  <Users v-else class="w-6 h-6 text-aquamarine-600" />
                </div>
                <div>
                  <CardTitle class="text-base">{{ team.name }}</CardTitle>
                  <CardDescription v-if="team.coach_name">
                    DT: {{ team.coach_name }}
                  </CardDescription>
                </div>
              </div>
              
              <DropdownMenu>
                <DropdownMenuTrigger as-child>
                  <Button variant="ghost" size="icon" class="h-8 w-8">
                    <MoreVertical class="w-4 h-4" />
                  </Button>
                </DropdownMenuTrigger>
                <DropdownMenuContent align="end">
                  <DropdownMenuItem as-child>
                    <NuxtLink :to="`/dashboard/teams/${team.id}`">
                      <Pencil class="w-4 h-4 mr-2" />
                      Editar
                    </NuxtLink>
                  </DropdownMenuItem>
                  <DropdownMenuItem class="text-destructive" @click="deleteTeam(team.id)">
                    <Trash2 class="w-4 h-4 mr-2" />
                    Eliminar
                  </DropdownMenuItem>
                </DropdownMenuContent>
              </DropdownMenu>
            </CardHeader>
          </Card>
        </div>

        <!-- Empty State -->
        <Card v-else class="p-12 text-center">
          <Users class="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <h3 class="text-lg font-semibold">No hay equipos registrados</h3>
          <p class="text-muted-foreground mb-4">Comienza agregando el primer club de tu liga.</p>
          <Button class="bg-aquamarine-600 hover:bg-aquamarine-700" as-child>
            <NuxtLink to="/dashboard/teams/new">
              <Plus class="w-4 h-4 mr-2" />
              Crear Equipo
            </NuxtLink>
          </Button>
        </Card>
      </div>
    </main>
  </div>
</template>
