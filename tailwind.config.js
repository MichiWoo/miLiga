/** @type {import('tailwindcss').Config} */
module.exports = {
    darkMode: ['class'],
    content: [
        './app/components/**/*.{vue,js,ts}',
        './app/layouts/**/*.vue',
        './app/pages/**/*.vue',
        './app/composables/**/*.{js,ts}',
        './app/plugins/**/*.{js,ts}',
        './app/utils/**/*.{js,ts}',
        './app/app.vue',
        './app/error.vue'
    ],
    theme: {
        extend: {
            colors: {
                border: 'hsl(var(--border))',
                input: 'hsl(var(--input))',
                ring: 'hsl(var(--ring))',
                background: 'hsl(var(--background))',
                foreground: 'hsl(var(--foreground))',
                primary: {
                    DEFAULT: 'hsl(var(--primary))',
                    foreground: 'hsl(var(--primary-foreground))'
                },
                secondary: {
                    DEFAULT: 'hsl(var(--secondary))',
                    foreground: 'hsl(var(--secondary-foreground))'
                },
                destructive: {
                    DEFAULT: 'hsl(var(--destructive))',
                    foreground: 'hsl(var(--destructive-foreground))'
                },
                muted: {
                    DEFAULT: 'hsl(var(--muted))',
                    foreground: 'hsl(var(--muted-foreground))'
                },
                accent: {
                    DEFAULT: 'hsl(var(--accent))',
                    foreground: 'hsl(var(--accent-foreground))'
                },
                popover: {
                    DEFAULT: 'hsl(var(--popover))',
                    foreground: 'hsl(var(--popover-foreground))'
                },
                card: {
                    DEFAULT: 'hsl(var(--card))',
                    foreground: 'hsl(var(--card-foreground))'
                },
                aquamarine: {
                    50: '#e9fcf7',
                    100: '#d2f9ee',
                    200: '#a6f2de',
                    300: '#79eccd',
                    400: '#4ce6bd',
                    500: '#20dfac',
                    600: '#19b38a',
                    700: '#138667',
                    800: '#0d5945',
                    900: '#062d22',
                    950: '#041f18',
                },
                'pearl-aqua': {
                    50: '#eafbf9',
                    100: '#d5f6f3',
                    200: '#abede7',
                    300: '#81e4da',
                    400: '#57dbce',
                    500: '#2dd2c2',
                    600: '#24a89b',
                    700: '#1b7e74',
                    800: '#12544e',
                    900: '#092a27',
                    950: '#061d1b',
                },
                'pale-sky': {
                    50: '#edf4f8',
                    100: '#dbe9f0',
                    200: '#b6d3e2',
                    300: '#92bdd3',
                    400: '#6da8c5',
                    500: '#4992b6',
                    600: '#3a7592',
                    700: '#2c576d',
                    800: '#1d3a49',
                    900: '#0f1d24',
                    950: '#0a141a',
                },
                'lavender-grey': {
                    50: '#f1f1f3',
                    100: '#e3e3e8',
                    200: '#c8c8d0',
                    300: '#acacb9',
                    400: '#9191a1',
                    500: '#75758a',
                    600: '#5e5e6e',
                    700: '#464653',
                    800: '#2f2f37',
                    900: '#17171c',
                    950: '#101013',
                },
                'dusty-mauve': {
                    50: '#f4f1f3',
                    100: '#e9e2e7',
                    200: '#d3c5cf',
                    300: '#bca9b7',
                    400: '#a68c9f',
                    500: '#906f87',
                    600: '#73596c',
                    700: '#564351',
                    800: '#3a2c36',
                    900: '#1d161b',
                    950: '#141013',
                }
            },
            borderRadius: {
                lg: 'var(--radius)',
                md: 'calc(var(--radius) - 2px)',
                sm: 'calc(var(--radius) - 4px)'
            }
        }
    },
    plugins: [require('tailwindcss-animate')]
}
