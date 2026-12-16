const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  safelist: ['bg-red-500', 'border-red-500', 'bg-blue-500', 'border-blue-500', 'bg-gray-500', 'border-gray-500'],
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}',
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter var', ...defaultTheme.fontFamily.sans],
      },
      colors: {
        'primary': 'rgba(63,114,175,0.2)',
        'primary-original': '#3F72AF',
        'secondary': '#123D4E',
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
    require('@tailwindcss/container-queries'),
  ]
}

