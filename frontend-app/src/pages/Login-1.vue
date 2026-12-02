<template>
  <q-layout>
    <q-page-container>
      <!--
        Renders outside MainLayout. The gradient backdrop (#7028e4 -> #e5b2ca)
        was fixed in both schemes and the card on top was Quasar's default
        white; both are surface roles now, so the screen follows the theme.
      -->
      <q-page class="flex md-login flex-center q-pa-md">
        <q-card flat class="md-login__card">
          <q-card-section>
            <q-avatar size="103px" class="absolute-center md-login__avatar">
              <img width="103" height="103" :src="profileImage" alt="">
            </q-avatar>
          </q-card-section>
          <q-card-section>
            <div class="text-center q-pt-lg">
              <div class="col md-headline-small ellipsis">
                Iniciar sesión
              </div>
            </div>
          </q-card-section>
          <q-card-section>
            <q-form
              class="q-gutter-md"
              @submit="submit"
            >
              <q-banner v-if="error || sessionError" role="alert" rounded class="text-negative">{{ error || sessionError }}</q-banner>
              <q-input
                outlined
                dense
                v-model="email"
                type="email"
                autocomplete="username"
                required
                label="Correo electrónico"
                lazy-rules
              />

              <q-input
                type="password"
                outlined
                dense
                v-model="password"
                label="Contraseña"
                autocomplete="current-password"
                required
                lazy-rules

              />

              <div>
                <q-btn label="Entrar" type="submit" :loading="loading" unelevated class="md-filled-button" />
              </div>
            </q-form>
          </q-card-section>
        </q-card>
      </q-page>
    </q-page-container>
  </q-layout>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { sessionError, signIn } from '@/session.js'

const router = useRouter()
const profileImage = import.meta.env.BASE_URL + 'profile.svg'
const email = ref('')
const password = ref('')
const loading = ref(false)
const error = ref('')

async function submit () {
  loading.value = true
  error.value = ''
  try {
    await signIn({ email: email.value, password: password.value })
    await router.replace({ name: 'products' })
  } catch (failure) {
    error.value = failure.message
  } finally {
    loading.value = false
    password.value = ''
  }
}
</script>

<style scoped>
.md-login {
  background: var(--md-sys-color-surface);
  color: var(--md-sys-color-on-surface);
}

/*
 * Was an inline `{'width': $q.screen.lt.sm ? '80%' : '30%'}`. A clamp holds the
 * M3 dialog width at every breakpoint without a screen-size branch, and the
 * container tone is what separates the card from the page now that neither is
 * painted a fixed colour.
 */
.md-login__card {
  inline-size: min(100%, 400px);
  background: var(--md-sys-color-surface-container-high);
  color: var(--md-sys-color-on-surface);
  border-radius: var(--md-sys-shape-corner-extra-large);
}

.md-login__avatar {
  box-shadow: 0 0 0 4px var(--md-sys-color-surface-container-high);
}

/* Quasar's filled `color` prop hardcodes `text-white`, which the dark-scheme
   primary cannot carry. */
</style>
