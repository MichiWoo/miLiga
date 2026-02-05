<script setup lang="ts">
import { ArrowLeft, Save } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()
const router = useRouter()

const loading = ref(false)
const name = ref('')
const startDate = ref('')
const endDate = ref('')
const isActive = ref(true)

const league = ref<any>(null)

onMounted(async () => {
  const { data: { session } } = await supabase.auth.getSession()
  if (!session?.user) return
  
  const { data } = await supabase
    .from('leagues')
    .select('id')
    .eq('owner_id', session.user.id)
    .single()
  league.value = data
})

const handleCreate = async () => {
  if (!league.value?.id || !name.value) return

  try {
    loading.value = true
    
    const { error } = await supabase
      .from('seasons')
      .insert({
        league_id: league.value.id,
        name: name.value,
        start_date: startDate.value || null,
        end_date: endDate.value || null,
        is_active: isActive.value,
      })

    if (error) throw error

    router.push('/dashboard/seasons')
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
          <NuxtLink to="/dashboard/seasons">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Temporadas
          </NuxtLink>
        </Button>

        <Card>
          <CardHeader>
            <CardTitle>Nueva Temporada</CardTitle>
            <CardDescription>
              Crea un período para organizar torneos.
            </CardDescription>
          </CardHeader>
          <CardContent class="space-y-4">
            <div class="space-y-2">
              <Label for="name">Nombre de la Temporada *</Label>
              <Input 
                id="name" 
                v-model="name" 
                placeholder="Ej: Torneo Apertura 2024" 
                required 
              />
            </div>

            <div class="grid grid-cols-2 gap-4">
              <div class="space-y-2">
                <Label for="start">Fecha de Inicio</Label>
                <Input 
                  id="start" 
                  type="date"
                  v-model="startDate" 
                />
              </div>
              <div class="space-y-2">
                <Label for="end">Fecha de Fin</Label>
                <Input 
                  id="end" 
                  type="date"
                  v-model="endDate" 
                />
              </div>
            </div>

            <div class="flex items-center gap-2">
              <input 
                type="checkbox" 
                id="active" 
                v-model="isActive"
                class="w-4 h-4 rounded border-gray-300"
              />
              <Label for="active" class="cursor-pointer">Marcar como temporada activa</Label>
            </div>
          </CardContent>
          <CardFooter class="flex justify-end gap-2">
            <Button variant="outline" as-child>
              <NuxtLink to="/dashboard/seasons">Cancelar</NuxtLink>
            </Button>
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading || !name"
              @click="handleCreate"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Guardando...' : 'Crear Temporada' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
