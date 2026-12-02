<template>
  <q-page padding>
    <AdminRecords :key="section" :section="section" :account="account" />
  </q-page>
</template>

<script setup>
import AdminRecords from '@/components/AdminRecords.vue'
import { account } from '@/session.js'

defineProps({ section: { type: String, required: true } })
</script>
