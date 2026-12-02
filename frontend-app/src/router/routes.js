const administration = () => import('@/pages/Administration.vue')

const inventory = () => import('@/pages/Inventory.vue')

export default [
  {
    path: '/login',
    name: 'login',
    component: () => import('@/pages/Login-1.vue')
  },
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      { path: '', redirect: { name: 'products' } },
      { path: 'productos', name: 'products', component: inventory, props: { section: 'products' } },
      { path: 'entradas', name: 'stock-entries', component: inventory, props: { section: 'stock-entries' } },
      { path: 'ventas', name: 'sales', component: inventory, props: { section: 'sales' } },
      { path: 'inventario', name: 'inventory', component: inventory, props: { section: 'inventory' } },
      { path: 'usuarios', name: 'users', component: administration, props: { section: 'users' } },
      { path: 'roles', name: 'roles', component: administration, props: { section: 'roles' } }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: { name: 'products' } }
]
