import { createApp } from 'vue'
import { createRouter, createWebHashHistory } from 'vue-router'
import 'bootstrap/dist/css/bootstrap.min.css'
import '../styles.css'
import App from './App.vue'
import Login from './Login.vue'
import Workspace from './Workspace.vue'
import ShiftsPage from './ShiftsPage.vue'
import InvoicesPage from './InvoicesPage.vue'
import PaymentPage from './PaymentPage.vue'
import EmployeesPage from './EmployeesPage.vue'
import ReportsPage from './ReportsPage.vue'
import { state, initialize, isManager, home } from './state.js'

const router = createRouter({
  history: createWebHashHistory(),
  routes: [
    { path: '/login', component: Login },
    ...['menu', 'groups', 'tables', 'sales', 'orders'].map(name => ({ path: `/${name}`, name, component: Workspace })),
    ...[['shifts', ShiftsPage], ['invoices', InvoicesPage], ['payment', PaymentPage], ['employees', EmployeesPage], ['reports', ReportsPage]]
      .map(([name, component]) => ({ path: `/${name}`, name, component })),
    { path: '/:pathMatch(.*)*', redirect: '/sales' }
  ]
})

router.beforeEach(async to => {
  await initialize()
  if (!state.user && to.path !== '/login') return '/login'
  if (state.user && to.path === '/login') return home()
  if (state.user && !isManager() && ['menu', 'groups', 'tables', 'employees', 'reports'].includes(to.name)) return '/sales'
})

createApp(App).use(router).mount('#app')
