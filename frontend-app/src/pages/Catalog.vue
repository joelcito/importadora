<template>
  <q-page padding>
    <div class="row items-center justify-between q-mb-md">
      <h1 class="md-headline-medium q-ma-none">{{ heading }}</h1>
      <q-btn unelevated class="md-filled-button" icon="add" label="Nuevo registro" @click="edit()" />
    </div>
    <div class="row q-gutter-md q-mb-md">
      <q-input v-model="search" outlined dense clearable debounce="300" label="Buscar nombre" />
      <q-toggle v-model="archived" label="Ver archivados" />
    </div>
    <q-banner v-if="error" role="alert" class="text-negative q-mb-md">{{ error }}</q-banner>
    <q-table :rows="rows" :columns="columns" row-key="id" flat bordered :loading="loading"
      :pagination="{ rowsPerPage: 0 }" hide-pagination no-data-label="Sin registros">
      <template #body-cell-actions="{ row }">
        <q-td class="text-right">
          <q-btn v-if="archived" flat label="Restaurar" @click="confirm(row)" />
          <template v-else>
            <q-btn flat label="Editar" @click="edit(row)" />
            <q-btn flat label="Archivar" :disable="row.code === 'PRINCIPAL'" @click="confirm(row)" />
          </template>
        </q-td>
      </template>
    </q-table>
    <q-pagination v-if="lastPage > 1" v-model="page" :max="lastPage" direction-links class="q-mt-md" />
    <q-dialog v-model="dialog" :persistent="saving">
      <q-card style="width: 460px">
        <q-form @submit="submit">
          <q-card-section class="text-h6">{{ changingState ? (archived ? 'Restaurar' : 'Archivar') + ' ' + form.name : form.id ? 'Editar registro' : 'Nuevo registro' }}</q-card-section>
          <q-card-section v-if="dialogError"><q-banner role="alert" class="text-negative">{{ dialogError }}</q-banner></q-card-section>
          <q-card-section v-if="!changingState" class="q-gutter-md">
            <q-input v-for="field in fields" :key="field.name" v-model="form[field.name]" outlined
              :label="field.label" :required="field.required" :type="field.type ?? 'text'" :maxlength="field.max"
              :readonly="field.name === 'code' && form.code === 'PRINCIPAL' && !!form.id" />
          </q-card-section>
          <q-card-actions align="right">
            <q-btn flat label="Cancelar" v-close-popup :disable="saving" />
            <q-btn unelevated class="md-filled-button" type="submit" :loading="saving"
              :label="changingState ? archived ? 'Restaurar' : 'Archivar' : 'Guardar'" />
          </q-card-actions>
        </q-form>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup>
import { reactive, ref, watch } from 'vue'
import { api } from '@/api.js'

const { section } = defineProps({ section: { type: String, required: true } })
const headings = { branches: 'Sucursales', categories: 'Categorías', customers: 'Clientes' }
const heading = headings[section]
const fields = [
  { name: 'name', label: 'Nombre', required: true, max: 160 },
  ...{
    branches: [{ name: 'code', label: 'Código', required: true, max: 30 }, { name: 'address', label: 'Dirección', max: 255 }],
    categories: [{ name: 'description', label: 'Descripción', max: 255 }],
    customers: [{ name: 'document', label: 'Documento / NIT', max: 40 }, { name: 'email', label: 'Correo', type: 'email', max: 255 }, { name: 'phone', label: 'Teléfono', max: 40 }],
  }[section]
]
const columns = [...fields.map(field => ({ ...field, field: field.name, align: 'left' })), { name: 'actions', label: 'Acciones', align: 'right' }]
const rows = ref([])
const search = ref('')
const archived = ref(false)
const page = ref(1)
const lastPage = ref(1)
const error = ref('')
const dialogError = ref('')
const loading = ref(false)
const saving = ref(false)
const dialog = ref(false)
const changingState = ref(false)
const form = reactive({})
let request = 0

watch([search, archived], () => { page.value = 1 }, { flush: 'sync' })
watch([search, archived, page], load, { immediate: true })

async function load () {
  const current = ++request
  loading.value = true
  error.value = ''
  try {
    const params = new URLSearchParams({ search: search.value ?? '', archived: Number(archived.value), page: page.value })
    const result = await api(section + '?' + params)
    if (current !== request) return
    lastPage.value = result.meta.last_page
    if (page.value > lastPage.value) page.value = lastPage.value
    else rows.value = result.data
  } catch (failure) {
    if (current === request) error.value = failure.message
  } finally {
    if (current === request) loading.value = false
  }
}

function edit (row) {
  changingState.value = false
  form.id = row?.id
  for (const field of fields) form[field.name] = row?.[field.name] ?? ''
  dialogError.value = ''
  dialog.value = true
}

function confirm (row) {
  edit(row)
  changingState.value = true
}

async function submit () {
  saving.value = true
  dialogError.value = ''
  const record = form.id ? section + '/' + form.id : section
  try {
    if (changingState.value) await api(archived.value ? record + '/restore' : record, { method: archived.value ? 'PATCH' : 'DELETE' })
    else await api(record, { method: form.id ? 'PATCH' : 'POST', body: Object.fromEntries(fields.map(field => [field.name, form[field.name]])) })
    dialog.value = false
    await load()
  } catch (failure) {
    dialogError.value = failure.message
  } finally {
    saving.value = false
  }
}
</script>
