const administration = () => import('@/pages/Administration.vue')
const inventory = () => import('@/pages/Inventory.vue')
const catalog = () => import('@/pages/Catalog.vue')
const operations = () => import('@/pages/Operations.vue')

export default [
  { path: '/login', name: 'login', component: () => import('@/pages/Login-1.vue') },
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      { path: '', redirect: { name: 'products' } },
      { path: 'productos', name: 'products', component: inventory, props: { section: 'products' }, meta: { permission: 'manage-catalog' } },
      { path: 'entradas', name: 'stock-entries', component: inventory, props: { section: 'stock-entries' }, meta: { permission: 'receive-stock' } },
      { path: 'ventas', name: 'sales', component: inventory, props: { section: 'sales' }, meta: { permission: 'sell' } },
      { path: 'inventario', name: 'inventory', component: inventory, props: { section: 'inventory' }, meta: { permission: 'view-inventory' } },
      { path: 'sucursales', name: 'branches', component: catalog, props: { section: 'branches' }, meta: { permission: 'manage-catalog' } },
      { path: 'categorias', name: 'categories', component: catalog, props: { section: 'categories' }, meta: { permission: 'manage-catalog' } },
      { path: 'clientes', name: 'customers', component: catalog, props: { section: 'customers' }, meta: { permission: 'manage-customers' } },
      { path: 'series', name: 'series', component: operations, props: { section: 'series' }, meta: { permission: 'read-series' } },
      { path: 'facturas', name: 'invoices', component: operations, props: { section: 'invoices' }, meta: { permission: 'invoice' } },
      { path: 'reportes', name: 'reports', component: operations, props: { section: 'reports' }, meta: { permission: 'view-reports' } },
      { path: 'usuarios', name: 'users', component: administration, props: { section: 'users' }, meta: { permission: 'manage-administration' } },
      { path: 'roles', name: 'roles', component: administration, props: { section: 'roles' }, meta: { permission: 'manage-administration' } }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: { name: 'products' } }
]
