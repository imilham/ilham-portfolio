/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./lib/**/*.dart",
    "./web/**/*.html",
  ],
  darkMode: 'class',
  theme: {
    extend: {
      fontFamily: {
        sans: ['"Plus Jakarta Sans"', '-apple-system', 'BlinkMacSystemFont', 'sans-serif'],
        display: ['"Space Grotesk"', '"Plus Jakarta Sans"', 'sans-serif'],
        mono: ['"JetBrains Mono"', 'ui-monospace', 'SFMono-Regular', 'monospace'],
      },
      colors: {
        accent: '#2563EB',
        skyaccent: '#38BDF8',
        dark: {
          bg: '#09090B',
          card: '#111115',
          border: '#1E1E26',
          text: '#FAFAFA',
          muted: '#A1A1AA',
          secondary: '#D4D4D8',
        }
      },
    },
  },
  plugins: [],
};
