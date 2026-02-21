/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        cream: {
          50: '#fffbfc',
          100: '#fdf5f8',
          200: '#f9e8ee',
          300: '#f2d4df',
        },
        wine: {
          50: '#fdf2f4',
          100: '#f9e4e8',
          500: '#8b2942',
          600: '#722339',
          700: '#5a1c2e',
          800: '#421524',
        },
        rose: {
          400: '#e8a4b8',
          500: '#d87a94',
          600: '#b85a7a',
          700: '#8f4662',
        },
      },
    },
  },
  plugins: [],
};
  