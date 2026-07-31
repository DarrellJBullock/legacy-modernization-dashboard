/** @type {import('tailwindcss').Config} */
export default {
  darkMode: "class",
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      colors: {
        base: {
          950: "#05070d",
          900: "#0a0e18",
          850: "#0e1320",
          800: "#131a2b",
          700: "#1b2436",
          600: "#28334a",
          500: "#3a4863"
        },
        accent: {
          blue: "#4c8dff",
          purple: "#9b6bff",
          teal: "#2dd4bf"
        }
      },
      fontFamily: {
        sans: ["Inter", "ui-sans-serif", "system-ui", "sans-serif"],
        mono: ["JetBrains Mono", "ui-monospace", "SFMono-Regular", "monospace"]
      },
      boxShadow: {
        glass: "0 8px 32px 0 rgba(0, 0, 0, 0.35)"
      },
      backgroundImage: {
        "grid-fade": "radial-gradient(circle at top left, rgba(76,141,255,0.12), transparent 45%), radial-gradient(circle at bottom right, rgba(155,107,255,0.10), transparent 45%)"
      }
    }
  },
  plugins: []
};
