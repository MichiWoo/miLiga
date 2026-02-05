<script setup lang="ts">
definePageMeta({
  middleware: 'auth'
})

const supabase = useSupabaseClient()
const user = useSupabaseUser()
const router = useRouter()

const loading = ref(false)
const name = ref('')
const city = ref('')
const slug = ref('')

// Auto-generate slug from name
watch(name, (newName) => {
  slug.value = newName
    .toLowerCase()
    .trim()
    .replace(/[^\w\s-]/g, '')
    .replace(/[\s_-]+/g, '-')
    .replace(/^-+|-+$/g, '')
})

const handleCreateLeague = async () => {
  // Get the current session to ensure we have the correct user ID
  const { data: { session } } = await supabase.auth.getSession()
  
  if (!session?.user) {
    alert('No hay sesión activa')
    return
  }

  try {
    loading.value = true
    
    const { data, error } = await supabase
      .from('leagues')
      .insert({
        owner_id: session.user.id,
        name: name.value,
        slug: slug.value,
        city: city.value,
      })
      .select()
      .single()

    if (error) throw error

    // Redirect to dashboard after creation
    router.push('/dashboard')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="flex min-h-screen items-center justify-center bg-lavender-grey-50 px-4 py-12 dark:bg-lavender-grey-950">
    <div class="w-full max-w-lg space-y-8">
      <div class="text-center">
        <h1 class="text-3xl font-bold tracking-tight text-aquamarine-600">Configura tu Liga</h1>
        <p class="mt-2 text-sm text-muted-foreground">
          Estás a un paso de profesionalizar tu organización. Cuéntanos los detalles básicos.
        </p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Información de la Liga</CardTitle>
          <CardDescription>
            Estos datos aparecerán en tu portal público.
          </CardDescription>
        </CardHeader>
        <CardContent class="space-y-6">
          <div class="space-y-2">
            <Label for="name">Nombre de la Liga</Label>
            <Input 
              id="name" 
              v-model="name" 
              placeholder="Ej: Liga Municipal de Fútbol" 
              required 
            />
          </div>

          <div class="space-y-2">
            <Label for="slug">URL de tu Liga</Label>
            <div class="flex items-center space-x-2">
              <span class="text-sm text-muted-foreground">misuperliga.com/</span>
              <Input 
                id="slug" 
                v-model="slug" 
                class="flex-1"
                placeholder="liga-municipal"
                required 
              />
            </div>
            <p class="text-[10px] text-muted-foreground mt-1">
              Este será el enlace que compartirás con tus jugadores y fans.
            </p>
          </div>

          <div class="space-y-2">
            <Label for="city">Ciudad / Ubicación</Label>
            <Input 
              id="city" 
              v-model="city" 
              placeholder="Ej: Madrid, España" 
            />
          </div>
        </CardContent>
        <CardFooter>
          <Button 
            class="w-full bg-aquamarine-600 hover:bg-aquamarine-700 text-white" 
            :disabled="loading || !name || !slug" 
            @click="handleCreateLeague"
          >
            {{ loading ? 'Creando...' : 'Crear y Continuar' }}
          </Button>
        </CardFooter>
      </Card>

      <p class="text-center text-xs text-muted-foreground">
        Podrás cambiar el logo y los colores más tarde desde el panel de administración.
      </p>
    </div>
  </div>
</template>
