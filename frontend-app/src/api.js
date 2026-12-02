const base = '/api/v1/'

export async function api(path, { method = 'GET', body } = {}) {
  const headers = { Accept: 'application/json' }

  if (method !== 'GET') {
    const { token } = await api('csrf')
    headers['X-CSRF-TOKEN'] = token
  }

  if (body !== undefined) headers['Content-Type'] = 'application/json'

  const response = await fetch(base + path, {
    method,
    headers,
    credentials: 'same-origin',
    body: body === undefined ? undefined : JSON.stringify(body),
  })

  if (response.status === 204) return null

  const payload = await response.json().catch(() => ({}))

  if (!response.ok) {
    const errors = Object.values(payload.errors ?? {}).flat()
    const message = response.status === 401
      ? 'Tu sesión ha caducado. Vuelve a iniciar sesión.'
      : errors[0] ?? payload.message ?? 'No fue posible completar la solicitud.'
    throw Object.assign(new Error(message), { status: response.status })
  }

  return payload
}

