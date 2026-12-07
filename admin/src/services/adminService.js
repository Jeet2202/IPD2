const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

function getAuthHeaders() {
  const token = localStorage.getItem('admin_auth_token') || localStorage.getItem('access_token');
  const headers = { 'Content-Type': 'application/json' };
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }
  return headers;
}

// Write calls throw on failure so the page can show the backend's message instead of pretending it saved.
async function sendJson(method, path, payload, fallbackMessage) {
  const res = await fetch(`${API_BASE_URL}${path}`, {
    method,
    headers: getAuthHeaders(),
    body: payload === undefined ? undefined : JSON.stringify(payload),
  });
  const body = await res.json().catch(() => null);
  if (!res.ok) {
    const detail = body?.detail;
    const msg =
      (typeof detail === 'string' && detail) ||
      detail?.message ||
      body?.message ||
      body?.error?.message ||
      fallbackMessage;
    throw new Error(msg);
  }
  return body?.data ?? body;
}

export const adminService = {
  // ── Catalog writes (existing backend endpoints; admin only) ──────────────
  getServiceDetail(id) {
    return sendJson('GET', `/services/${id}`, undefined, 'Could not load service details');
  },

  createService(payload) {
    return sendJson('POST', '/services', payload, 'Could not create service');
  },

  createCategory(payload) {
    return sendJson('POST', '/categories', payload, 'Could not create category');
  },

  updateService(id, payload) {
    return sendJson('PUT', `/services/${id}`, payload, 'Could not save service');
  },

  deactivateService(id) {
    return sendJson('DELETE', `/services/${id}`, undefined, 'Could not deactivate service');
  },

  updateCategory(id, payload) {
    return sendJson('PUT', `/categories/${id}`, payload, 'Could not save category');
  },

  deactivateCategory(id) {
    return sendJson('DELETE', `/categories/${id}`, undefined, 'Could not deactivate category');
  },

  async getDashboard() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/dashboard`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend dashboard fetch error:', e);
    }
    return null;
  },

  async getCustomers() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/customers`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend customers error:', e);
    }
    return [];
  },

  async getCustomerDetails(id) {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/customers/${id}`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend customer details error:', e);
    }
    return null;
  },

  async getWorkers() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/workers`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend workers error:', e);
    }
    return [];
  },

  async getWorkerDetails(id) {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/workers/${id}`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend worker details error:', e);
    }
    return null;
  },

  async updateWorkerProfile(id, payload) {
    const res = await fetch(`${API_BASE_URL}/admin/workers/${id}/profile`, {
      method: 'PATCH',
      headers: getAuthHeaders(),
      body: JSON.stringify(payload),
    });
    if (!res.ok) {
      const err = await res.json().catch(() => ({ detail: 'Failed to update worker profile' }));
      const msg = typeof err.detail === 'string' ? err.detail : (err.detail?.message || err.message || 'Failed to update worker profile');
      throw new Error(msg);
    }
    return await res.json();
  },

  async getVerifications() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/verifications`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend verifications error:', e);
    }
    return [];
  },

  async getVerificationById(id) {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/verifications/${id}`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend verification detail error:', e);
    }
    return null;
  },

  async reviewVerification(id, status, notes = '') {
    try {
      const res = await fetch(
        `${API_BASE_URL}/admin/verifications/${id}/review?status_update=${encodeURIComponent(status)}&notes=${encodeURIComponent(notes)}`,
        { method: 'PUT', headers: getAuthHeaders() }
      );
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend verification review error:', e);
    }
    return null;
  },

  async getJobs() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/jobs`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend jobs error:', e);
    }
    return [];
  },

  async getServices() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/services`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend services error:', e);
    }
    return [];
  },

  async getCategories() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/categories`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend categories error:', e);
    }
    return [];
  },

  async getQuotations() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/quotations`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend quotations error:', e);
    }
    return [];
  },

  async getInspections() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/inspections`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend inspections error:', e);
    }
    return [];
  },

  async getPayments() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/payments`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend payments error:', e);
    }
    return null;
  },

  async getAuditLogs() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/audit-logs`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend audit logs error:', e);
    }
    return [];
  },

  async getSettings() {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/settings`, { headers: getAuthHeaders() });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend settings error:', e);
    }
    return null;
  },

  async updateSettings(data) {
    try {
      const res = await fetch(`${API_BASE_URL}/admin/settings`, {
        method: 'PUT',
        headers: getAuthHeaders(),
        body: JSON.stringify(data),
      });
      if (res.ok) return await res.json();
    } catch (e) {
      console.warn('Backend update settings error:', e);
    }
    return null;
  },
};
