<script setup lang="ts">
import { ArrowLeft, Save, Upload, X } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()
const router = useRouter()
const { uploadFile } = useStorage()

const loading = ref(false)
const name = ref('')
const coachName = ref('')
const logoFile = ref<File | null>(null)
const logoPreview = ref<string | null>(null)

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

const handleCreateTeam = async () => {
  if (!league.value?.id || !name.value) return

  try {
    loading.value = true
    
    let logoUrl = null
    
    // Upload logo if selected
    if (logoFile.value) {
      logoUrl = await uploadFile('teams', 'logos', logoFile.value)
    }
    
    const { error } = await supabase
      .from('teams')
      .insert({
        league_id: league.value.id,
        name: name.value,
        coach_name: coachName.value || null,
        logo_url: logoUrl,
      })

    if (error) throw error

    router.push('/dashboard/teams')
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
        <!-- Back Button -->
        <Button variant="ghost" size="sm" as-child>
          <NuxtLink to="/dashboard/teams">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver a Equipos
          </NuxtLink>
        </Button>

        <Card>
          <CardHeader>
            <CardTitle>Nuevo Equipo</CardTitle>
            <CardDescription>
              Registra un nuevo club en tu liga.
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
          <CardFooter class="flex justify-end gap-2">
            <Button variant="outline" as-child>
              <NuxtLink to="/dashboard/teams">Cancelar</NuxtLink>
            </Button>
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading || !name"
              @click="handleCreateTeam"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Guardando...' : 'Guardar Equipo' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
