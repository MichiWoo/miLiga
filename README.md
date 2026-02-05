# MiSuperLiga ⚽🚀

**Plataforma SaaS para la gestión de ligas y torneos de fútbol amateur**

MiSuperLiga es una aplicación web **Software as a Service (SaaS)** diseñada para facilitar la creación, administración y publicación de ligas y torneos de fútbol amateur y semi-profesional.
Permite a organizadores, ligas locales y academias gestionar equipos, jugadores, partidos y estadísticas de forma simple, rápida y centralizada.

---

## 🎯 Objetivo del proyecto

Crear una plataforma moderna, escalable y fácil de usar que funcione como un **sistema operativo para ligas de fútbol locales**, enfocada en:

* Simplicidad operativa
* Estadísticas en tiempo real
* Acceso público a resultados y tablas
* Modelo SaaS listo para monetización

---

## 🛠️ Tecnologías

Para el desarrollo de la plataforma, se ha seleccionado el siguiente stack tecnológico:

### Frontend
- **[Nuxt](https://nuxt.com/)**: El framework de Vue para crear aplicaciones web modernas, rápidas y con excelente SEO/SSR.
- **[shadcn-vue](https://www.shadcn-vue.com/)**: Componentes de UI accesibles y personalizables construidos con Radix UI y Tailwind CSS.

### Backend & Infraestructura
- **[Supabase](https://supabase.com/)**: Plataforma backend-as-a-service que proporciona:
  - **Autenticación**: Gestión completa de usuarios y sesiones.
  - **Storage**: Almacenamiento y gestión de archivos (logos, fotos de jugadores, etc.).
  - **Base de Datos**: PostgreSQL para la persistencia del modelo lógico.

---

## 🚀 Setup del Proyecto

### Dependencias

```bash
npm install
```

### Desarrollo

Inicia el servidor de desarrollo en `http://localhost:3000`:

```bash
npm run dev
```

### Producción

Construir para producción:

```bash
npm run build
```

Previsualizar build de producción:

```bash
npm run preview
```

---

## 🏗️ Arquitectura conceptual

La aplicación se basa en el siguiente modelo lógico:

* **Liga**
  * Temporadas
    * Torneos
      * Equipos
        * Jugadores
      * Partidos
        * Estadísticas

---

## 🧪 Estado del proyecto

🚧 **En desarrollo (MVP)**
Para más detalles sobre la base de datos, consulta [SUPABASE_SCHEMA.md](./SUPABASE_SCHEMA.md).
