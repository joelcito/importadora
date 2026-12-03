<template>
  <q-page class="warehouse q-pa-md q-pa-lg-md">
    <div class="row items-center justify-between q-mb-md">
      <h1 class="md-headline-medium q-ma-none">{{ heading }}</h1>
      <q-btn v-if="section !== 'inventory'" unelevated class="md-filled-button" icon="add" :disable="hasBranch && !branch" :label="newLabel" @click="openEditor()" />
    </div>
    <div v-if="section === 'products'" class="row q-col-gutter-md q-mb-md">
      <q-input v-model="search" outlined dense clearable debounce="300" label="Buscar por SKU o nombre" class="col-12 col-sm-7" />
      <q-toggle v-model="archived" label="Ver archivados" class="col-auto" />
    </div>
    <CatalogPicker v-if="hasBranch" v-model="branch" endpoint="branches" label="Sucursal" class="inventory-filter q-mb-md" />
    <q-select v-if="section === 'inventory'" v-model="inventoryState" outlined dense emit-value map-options
      :options="inventoryStates" label="Estado" class="inventory-filter q-mb-md" />
    <q-banner v-if="message" role="status" rounded class="q-mb-md">{{ message }}</q-banner>
    <q-banner v-if="error" role="alert" rounded class="text-negative q-mb-md">{{ error }}</q-banner>

    <q-table flat bordered row-key="id" :rows="rows" :columns="columns" :loading="loading"
      :pagination="{ rowsPerPage: 0 }" hide-pagination no-data-label="Sin registros">
      <template #body-cell-level="{ row }">
        <q-td>
          <q-badge outline :color="row.stock === 0 ? 'negative' : row.stock <= row.minimum_stock ? 'warning' : 'positive'">
            {{ row.stock === 0 ? 'Agotado' : row.stock <= row.minimum_stock ? 'Stock bajo' : 'Disponible' }}
          </q-badge>
        </q-td>
      </template>
      <template #body-cell-actions="{ row }">
        <q-td class="text-right">
          <template v-if="section === 'products'">
            <q-btn v-if="archived" flat label="Restaurar" @click="confirm(row)" />
            <template v-else>
              <q-btn flat label="Editar" @click="openEditor(row)" />
              <q-btn flat label="Archivar" :disable="row.stock > 0" @click="confirm(row)" />
            </template>
          </template>
          <q-btn v-else flat :label="section === 'inventory' ? 'Movimientos' : 'Ver detalle'" @click="openDetail(row)" />
        </q-td>
      </template>
    </q-table>
    <q-pagination v-if="lastPage > 1" v-model="page" :max="lastPage" :max-pages="6" direction-links class="q-mt-md" />

    <q-dialog v-model="editor" :persistent="saving">
      <q-card class="form-card">
        <q-card-section class="text-h6">{{ editingId ? 'Editar producto' : newLabel }}</q-card-section>
        <q-form @submit="save">
          <q-card-section class="q-gutter-md">
            <q-banner v-if="dialogError" role="alert" rounded class="text-negative">{{ dialogError }}</q-banner>
            <template v-if="section === 'products'">
              <q-input v-model="form.sku" label="SKU" outlined maxlength="40" required />
              <q-input v-model="form.name" label="Nombre" outlined maxlength="160" required />
              <q-input v-model="form.description" label="Descripción" outlined maxlength="500" />
              <q-input v-model="form.price" label="Precio de venta (Bs)" outlined type="number" step="0.01" min="0.01" max="100000" required />
              <CatalogPicker v-model="form.category" endpoint="categories" label="Categoría" clearable />
              <q-toggle v-model="form.requires_serial" label="Control por número de serie" :disable="form.stock > 0" />
              <q-input v-model="form.minimum_stock" label="Stock mínimo" outlined type="number" min="0" max="100000" required />
            </template>
            <template v-else-if="section === 'stock-entries'">
              <ProductPicker v-model="form.product" />
              <q-input v-model="form.quantity" label="Cantidad" outlined type="number" min="1" max="100000" required />
              <q-input v-if="form.product?.requires_serial" v-model="form.serials" label="Series (una por línea)" outlined type="textarea" required />
              <q-input v-model="form.note" label="Nota" outlined maxlength="255" />
            </template>
            <template v-else>
              <CatalogPicker v-model="form.customer" endpoint="customers" label="Cliente (opcional)" clearable />
              <div v-for="(line, index) in form.lines" :key="line.key" class="row q-col-gutter-sm items-start">
                <ProductPicker v-model="line.product" class="col-12 col-sm" @update:model-value="line.units = []" />
                <CatalogPicker v-if="line.product?.requires_serial" v-model="line.units" endpoint="series" label="Series disponibles"
                  label-key="serial" :query="{ state: 'available', product_id: line.product.id, branch_id: branch?.id }" multiple class="col-12" />
                <q-input v-model="line.quantity" class="col-8 col-sm-3" label="Cantidad" outlined type="number" min="1" max="100000" required />
                <q-btn flat round icon="delete_outline" :aria-label="'Quitar línea ' + (index + 1)" :disable="form.lines.length === 1" @click="form.lines.splice(index, 1)" />
              </div>
              <q-btn flat icon="add" label="Agregar producto" :disable="form.lines.length >= 50" @click="addLine" />
              <p class="text-subtitle1 q-mb-none">Total estimado: {{ money(estimatedTotal) }}</p>
            </template>
          </q-card-section>
          <q-card-actions align="right">
            <q-btn flat label="Cancelar" v-close-popup :disable="saving" />
            <q-btn unelevated class="md-filled-button" label="Guardar" type="submit" :loading="saving" />
          </q-card-actions>
        </q-form>
      </q-card>
    </q-dialog>
    <q-dialog v-model="confirmation" :persistent="saving">
      <q-card class="form-card">
        <q-card-section class="text-h6">{{ archived ? 'Restaurar' : 'Archivar' }} {{ selected?.name }}</q-card-section>
        <q-card-section v-if="dialogError"><q-banner role="alert" class="text-negative">{{ dialogError }}</q-banner></q-card-section>
        <q-card-actions align="right">
          <q-btn flat label="Cancelar" v-close-popup :disable="saving" />
          <q-btn unelevated class="md-filled-button" :label="archived ? 'Restaurar' : 'Archivar'" :loading="saving" @click="changeProductStatus" />
        </q-card-actions>
      </q-card>
    </q-dialog>

    <q-dialog v-model="detailOpen">
      <q-card class="form-card">
        <q-card-section class="text-h6">{{ section === 'sales' ? 'Venta #' + selected?.id : selected?.name }}</q-card-section>
        <q-card-section>
          <q-spinner v-if="detailLoading" size="30px" />
          <q-banner v-else-if="detailError" role="alert" class="text-negative">{{ detailError }}</q-banner>
          <template v-else-if="section === 'sales' && detail">
            <p>{{ detail.branch?.name }} · Cliente: {{ detail.customer || 'Sin nombre' }}</p>
            <SaleReceipt :sale-id="detail.id" @error="receiptError = $event" />
            <q-banner v-if="receiptError" role="alert" class="text-negative">{{ receiptError }}</q-banner>
            <q-list separator>
              <q-item v-for="line in detail.lines" :key="line.id">
                <q-item-section>
                  {{ line.product.name }} · {{ line.quantity }} × {{ money(line.unit_price_cents) }}
                  <q-item-label v-if="line.serial_units?.length" caption>Series: {{ line.serial_units.map(unit => unit.serial).join(', ') }}</q-item-label>
                </q-item-section>
              </q-item>
            </q-list>
            <p class="q-mt-md">Total: {{ money(detail.total_cents) }}</p>
          </template>
          <template v-else-if="detail">
            <p>Existencias actuales: {{ detail.product.stock }}</p>
            <template v-for="movement in movementGroups" :key="movement.key">
              <h2 class="text-subtitle1">{{ movement.label }}</h2>
              <q-list separator dense>
                <q-item v-for="row in detail[movement.key].data" :key="row.id">
                  <q-item-section>{{ date(row.created_at) }} · {{ movement.sign }}{{ row.quantity }}
                    <q-item-label v-if="row.note" caption>{{ row.note }}</q-item-label>
                  </q-item-section>
                </q-item>
              </q-list>
              <p v-if="!detail[movement.key].total">Sin movimientos.</p>
              <q-pagination v-if="detail[movement.key].last_page > 1" v-model="movementPages[movement.key]"
                :max="detail[movement.key].last_page" :max-pages="5" direction-links />
            </template>
          </template>
        </q-card-section>
        <q-card-actions align="right"><q-btn flat label="Cerrar" v-close-popup /></q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup>
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { api } from '@/api.js'
import ProductPicker from '@/components/ProductPicker.vue'
import CatalogPicker from '@/components/CatalogPicker.vue'
import SaleReceipt from '@/components/SaleReceipt.vue'

const { section } = defineProps({ section: { type: String, required: true } })
const headings = { products: 'Productos', 'stock-entries': 'Entradas de stock', sales: 'Ventas', inventory: 'Inventario' }
const labels = { products: 'Nuevo producto', 'stock-entries': 'Registrar entrada', sales: 'Registrar venta' }
const heading = headings[section]
const hasBranch = section !== 'products'
const branch = ref(null)
const receiptError = ref('')
onMounted(async () => {
  if (!hasBranch) return
  try {
    const { data } = await api('branches?default=1')
    branch.value = data[0] ?? null
  } catch (failure) {
    error.value = failure.message
  }
})
const newLabel = labels[section]
const inventoryStates = [{ label: 'Todos', value: '' }, { label: 'Stock bajo', value: 'low' }, { label: 'Agotado', value: 'out' }]
const movementGroups = [{ key: 'entries', label: 'Entradas', sign: '+' }, { key: 'sales', label: 'Salidas por venta', sign: '−' }]
const movementPages = reactive({ entries: 1, sales: 1 })
const currency = new Intl.NumberFormat('es-BO', { style: 'currency', currency: 'BOB' })
const money = value => currency.format(value / 100)
const date = value => new Date(value).toLocaleString('es-BO')
const column = (name, label, field = name, align = 'left', format) => ({ name, label, field, align, format })
const actions = column('actions', 'Acciones', 'id', 'right')
const common = [column('sku', 'SKU'), column('name', 'Producto')]
const columns = {
  products: [...common, column('price_cents', 'Precio', 'price_cents', 'right', money), column('minimum_stock', 'Mínimo'), column('stock', 'Existencias'), actions],
  'stock-entries': [column('created_at', 'Fecha', 'created_at', 'left', date), column('product', 'Producto', row => row.product.name), column('quantity', 'Unidades'), column('note', 'Nota'), column('user_id', 'Usuario')],
  sales: [column('id', 'Venta'), column('created_at', 'Fecha', 'created_at', 'left', date), column('customer', 'Cliente', row => row.customer || '—'), column('lines_count', 'Líneas'), column('total_cents', 'Total', 'total_cents', 'right', money), actions],
  inventory: [...common, column('stock', 'Existencias'), column('minimum_stock', 'Mínimo'), column('level', 'Estado'), actions]
}[section]

const rows = ref([])
const page = ref(1)
const lastPage = ref(1)
const search = ref('')
const archived = ref(false)
const inventoryState = ref('')
const loading = ref(false)
const error = ref('')
const message = ref('')
const dialogError = ref('')
const editor = ref(false)
const confirmation = ref(false)
const saving = ref(false)
const editingId = ref(null)
const selected = ref(null)
const form = reactive({})
const detailOpen = ref(false)
const detailLoading = ref(false)
const detailError = ref('')
const detail = ref(null)
let listRequest = 0
let detailRequest = 0
let lineKey = 0

const estimatedTotal = computed(() => (form.lines ?? []).reduce((total, line) =>
  total + (line.product?.price_cents ?? 0) * (Number(line.quantity) || 0), 0))

watch([search, archived, inventoryState, branch], () => { page.value = 1 }, { flush: 'sync' })
watch([page, search, archived, inventoryState, branch], load, { immediate: true })
watch(movementPages, () => { if (detailOpen.value) loadDetail() })

async function load () {
  const current = ++listRequest
  loading.value = true
  error.value = ''
  const query = new URLSearchParams({ page: page.value })
  if (section === 'products') {
    query.set('archived', Number(archived.value))
    if (search.value) query.set('search', search.value)
  }
  if (branch.value) query.set('branch_id', branch.value.id)
  if (section === 'inventory' && inventoryState.value) query.set('state', inventoryState.value)
  try {
    const result = await api(section + '?' + query)
    if (current !== listRequest) return
    lastPage.value = result.meta.last_page
    if (page.value > lastPage.value) page.value = lastPage.value
    else rows.value = result.data
  } catch (failure) {
    if (current === listRequest) error.value = failure.message
  } finally {
    if (current === listRequest) loading.value = false
  }
}

function addLine () {
  form.lines.push({ key: ++lineKey, product: null, quantity: 1, units: [] })
}

function openEditor (row) {
  editingId.value = row?.id ?? null
  dialogError.value = ''
  Object.assign(form, {
    sku: row?.sku ?? '', name: row?.name ?? '', description: row?.description ?? '',
    price: row ? (row.price_cents / 100).toFixed(2) : '', minimum_stock: row?.minimum_stock ?? 0,
    product: null, quantity: 1, note: '', serials: '', customer: null, lines: [], category: row?.category ?? null, requires_serial: !!row?.requires_serial, stock: row?.stock ?? 0
  })
  if (section === 'sales') addLine()
  editor.value = true
}

function confirm (row) {
  selected.value = row
  dialogError.value = ''
  confirmation.value = true
}

async function save () {
  const body = {
    products: () => ({ sku: form.sku, name: form.name, description: form.description, price_cents: Math.round(Number(form.price) * 100), minimum_stock: Number(form.minimum_stock), category_id: form.category?.id ?? null, requires_serial: form.requires_serial }),
    'stock-entries': () => ({ branch_id: branch.value?.id, product_id: form.product?.id, quantity: Number(form.quantity), note: form.note, serials: form.serials.split(/\r?\n/).map(value => value.trim()).filter(Boolean) }),
    sales: () => ({ branch_id: branch.value?.id, customer_id: form.customer?.id, lines: form.lines.map(line => ({ product_id: line.product?.id, quantity: Number(line.quantity), serial_unit_ids: line.units.map(unit => unit.id) })) })
  }[section]()
  await submit(editingId.value ? section + '/' + editingId.value : section, editingId.value ? 'PATCH' : 'POST', body)
}

async function changeProductStatus () {
  const path = section + '/' + selected.value.id
  await submit(archived.value ? path + '/restore' : path, archived.value ? 'PATCH' : 'DELETE')
}

async function submit (path, method, body) {
  saving.value = true
  dialogError.value = ''
  message.value = ''
  try {
    await api(path, { method, body })
    editor.value = false
    confirmation.value = false
    message.value = 'Cambios guardados.'
    if (method === 'POST') page.value = 1
    await load()
  } catch (failure) {
    dialogError.value = failure.message
  } finally {
    saving.value = false
  }
}

function openDetail (row) {
  selected.value = row
  detail.value = null
  receiptError.value = ''
  detailOpen.value = true
  movementPages.entries = 1
  movementPages.sales = 1
  loadDetail()
}

async function loadDetail () {
  const current = ++detailRequest
  detailError.value = ''
  detailLoading.value = true
  try {
    const path = section + '/' + selected.value.id
    const query = new URLSearchParams({ entries_page: movementPages.entries, sales_page: movementPages.sales })
    if (branch.value) query.set('branch_id', branch.value.id)
    const result = await api(section === 'inventory' ? path + '?' + query : path)
    if (current === detailRequest) detail.value = result.data ?? result
  } catch (failure) {
    if (current === detailRequest) detailError.value = failure.message
  } finally {
    if (current === detailRequest) detailLoading.value = false
  }
}
</script>

<style scoped>
.warehouse { max-width: 1320px; margin-inline: auto; }
.form-card { width: min(100%, 720px); }
.inventory-filter { max-width: 260px; }
</style>
