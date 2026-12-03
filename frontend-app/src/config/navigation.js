import { computed } from 'vue'
import { account } from '@/session.js'

const modules = [
  { name: 'products', label: 'Productos', icon: 'inventory_2', to: '/productos', permission: 'manage-catalog', primary: true },
  { name: 'stock-entries', label: 'Entradas de stock', icon: 'add_box', to: '/entradas', permission: 'receive-stock', primary: true, short: 'Entradas' },
  { name: 'sales', label: 'Ventas', icon: 'point_of_sale', to: '/ventas', permission: 'sell', primary: true },
  { name: 'inventory', label: 'Inventario', icon: 'warehouse', to: '/inventario', permission: 'view-inventory', primary: true },
  { name: 'branches', label: 'Sucursales', icon: 'store', to: '/sucursales', permission: 'manage-catalog', primary: false },
  { name: 'categories', label: 'Categorías', icon: 'category', to: '/categorias', permission: 'manage-catalog', primary: false },
  { name: 'customers', label: 'Clientes', icon: 'people', to: '/clientes', permission: 'manage-customers', primary: false },
  { name: 'series', label: 'Números de serie', icon: 'qr_code', to: '/series', permission: 'read-series', primary: false },
  { name: 'invoices', label: 'Facturación', icon: 'request_quote', to: '/facturas', permission: 'invoice', primary: false },
  { name: 'reports', label: 'Reportes', icon: 'bar_chart', to: '/reportes', permission: 'view-reports', primary: false },
  { name: 'users', label: 'Usuarios', icon: 'group', to: '/usuarios', permission: 'manage-administration', primary: false },
  { name: 'roles', label: 'Roles y permisos', icon: 'badge', to: '/roles', permission: 'manage-administration', primary: false }
]

export function canAccess (permission) {
  const permissions = account.value?.permissions ?? []
  if (permission === 'read-series') return ['view-inventory', 'receive-stock', 'sell'].some(item => permissions.includes(item))
  return permissions.includes(permission)
}

export const navigation = computed(() => modules.filter(item => canAccess(item.permission)))
export const primaryDestinations = computed(() => {
  const destinations = navigation.value.filter(item => item.primary)
  return destinations.length ? destinations : navigation.value
})
