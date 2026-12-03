<template>
  <q-btn flat color="primary" label="Imprimir recibo" :loading="loading" @click="print" />
</template>

<script setup>
import { ref } from 'vue'
import { api } from '@/api.js'

const props = defineProps({ saleId: { type: Number, required: true } })
const emit = defineEmits(['error'])
const loading = ref(false)
const currency = new Intl.NumberFormat('es-BO', { style: 'currency', currency: 'BOB' })

async function print () {
  const popup = window.open('', '_blank', 'popup,width=640,height=720')
  if (!popup) {
    emit('error', 'Habilita las ventanas emergentes para imprimir el recibo.')
    return
  }
  popup.opener = null
  loading.value = true
  emit('error', '')
  try {
    const { data } = await api('sales/' + props.saleId + '/receipt', { method: 'POST' })
    const { details } = data
    const doc = popup.document
    doc.title = 'Recibo ' + data.id
    const write = (tag, content) => {
      const element = doc.createElement(tag)
      element.textContent = content
      doc.body.appendChild(element)
    }
    write('h1', 'Importadora Click · Recibo ' + data.id)
    write('p', 'Comprobante comercial')
    write('p', 'Venta #' + details.sale_id + ' · ' + new Date(details.date).toLocaleString('es-BO'))
    write('p', 'Sucursal: ' + (details.branch ?? '—') + ' · Cliente: ' + (details.customer ?? '—'))
    for (const line of details.lines) {
      write('p', line.name + ' · ' + line.quantity + ' × ' + currency.format(line.unit_price_cents / 100))
      if (line.serials.length) write('p', 'Series: ' + line.serials.join(', '))
    }
    write('h2', 'Total ' + currency.format(details.total_cents / 100))
    popup.focus()
    popup.print()
  } catch (failure) {
    popup.close()
    emit('error', failure.message)
  } finally {
    loading.value = false
  }
}
</script>
