<template>
  <q-select v-model="selection" :options="options" :option-label="labelKey" :multiple="multiple" :label="label"
    :use-chips="multiple" use-input outlined dense :clearable="clearable" input-debounce="250"
    :error="!!error" :error-message="error" @filter="filter">
    <template #no-option><q-item><q-item-section>Sin coincidencias</q-item-section></q-item></template>
  </q-select>
</template>

<script setup>
import { ref } from 'vue'
import { api } from '@/api.js'

const props = defineProps({
  endpoint: { type: String, required: true },
  label: { type: String, required: true },
  labelKey: { type: String, default: 'name' },
  query: { type: Object, default: () => ({}) },
  multiple: Boolean,
  clearable: Boolean,
})
const selection = defineModel()
const options = ref([])
const error = ref('')

async function filter (search, update) {
  try {
    const params = new URLSearchParams({ ...props.query, search })
    const result = await api(props.endpoint + '?' + params)
    update(() => {
      error.value = ''
      options.value = result.data
    })
  } catch (failure) {
    update(() => {
      options.value = []
      error.value = failure.message
    })
  }
}
</script>
