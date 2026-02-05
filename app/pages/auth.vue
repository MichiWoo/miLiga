<script setup lang="ts">
const supabase = useSupabaseClient()
const user = useSupabaseUser()
const router = useRouter()

// Redirect if already logged in
watchEffect(() => {
  if (user.value) {
    router.push('/dashboard')
  }
})

const loading = ref(false)
const email = ref('')
const password = ref('')
const fullName = ref('')

const handleLogin = async () => {
  try {
    loading.value = true
    const { error } = await supabase.auth.signInWithPassword({
      email: email.value,
      password: password.value,
    })
    if (error) throw error
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}

const handleSignUp = async () => {
  try {
    loading.value = true
    const { error } = await supabase.auth.signUp({
      email: email.value,
      password: password.value,
      options: {
        data: {
          full_name: fullName.value,
        }
      }
    })
    if (error) throw error
    alert('¡Te enviamos un correo de confirmación!')
  } catch (error: any) {
    alert(error.message)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="flex min-h-screen items-center justify-center bg-lavender-grey-50 px-4 py-12 dark:bg-lavender-grey-950">
    <div class="w-full max-w-md space-y-8">
      <div class="text-center">
        <h1 class="text-3xl font-bold tracking-tight text-aquamarine-600">MiSuperLiga</h1>
        <p class="mt-2 text-sm text-muted-foreground">
          Gestiona tu liga de fútbol de forma profesional
        </p>
      </div>

      <Tabs default-value="login" class="w-full">
        <TabsList class="grid w-full grid-cols-2">
          <TabsTrigger value="login">Iniciar Sesión</TabsTrigger>
          <TabsTrigger value="signup">Registrarse</TabsTrigger>
        </TabsList>

        <TabsContent value="login" class="mt-6">
          <Card>
            <CardHeader>
              <CardTitle>Bienvenido</CardTitle>
              <CardDescription>
                Ingresa tus credenciales para acceder a tu panel.
              </CardDescription>
            </CardHeader>
            <CardContent class="space-y-4">
              <div class="space-y-2">
                <Label for="email">Email</Label>
                <Input id="email" type="email" v-model="email" placeholder="nombre@ejemplo.com" required />
              </div>
              <div class="space-y-2">
                <Label for="password">Contraseña</Label>
                <Input id="password" type="password" v-model="password" required />
              </div>
            </CardContent>
            <CardFooter>
              <Button class="w-full" :disabled="loading" @click="handleLogin">
                {{ loading ? 'Cargando...' : 'Entrar' }}
              </Button>
            </CardFooter>
          </Card>
        </TabsContent>

        <TabsContent value="signup" class="mt-6">
          <Card>
            <CardHeader>
              <CardTitle>Crear Cuenta</CardTitle>
              <CardDescription>
                Regístrate para empezar a gestionar tu liga hoy mismo.
              </CardDescription>
            </CardHeader>
            <CardContent class="space-y-4">
              <div class="space-y-2">
                <Label for="name">Nombre Completo</Label>
                <Input id="name" type="text" v-model="fullName" placeholder="Juan Pérez" required />
              </div>
              <div class="space-y-2">
                <Label for="signup-email">Email</Label>
                <Input id="signup-email" type="email" v-model="email" placeholder="nombre@ejemplo.com" required />
              </div>
              <div class="space-y-2">
                <Label for="signup-password">Contraseña</Label>
                <Input id="signup-password" type="password" v-model="password" required />
              </div>
            </CardContent>
            <CardFooter>
              <Button class="w-full" :disabled="loading" @click="handleSignUp">
                {{ loading ? 'Cargando...' : 'Registrarse' }}
              </Button>
            </CardFooter>
          </Card>
        </TabsContent>
      </Tabs>
      
      <p class="text-center text-xs text-muted-foreground">
        Al continuar, aceptas nuestros términos de servicio y política de privacidad.
      </p>
    </div>
  </div>
</template>
