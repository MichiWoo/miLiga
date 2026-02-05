<script setup lang="ts">
import { ArrowLeft, Save, Upload, X, User } from 'lucide-vue-next'

definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()
const { uploadFile, deleteFile } = useStorage()

const loading = ref(false)
const fullName = ref('')
const avatarFile = ref<File | null>(null)
const avatarPreview = ref<string | null>(null)
const existingAvatarUrl = ref<string | null>(null)
const email = ref('')

const profile = ref<any>(null)

onMounted(async () => {
  const { data: { session } } = await supabase.auth.getSession()
  if (!session?.user) return
  
  email.value = session.user.email || ''
  
  // Get profile
  const { data } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', session.user.id)
    .single()
  
  profile.value = data
  if (data) {
    fullName.value = data.full_name || ''
    existingAvatarUrl.value = data.avatar_url || null
    avatarPreview.value = data.avatar_url || null
  }
})

const handleFileChange = (event: Event) => {
  const target = event.target as HTMLInputElement
  const file = target.files?.[0]
  if (file) {
    avatarFile.value = file
    avatarPreview.value = URL.createObjectURL(file)
  }
}

const removeAvatar = () => {
  avatarFile.value = null
  avatarPreview.value = null
}

const handleSave = async () => {
  if (!profile.value) return

  try {
    loading.value = true
    
    let avatarUrl = existingAvatarUrl.value
    
    // Upload new avatar if selected
    if (avatarFile.value) {
      if (existingAvatarUrl.value) {
        await deleteFile('users', existingAvatarUrl.value)
      }
      avatarUrl = await uploadFile('users', 'avatars', avatarFile.value)
    } else if (!avatarPreview.value && existingAvatarUrl.value) {
      await deleteFile('users', existingAvatarUrl.value)
      avatarUrl = null
    }
    
    const { error } = await supabase
      .from('profiles')
      .update({
        full_name: fullName.value || null,
        avatar_url: avatarUrl,
      })
      .eq('id', profile.value.id)

    if (error) throw error

    alert('Perfil actualizado correctamente')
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
          <NuxtLink to="/dashboard">
            <ArrowLeft class="w-4 h-4 mr-2" />
            Volver al Dashboard
          </NuxtLink>
        </Button>

        <Card>
          <CardHeader>
            <CardTitle>Mi Perfil</CardTitle>
            <CardDescription>
              Actualiza tu información personal.
            </CardDescription>
          </CardHeader>
          <CardContent class="space-y-6">
            <!-- Avatar Upload -->
            <div class="flex items-center gap-6">
              <div class="w-24 h-24 rounded-full border-2 border-dashed border-muted-foreground/25 flex items-center justify-center overflow-hidden bg-muted/50">
                <img 
                  v-if="avatarPreview" 
                  :src="avatarPreview" 
                  alt="Avatar preview"
                  class="w-full h-full object-cover"
                />
                <User v-else class="w-10 h-10 text-muted-foreground/50" />
              </div>
              <div>
                <input 
                  type="file" 
                  accept="image/*" 
                  class="hidden" 
                  id="avatar-upload"
                  @change="handleFileChange"
                />
                <div class="flex gap-2">
                  <Button variant="outline" size="sm" as-child>
                    <label for="avatar-upload" class="cursor-pointer">
                      <Upload class="w-4 h-4 mr-2" />
                      {{ avatarPreview ? 'Cambiar' : 'Subir Foto' }}
                    </label>
                  </Button>
                  <Button 
                    v-if="avatarPreview" 
                    variant="ghost" 
                    size="sm" 
                    @click="removeAvatar"
                  >
                    <X class="w-4 h-4" />
                  </Button>
                </div>
                <p class="text-xs text-muted-foreground mt-2">PNG, JPG hasta 2MB</p>
              </div>
            </div>

            <div class="space-y-2">
              <Label for="email">Correo Electrónico</Label>
              <Input 
                id="email" 
                :value="email" 
                disabled
                class="bg-muted"
              />
              <p class="text-xs text-muted-foreground">El correo no se puede cambiar.</p>
            </div>

            <div class="space-y-2">
              <Label for="name">Nombre Completo</Label>
              <Input 
                id="name" 
                v-model="fullName" 
                placeholder="Ej: Juan Pérez" 
              />
            </div>
          </CardContent>
          <CardFooter class="flex justify-end">
            <Button 
              class="bg-aquamarine-600 hover:bg-aquamarine-700"
              :disabled="loading"
              @click="handleSave"
            >
              <Save class="w-4 h-4 mr-2" />
              {{ loading ? 'Guardando...' : 'Guardar Cambios' }}
            </Button>
          </CardFooter>
        </Card>
      </div>
    </main>
  </div>
</template>
