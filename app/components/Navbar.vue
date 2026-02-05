<script setup lang="ts">
import { Trophy, Menu, X, LayoutDashboard, LogOut, User } from 'lucide-vue-next'

const user = useSupabaseUser()
const supabase = useSupabaseClient()
const router = useRouter()

const isMenuOpen = ref(false)

const handleLogout = async () => {
  await supabase.auth.signOut()
  router.push('/')
}
</script>

<template>
  <nav class="sticky top-0 z-50 w-full border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
    <div class="container flex h-16 items-center justify-between">
      <!-- Logo -->
      <NuxtLink to="/" class="flex items-center gap-2 font-bold text-xl tracking-tight text-aquamarine-600">
        <Trophy class="w-6 h-6" />
        <span>MiSuperLiga</span>
      </NuxtLink>

      <!-- Desktop Navigation -->
      <div class="hidden md:flex items-center gap-8">
        <NuxtLink to="/#features" class="text-sm font-medium hover:text-aquamarine-600 transition-colors">Funcionalidades</NuxtLink>
        <NuxtLink to="#" class="text-sm font-medium hover:text-aquamarine-600 transition-colors">Precios</NuxtLink>
        
        <div class="flex items-center gap-4 border-l pl-8 ml-2">
          <template v-if="user">
            <Button variant="ghost" size="sm" as-child>
              <NuxtLink to="/dashboard">
                <LayoutDashboard class="w-4 h-4 mr-2" />
                Mi Panel
              </NuxtLink>
            </Button>
            <DropdownMenu>
              <DropdownMenuTrigger as-child>
                <Button variant="outline" size="sm">
                  <User class="w-4 h-4 mr-2" />
                  Mi Cuenta
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end">
                <DropdownMenuItem as-child>
                  <NuxtLink to="/dashboard/profile">
                    <User class="w-4 h-4 mr-2" />
                    Mi Perfil
                  </NuxtLink>
                </DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem @click="handleLogout">
                  <LogOut class="w-4 h-4 mr-2" />
                  Cerrar Sesión
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </template>
          <template v-else>
            <Button variant="ghost" size="sm" as-child>
              <NuxtLink to="/auth">Iniciar Sesión</NuxtLink>
            </Button>
            <Button size="sm" class="bg-aquamarine-600 hover:bg-aquamarine-700 text-white" as-child>
              <NuxtLink to="/auth">Empezar Gratis</NuxtLink>
            </Button>
          </template>
        </div>
      </div>

      <!-- Mobile Toggle -->
      <button class="md:hidden p-2" @click="isMenuOpen = !isMenuOpen">
        <Menu v-if="!isMenuOpen" class="w-6 h-6" />
        <X v-else class="w-6 h-6" />
      </button>

      <!-- Mobile Menu -->
      <div v-if="isMenuOpen" class="absolute top-16 left-0 w-full border-b bg-background p-4 md:hidden flex flex-col gap-4 animate-in slide-in-from-top-2">
        <NuxtLink to="/#features" @click="isMenuOpen = false" class="text-sm font-medium p-2">Funcionalidades</NuxtLink>
        <NuxtLink to="#" @click="isMenuOpen = false" class="text-sm font-medium p-2">Precios</NuxtLink>
        <div class="grid grid-cols-2 gap-2 pt-2 border-t">
          <template v-if="user">
            <Button variant="outline" class="w-full" as-child @click="isMenuOpen = false">
              <NuxtLink to="/dashboard">Panel</NuxtLink>
            </Button>
            <Button variant="ghost" class="w-full" @click="handleLogout">Salir</Button>
          </template>
          <template v-else>
            <Button variant="ghost" class="w-full" as-child @click="isMenuOpen = false">
              <NuxtLink to="/auth">Entrar</NuxtLink>
            </Button>
            <Button class="w-full bg-aquamarine-600" as-child @click="isMenuOpen = false">
              <NuxtLink to="/auth">Registro</NuxtLink>
            </Button>
          </template>
        </div>
      </div>
    </div>
  </nav>
</template>
