<script setup lang="ts">
import { ArrowLeft, Save, Trash2 } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()

const seasonId = route.params.id as string
const loading = ref(false)
const name = ref('')
const startDate = ref('')
const endDate = ref('')
const isActive = ref(true)

const season = ref<any>(null)

onMounted(async () => {
  const { data } = await supabase
    .from('seasons')
    .select('*')
    .eq('id', seasonId)
    .single()
  
  season.value = data
  if (data) {
    name.value = data.name || ''
    startDate.value = data.start_date || ''
    endDate.value = data.end_date || ''
    isActive.value = data.is_active ?? true
  }
})

const handleUpdate = async () => {
  if (!name.value) return

  try {
    loading.value = true
    
    const { error } = await supabase
      .from('seasons')
      .update({
        name: name.value,
        start_date: startDate.value || null,
        end_date: endDate.value || null,
        is_active: isActive.value,
      })
      .eq('id', seasonId)

    if (error) throw error

    router.push('/dashboard/seasons')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const handleDelete = async () => {
  if (!confirm('¿Eliminar esta temporada? Se eliminarán todos sus torneos y partidos.')) return

  try {
    await supabase.from('seasons').delete().eq('id', seasonId)
    router.push('/dashboard/seasons')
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
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink to="/dashboard/seasons">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Temporadas
          </NuxtLink>
        </Button>

        <Card v-if="season">
          <CardHeader>
            <CardTitle>Editar Temporada</CardTitle>
            <CardDescription>
              Modifica la información de {{ season.name }}.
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
              <Label for="active" class="cursor-pointer">Temporada activa</Label>
            </div>
          </CardContent>
          <CardFooter class="flex justify-between">
            <Button variant="destructive" @click="handleDelete">
              <Trash2 class="w-4 h-4 mr-2" />
              Eliminar
            </Button>
            <div class="flex gap-2">
              <Button variant="outline" as-child>
                <NuxtLink to="/dashboard/seasons">Cancelar</NuxtLink>
              </Button>
              <Button 
                class="bg-aquamarine-600 hover:bg-aquamarine-700"
                :disabled="loading || !name"
                @click="handleUpdate"
              >
                <Save class="w-4 h-4 mr-2" />
                {{ loading ? 'Guardando...' : 'Guardar' }}
              </Button>
            </div>
          </CardFooter>
        </Card>

        <Card v-else class="p-12 text-center">
          <p class="text-muted-foreground">Temporada no encontrada.</p>
        </Card>
      </div>
    </main>
  </div>
</template>
