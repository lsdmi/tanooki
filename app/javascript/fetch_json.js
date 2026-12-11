export function csrfToken() {
  return document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
}

export async function fetchJson(url, { method = 'GET', body = null } = {}) {
  const headers = {
    'Content-Type': 'application/json',
    'X-CSRF-Token': csrfToken(),
    Accept: 'application/json'
  }

  const response = await fetch(url, {
    method,
    headers,
    body: body ? JSON.stringify(body) : null
  })

  const data = await response.json()
  return { response, data }
}
