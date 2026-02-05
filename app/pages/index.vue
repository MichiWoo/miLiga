<script setup lang="ts">
import { 
  Trophy, 
  Users, 
  Calendar, 
  Settings, 
  ShieldCheck, 
  Zap,
  ArrowRight
} from 'lucide-vue-next'

const features = [
  {
    title: 'Multi-liga & SaaS',
    description: 'Gestiona múltiples ligas desde un solo panel con aislamiento total de datos.',
    icon: ShieldCheck,
  },
  {
    title: 'Calendarios Inteligentes',
    description: 'Genera jornadas y enfrentamientos de forma automática y equitativa.',
    icon: Calendar,
  },
  {
    title: 'Estadísticas en Vivo',
    description: 'Actualiza resultados y tablas de posiciones en tiempo real durante los partidos.',
    icon: Zap,
  },
  {
    title: 'Gestión de Equipos',
    description: 'Control total sobre plantillas, jugadores y delegados de cada club.',
    icon: Users,
  },
  {
    title: 'Reglas Personalizables',
    description: 'Ajusta sistemas de puntos, formatos de torneo y criterios de desempate.',
    icon: Settings,
  },
  {
    title: 'Trofeos & Logros',
    description: 'Reconoce a los mejores goleadores, porteros y equipos con premios digitales.',
    icon: Trophy,
  },
]
</script>

<template>
  <div class="flex flex-col min-h-screen">
    <Navbar />

    <main class="flex-1">
      <!-- Hero Section -->
      <section class="container pt-20 pb-16 md:pt-32 md:pb-24 lg:pt-40 lg:pb-32 relative overflow-hidden">
        <div class="absolute -z-10 top-0 right-0 w-[500px] h-[500px] bg-aquamarine-500/10 rounded-full blur-3xl -translate-y-1/2 translate-x-1/2" />
        <div class="absolute -z-10 bottom-0 left-0 w-[500px] h-[500px] bg-pearl-aqua-500/10 rounded-full blur-3xl translate-y-1/2 -translate-x-1/2" />

        <div class="flex flex-col items-center text-center space-y-8">
          <Badge variant="secondary" class="px-4 py-1 animate-in fade-in slide-in-from-bottom-3">
            ⚽ La plataforma #1 para Ligas Amateur
          </Badge>
          
          <h1 class="text-4xl md:text-6xl lg:text-7xl font-extrabold tracking-tight max-w-4xl">
            Gestiona tu liga como si fuera la <span class="bg-gradient-to-r from-aquamarine-500 to-pearl-aqua-500 bg-clip-text text-transparent">Champions League</span>
          </h1>
          
          <p class="text-lg md:text-xl text-muted-foreground max-w-2xl leading-relaxed">
            Elimina el caos de los Excel y grupos de WhatsApp. Crea torneos, gestiona equipos y publica resultados en tiempo real con una interfaz premium.
          </p>

          <div class="flex flex-col sm:flex-row gap-4">
            <Button size="lg" class="text-lg h-14 px-8" as-child>
              <NuxtLink to="/auth">
                Empezar mi liga gratis
                <ArrowRight class="ml-2 w-5 h-5" />
              </NuxtLink>
            </Button>
            <Button variant="outline" size="lg" class="text-lg h-14 px-8">
              Ver demo pública
            </Button>
          </div>

          <div class="pt-8 flex items-center gap-8 text-muted-foreground grayscale opacity-50">
            <span class="font-bold">+500 Ligas</span>
            <span class="font-bold">+10k Jugadores</span>
            <span class="font-bold">24/7 Soporte</span>
          </div>
        </div>
      </section>

      <!-- Features Section -->
      <section id="features" class="bg-muted/30 py-24 md:py-32">
        <div class="container">
          <div class="text-center space-y-4 mb-20">
            <h2 class="text-3xl md:text-5xl font-bold tracking-tight">Todo lo que necesitas para ganar</h2>
            <p class="text-muted-foreground text-lg max-w-2xl mx-auto">
              Diseñado por organizadores para organizadores. Tenemos cada detalle cubierto.
            </p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <Card v-for="feature in features" :key="feature.title" class="group border-none shadow-none bg-transparent hover:bg-background transition-colors p-2">
              <CardHeader>
                <div class="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4 group-hover:scale-110 transition-transform">
                  <component :is="feature.icon" class="w-6 h-6 text-primary" />
                </div>
                <CardTitle class="text-xl">{{ feature.title }}</CardTitle>
                <CardDescription class="text-base pt-2 leading-relaxed">
                  {{ feature.description }}
                </CardDescription>
              </CardHeader>
            </Card>
          </div>
        </div>
      </section>

      <!-- CTA Section -->
      <section class="container py-24 md:py-32">
        <div class="bg-aquamarine-600 rounded-3xl p-8 md:p-16 text-white text-center space-y-8 relative overflow-hidden">
          <div class="absolute inset-0 bg-white/5 opacity-10 pointer-events-none skew-y-12 translate-y-20 -z-10" />
          
          <h2 class="text-3xl md:text-5xl font-bold tracking-tight max-w-3xl mx-auto">
            ¿Listo para llevar tu liga al siguiente nivel?
          </h2>
          <p class="text-primary-foreground/80 text-lg md:text-xl max-w-xl mx-auto">
            Únete a cientos de organizaciones que ya profesionalizaron sus torneos con MiSuperLiga.
          </p>
          <div class="flex flex-col sm:flex-row justify-center gap-4">
            <Button size="lg" variant="secondary" class="h-14 px-10 text-lg bg-white text-aquamarine-700 hover:bg-aquamarine-50" as-child>
              <NuxtLink to="/auth">Crear mi cuenta</NuxtLink>
            </Button>
            <Button size="lg" variant="ghost" class="h-14 px-10 text-lg text-white border-white/20 border hover:bg-white/10">
              Contactar ventas
            </Button>
          </div>
        </div>
      </section>
    </main>

    <footer class="border-t py-12 bg-background">
      <div class="container flex flex-col md:flex-row justify-between items-center gap-8">
        <div class="flex items-center gap-2 font-bold text-xl tracking-tight">
          <Trophy class="w-6 h-6 text-primary" />
          <span>MiSuperLiga</span>
        </div>
        <p class="text-sm text-muted-foreground text-center">
          © 2026 MiSuperLiga. Todos los derechos reservados por Michel González.
        </p>
        <div class="flex gap-6 text-sm text-muted-foreground">
          <a href="#" class="hover:underline">Términos</a>
          <a href="#" class="hover:underline">Privacidad</a>
          <a href="#" class="hover:underline">Instagram</a>
        </div>
      </div>
    </footer>
  </div>
</template>

<style scoped>
.animate-in {
  animation: fadeIn 0.6s ease-out forwards;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}
</style>
