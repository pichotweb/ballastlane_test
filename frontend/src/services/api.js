const API_BASE_URL = '/api/v1'

function getAuthToken() {
  return localStorage.getItem('auth_token')
}

function buildHeaders(includeContentType = true) {
  const headers = {}
  const token = getAuthToken()

  if (token) {
    headers['Authorization'] = `Bearer ${token}`
  }

  if (includeContentType) {
    headers['Content-Type'] = 'application/json'
  }

  return headers
}

async function handleResponse(response) {
  const data = await response.json().catch(() => ({}))

  if (!response.ok) {
    const error = new Error(data.error || data.errors?.join(', ') || 'Request failed')
    error.status = response.status
    error.data = data
    throw error
  }

  return data
}

export const api = {
  get(path) {
    return fetch(`${API_BASE_URL}${path}`, {
      headers: buildHeaders(false),
    }).then(handleResponse)
  },

  post(path, body) {
    return fetch(`${API_BASE_URL}${path}`, {
      method: 'POST',
      headers: buildHeaders(),
      body: JSON.stringify(body),
    }).then(handleResponse)
  },

  patch(path, body = {}) {
    return fetch(`${API_BASE_URL}${path}`, {
      method: 'PATCH',
      headers: buildHeaders(),
      body: JSON.stringify(body),
    }).then(handleResponse)
  },

  delete(path) {
    return fetch(`${API_BASE_URL}${path}`, {
      method: 'DELETE',
      headers: buildHeaders(false),
    }).then(handleResponse)
  },
}
