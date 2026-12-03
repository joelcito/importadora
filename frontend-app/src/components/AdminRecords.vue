<template>
  <section>
    <div class="row items-center justify-between q-gutter-sm q-mb-md">
      <h1>{{ title }}</h1>
      <q-btn unelevated color="primary" icon="add" :label="users ? 'Nuevo usuario' : 'Nuevo rol'" @click="edit()" />
    </div>
    <q-btn-toggle v-model="archived" class="q-mb-md" unelevated toggle-color="primary" :options="statuses" />
    <q-banner v-if="error" role="alert" rounded class="bg-red-1 text-negative q-mb-md">{{ error }}</q-banner>
    <q-table flat bordered hide-pagination :rows="rows" :columns="columns" row-key="id" :loading="loading"
      :pagination="{ rowsPerPage: 0 }" no-data-label="No hay registros">
      <template #body-cell-actions="{ row }">
        <q-td class="text-right">
          <q-btn v-if="archived" flat dense color="primary" label="Restaurar" @click="confirm(row)" />
          <template v-else>
            <q-btn flat dense color="primary" label="Editar" :disable="row.protected" @click="edit(row)" />
            <q-btn flat dense color="negative" label="Archivar" :disable="row.protected || (users && row.id === account.id)" @click="confirm(row)" />
          </template>
        </q-td>
      </template>
    </q-table>
    <q-pagination v-if="lastPage > 1" v-model="page" :max="lastPage" :max-pages="6" direction-links class="q-mt-md" />

    <q-dialog v-model="editor" :persistent="saving">
      <q-card class="dialog-card">
        <q-card-section class="text-h6">{{ form.id ? 'Editar' : 'Crear' }} {{ users ? 'usuario' : 'rol' }}</q-card-section>
        <q-form @submit="save">
          <q-card-section class="q-gutter-md">
            <q-banner v-if="dialogError" role="alert" rounded class="bg-red-1 text-negative">{{ dialogError }}</q-banner>
            <q-input v-model="form.name" outlined label="Nombre" maxlength="255" required />
            <template v-if="users">
              <q-input v-model="form.email" outlined label="Correo electrónico" type="email" maxlength="255" required />
              <q-input v-model="form.password" outlined :label="form.id ? 'Nueva contraseña (opcional)' : 'Contraseña'"
                autocomplete="new-password" type="password" minlength="8" maxlength="72" :required="!form.id" />
              <q-select v-model="form.role_id" outlined label="Rol" :options="roles" option-value="id" option-label="name"
                emit-value map-options :disable="form.id === account.id" :rules="[value => !!value || 'Selecciona un rol']" />
            </template>
            <q-option-group v-if="!users" v-model="form.permissions" :options="permissions" type="checkbox" aria-label="Permisos" />
          </q-card-section>
          <q-card-actions align="right">
            <q-btn flat label="Cancelar" v-close-popup :disable="saving" />
            <q-btn unelevated color="primary" label="Guardar" type="submit" :loading="saving" />
          </q-card-actions>
        </q-form>
      </q-card>
    </q-dialog>

    <q-dialog v-model="confirmation" :persistent="saving">
      <q-card class="dialog-card">
        <q-card-section class="text-h6">{{ archived ? 'Restaurar' : 'Archivar' }} {{ selected?.name }}</q-card-section>
        <q-card-section v-if="dialogError">
          <q-banner role="alert" rounded class="bg-red-1 text-negative">{{ dialogError }}</q-banner>
        </q-card-section>
        <q-card-actions align="right">
          <q-btn flat label="Cancelar" v-close-popup :disable="saving" />
          <q-btn unelevated :color="archived ? 'primary' : 'negative'" :label="archived ? 'Restaurar' : 'Archivar'" :loading="saving" @click="changeStatus" />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </section>
</template>

<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { api } from '../api'

const props = defineProps({
  section: { type: String, required: true },
  account: { type: Object, required: true },
})
const users = computed(() => props.section === 'users')
const title = computed(() => users.value ? 'Usuarios' : 'Roles')
const statuses = [{ label: 'Activos', value: false }, { label: 'Archivados', value: true }]
const columns = computed(() => [
  { name: 'name', label: 'Nombre', field: 'name', align: 'left' },
  ...(users.value ? [
    { name: 'email', label: 'Correo electrónico', field: 'email', align: 'left' },
    { name: 'role', label: 'Rol', field: row => row.role?.name ?? 'Sin rol activo', align: 'left' },
  ] : []),
  { name: 'actions', label: 'Acciones', align: 'right' },
])

const rows = ref([])
const roles = ref([])
const page = ref(1)
const lastPage = ref(1)
const archived = ref(false)
const loading = ref(false)
const saving = ref(false)
const error = ref('')
const dialogError = ref('')
const editor = ref(false)
const confirmation = ref(false)
const selected = ref(null)
const form = reactive({})
const permissions = [
  { value: 'manage-administration', label: 'Administrar usuarios y roles' },
  { value: 'manage-catalog', label: 'Administrar sucursales, categorías y productos' },
  { value: 'manage-customers', label: 'Administrar clientes' },
  { value: 'view-inventory', label: 'Consultar inventario' },
  { value: 'receive-stock', label: 'Registrar entradas' },
  { value: 'sell', label: 'Registrar ventas y generar recibos' },
  { value: 'invoice', label: 'Gestionar facturación' },
  { value: 'view-reports', label: 'Consultar reportes' },
]
let requestNumber = 0

watch(archived, () => { page.value = 1 }, { flush: 'sync' })
watch([page, archived], load, { immediate: true })

async function load() {
  const currentRequest = ++requestNumber
  loading.value = true
  error.value = ''
  try {
    const result = await api(`${props.section}?page=${page.value}&archived=${Number(archived.value)}`)
    if (currentRequest !== requestNumber) return
    lastPage.value = result.meta.last_page
    if (page.value > lastPage.value) {
      page.value = lastPage.value
      return
    }
    rows.value = result.data
  } catch (failure) {
    if (currentRequest === requestNumber) error.value = failure.message
  } finally {
    if (currentRequest === requestNumber) loading.value = false
  }
}

async function edit(row) {
  dialogError.value = ''
  Object.assign(form, { id: row?.id, name: row?.name ?? '', email: row?.email ?? '', password: '', role_id: row?.role_id ?? null, permissions: [...(row?.permissions ?? [])] })
  if (users.value) {
    try {
      const options = []
      let nextPage = 1
      let totalPages
      do {
        const result = await api(`roles?page=${nextPage++}`)
        options.push(...result.data)
        totalPages = result.meta.last_page
      } while (nextPage <= totalPages)
      roles.value = options
    } catch (failure) {
      error.value = failure.message
      return
    }
  }
  editor.value = true
}

function confirm(row) {
  selected.value = row
  dialogError.value = ''
  confirmation.value = true
}

async function save() {
  const { id, name, email, password, role_id } = form
  const body = users.value ? { name, email, password, role_id } : { name, permissions: form.permissions }
  await submit(id ? `${props.section}/${id}` : props.section, id ? 'PATCH' : 'POST', body)
}

async function changeStatus() {
  const recordPath = `${props.section}/${selected.value.id}`
  await submit(archived.value ? `${recordPath}/restore` : recordPath, archived.value ? 'PATCH' : 'DELETE')
}

async function submit(path, method, body) {
  saving.value = true
  dialogError.value = ''
  try {
    await api(path, { method, body })
    editor.value = false
    confirmation.value = false
    await load()
  } catch (failure) {
    dialogError.value = failure.message
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
h1 { font-size: 2rem; line-height: 1.25; font-weight: 700; margin: 0; }
.dialog-card { width: min(460px, 100%); }
</style>
