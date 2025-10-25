import { createRouter, createWebHistory } from 'vue-router'
import WeatherView from '../components/WeatherView.vue'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: WeatherView
  }
]

const router = createRouter({
  history: createWebHistory(process.env.BASE_URL),
  routes
})

export default router