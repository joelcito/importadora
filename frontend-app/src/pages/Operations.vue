<template>
  <q-page padding>
    <h1 class="md-headline-medium q-mt-none q-mb-lg">{{ title }}</h1>
    <q-form class="row q-gutter-md q-mb-md items-start" @submit="section === 'invoices' ? requestInvoice() : load()">
      <CatalogPicker v-if="section !== 'invoices'" v-model="branch" endpoint="branches" label="Sucursal" clearable class="filter" />
      <template v-if="section === 'series'">
        <q-input v-model="search" outlined dense label="Buscar número de serie" class="filter" />
        <q-select v-model="state" outlined dense :options="states" emit-value map-options label="Estado" class="filter" />
      </template>
      <template v-else-if="section === 'reports'">
        <q-input v-model="from" outlined dense type="date" label="Desde" stack-label />
        <q-input v-model="to" outlined dense type="date" label="Hasta" stack-label />
      </template>
      <q-input v-else v-model="sale" outlined dense type="number" min="1" label="Número de venta" required />
      <q-btn type="submit" unelevated class="md-filled-button" :loading="saving" :label="section === 'invoices' ? 'Solicitar factura' : 'Consultar'" />
    </q-form>
    <q-banner v-if="message" role="status" class="q-mb-md">{{ message }}</q-banner>
    <q-banner v-if="error" role="alert" class="text-negative q-mb-md">{{ error }}</q-banner>
    <q-table flat bordered :rows="rows" :columns="columns" row-key="id" :loading="loading"
      :pagination="{ rowsPerPage: 0 }" hide-pagination no-data-label="Sin registros" />
    <q-pagination v-if="lastPage > 1" v-model="page" :max="lastPage" direction-links class="q-mt-md" />
  </q-page>
</template>

<script setup>
import { ref, watch } from 'vue'
import CatalogPicker from '@/components/CatalogPicker.vue'
import { api } from '@/api.js'

const { section } = defineProps({ section: { type: String, required: true } })
const title = { series: 'Números de serie', invoices: 'Facturación', reports: 'Reportes' }[section]
const branch = ref(null)
const search = ref('')
const state = ref('')
const from = ref('')
const to = ref('')
const sale = ref('')
const page = ref(1)
const lastPage = ref(1)
const rows = ref([])
const error = ref('')
const message = ref('')
const loading = ref(false)
const saving = ref(false)
const states = [{ label: 'Todos', value: '' }, { label: 'Disponibles', value: 'available' }, { label: 'Vendidos', value: 'sold' }]
const invoiceState = { pending: 'Pendiente de confirmación', processing: 'En proceso', accepted: 'Confirmada', rejected: 'Rechazada' }
const currency = new Intl.NumberFormat('es-BO', { style: 'currency', currency: 'BOB' })
const column = (name, label, field = name) => ({ name, label, field, align: 'left' })
const columns = {
  series: [column('serial', 'Serie'), column('product', 'Producto', row => row.product.name), column('branch', 'Sucursal', row => row.branch.name), column('state', 'Estado', row => row.sale_line_id ? 'Vendido' : 'Disponible')],
  invoices: [column('sale_id', 'Venta'), column('status', 'Estado', row => invoiceState[row.status]), column('cuf', 'CUF'), column('reception_code', 'Recepción'), column('message', 'Resultado')],
  reports: [column('branch', 'Sucursal'), column('sales', 'Ventas'), column('total_cents', 'Importe', row => currency.format(row.total_cents / 100)), column('units_received', 'Unidades recibidas')],
}[section]

watch(page, load, { immediate: true })

async function load () {
  loading.value = true
  error.value = ''
  const params = new URLSearchParams({ page: page.value })
  if (branch.value) params.set('branch_id', branch.value.id)
  if (section === 'series') {
    if (state.value) params.set('state', state.value)
    if (search.value) params.set('search', search.value)
  }
  if (section === 'reports') {
    if (from.value) params.set('from', from.value)
    if (to.value) params.set('to', to.value)
  }
  try {
    const result = await api(section + '?' + params)
    rows.value = result.data
    lastPage.value = result.meta?.last_page ?? 1
  } catch (failure) {
    error.value = failure.message
  } finally {
    loading.value = false
  }
}

async function requestInvoice () {
  saving.value = true
  message.value = ''
  error.value = ''
  try {
    const { data } = await api('sales/' + Number(sale.value) + '/invoice', { method: 'POST' })
    message.value = invoiceState[data.status] + (data.message ? '. ' + data.message : '.')
    if (page.value === 1) await load()
    else page.value = 1
  } catch (failure) {
    error.value = failure.message
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
.filter { min-width: min(225px, 100%); }
</style>
