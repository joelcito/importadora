<template>
  <q-select v-model="product" :options="options" :option-label="label" use-input input-debounce="300"
    label="Producto" outlined :rules="[value => !!value || 'Selecciona un producto']" @filter="filter"
    :error="!!error" :error-message="error">
    <template #no-option><q-item><q-item-section>Sin coincidencias</q-item-section></q-item></template>
  </q-select>
</template>

<script setup>
import { ref } from 'vue'
import { api } from '@/api.js'

const product = defineModel({ default: null })
const options = ref([])
const error = ref('')
const label = item => item ? item.sku + ' · ' + item.name + (item.requires_serial ? ' · con serie' : '') : ''

async function filter (text, update) {
  try {
    const { data } = await api('products?' + new URLSearchParams({ search: text }))
    update(() => {
      options.value = data
      error.value = ''
    })
  } catch (failure) {
    update(() => {
      options.value = []
      error.value = failure.message
    })
  }
}
</script>
