<script setup lang="ts">
import { ArrowLeft, Save, Trash2, Upload, X } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const supabase = useSupabaseClient()
const { uploadFile, deleteFile } = useStorage()

const teamId = route.params.id as string
const loading = ref(false)
const name = ref('')
const coachName = ref('')
const logoFile = ref<File | null>(null)
const logoPreview = ref<string | null>(null)
const existingLogoUrl = ref<string | null>(null)

const team = ref<any>(null)

onMounted(async () => {
  const { data } = await supabase
    .from('teams')
    .select('*')
    .eq('id', teamId)
    .single()
  
  team.value = data
  if (data) {
    name.value = data.name || ''
    coachName.value = data.coach_name || ''
    existingLogoUrl.value = data.logo_url || null
    logoPreview.value = data.logo_url || null
  }
})

const handleFileChange = (event: Event) => {
  const target = event.target as HTMLInputElement
  const file = target.files?.[0]
  if (file) {
    logoFile.value = file
    logoPreview.value = URL.createObjectURL(file)
  }
}

const removeLogo = () => {
  logoFile.value = null
  logoPreview.value = null
}

const handleUpdateTeam = async () => {
  if (!name.value) return

  try {
    loading.value = true
    
    let logoUrl = existingLogoUrl.value
    
    // Upload new logo if selected
    if (logoFile.value) {
      // Delete old logo if exists
      if (existingLogoUrl.value) {
        await deleteFile('teams', existingLogoUrl.value)
      }
      logoUrl = await uploadFile('teams', 'logos', logoFile.value)
    } else if (!logoPreview.value && existingLogoUrl.value) {
      // Logo was removed
      await deleteFile('teams', existingLogoUrl.value)
      logoUrl = null
    }
    
    const { error } = await supabase
      .from('teams')
      .update({
        name: name.value,
        coach_name: coachName.value || null,
        logo_url: logoUrl,
      })
      .eq('id', teamId)

    if (error) throw error

    router.push('/dashboard/teams')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const handleDeleteTeam = async () => {
  if (!confirm('¿Estás seguro de eliminar este equipo? Esta acción no se puede deshacer.')) return

  try {
    // Delete logo if exists
    if (existingLogoUrl.value) {
      await deleteFile('assets', existingLogoUrl.value)
    }
    await supabase.from('teams').delete().eq('id', teamId)
    router.push('/dashboard/teams')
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
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink to="/dashboard/teams">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Equipos
          </NuxtLink>
        </Button>

        <Card v-if="team">
          <CardHeader>
            <CardTitle>Editar Equipo</CardTitle>
            <CardDescription>
              Modifica la información de {{ team.name }}.
            </CardDescription>
          </CardHeader>
          <CardContent class="space-y-4">
            <!-- Logo Upload -->
            <div class="space-y-2">
              <Label>Logo del Equipo</Label>
              <div class="flex items-center gap-4">
                <div class="w-20 h-20 rounded-lg border-2 border-dashed border-muted-foreground/25 flex items-center justify-center overflow-hidden bg-muted/50">
                  <img 
                    v-if="logoPreview" 
                    :src="logoPreview" 
                    alt="Logo preview"
                    class="w-full h-full object-cover"
                  />
                  <Upload v-else class="w-8 h-8 text-muted-foreground/50" />
                </div>
                <div class="flex-1">
                  <input 
                    type="file" 
                    accept="image/*" 
                    class="hidden" 
                    id="logo-upload"
                    @change="handleFileChange"
                  />
                  <div class="flex gap-2">
                    <Button variant="outline" size="sm" as-child>
                      <label for="logo-upload" class="cursor-pointer">
                        {{ logoPreview ? 'Cambiar' : 'Subir Logo' }}
                      </label>
                    </Button>
                    <Button 
                      v-if="logoPreview" 
                      variant="ghost" 
                      size="sm" 
                      @click="removeLogo"
                    >
                      <X class="w-4 h-4" />
                    </Button>
                  </div>
                  <p class="text-xs text-muted-foreground mt-1">PNG, JPG hasta 2MB</p>
                </div>
              </div>
            </div>

            <div class="space-y-2">
              <Label for="name">Nombre del Equipo *</Label>
              <Input 
                id="name" 
                v-model="name" 
                placeholder="Ej: Los Tigres FC" 
                required 
              />
            </div>

            <div class="space-y-2">
              <Label for="coach">Director Técnico</Label>
              <Input 
                id="coach" 
                v-model="coachName" 
                placeholder="Ej: Juan Pérez" 
              />
            </div>
          </CardContent>
          <CardFooter class="flex justify-between">
            <Button variant="destructive" @click="handleDeleteTeam">
              <Trash2 class="w-4 h-4 mr-2" />
              Eliminar
            </Button>
            <div class="flex gap-2">
              <Button variant="outline" as-child>
                <NuxtLink to="/dashboard/teams">Cancelar</NuxtLink>
              </Button>
              <Button 
                class="bg-aquamarine-600 hover:bg-aquamarine-700"
                :disabled="loading || !name"
                @click="handleUpdateTeam"
              >
                <Save class="w-4 h-4 mr-2" />
                {{ loading ? 'Guardando...' : 'Guardar Cambios' }}
              </Button>
            </div>
          </CardFooter>
        </Card>

        <Card v-else class="p-12 text-center">
          <p class="text-muted-foreground">Equipo no encontrado.</p>
        </Card>
      </div>
    </main>
  </div>
</template>
