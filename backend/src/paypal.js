// PayPal Sandbox calls. The client secret stays in backend/.env and is not logged.

function apiBase() {
  return (process.env.PAYPAL_API_BASE || 'https://api-m.sandbox.paypal.com').replace(/\/$/, '');
}

function returnBase() {
  return (process.env.PAYPAL_RETURN_BASE || 'http://localhost:3000').replace(/\/$/, '');
}

async function accessToken() {
  const id = process.env.PAYPAL_CLIENT_ID || '';
  const secret = process.env.PAYPAL_CLIENT_SECRET || '';
  if (!id || !secret) {
    const error = new Error('PayPal is not configured.');
    error.status = 503;
    throw error;
  }
  const auth = Buffer.from(`${id}:${secret}`).toString('base64');
  const response = await fetch(`${apiBase()}/v1/oauth2/token`, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${auth}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: 'grant_type=client_credentials',
  });
  const body = await response.json();
  if (!response.ok || typeof body.access_token !== 'string') {
    const error = new Error('PayPal sign-in failed.');
    error.status = 502;
    throw error;
  }
  return body.access_token;
}

async function paypalFetch(path, options) {
  const token = await accessToken();
  const response = await fetch(`${apiBase()}${path}`, {
    ...options,
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
  });
  const text = await response.text();
  const body = text ? JSON.parse(text) : {};
  return { ok: response.ok, status: response.status, body };
}

function safeAppUrl(value) {
  if (typeof value !== 'string' || !value.trim()) {
    return '';
  }
  try {
    const url = new URL(value.trim());
    if (url.protocol !== 'http:' && url.protocol !== 'https:') {
      return '';
    }
    if (url.username || url.password) {
      return '';
    }
    if (url.hostname !== 'localhost' && url.hostname !== '127.0.0.1') {
      return '';
    }
    return url.origin;
  } catch (_error) {
    return '';
  }
}

async function createOrder(payment, appReturnUrl) {
  const next = safeAppUrl(appReturnUrl);
  const nextQuery = next ? `?next=${encodeURIComponent(next)}` : '';
  const result = await paypalFetch('/v2/checkout/orders', {
    method: 'POST',
    body: JSON.stringify({
      intent: 'CAPTURE',
      purchase_units: [
        {
          reference_id: payment._id.toString(),
          description: 'Telemedicine consultation',
          amount: {
            currency_code: payment.currency || 'HKD',
            value: Number(payment.amount).toFixed(2),
          },
        },
      ],
      application_context: {
        brand_name: 'Digital Platform for Telemedicine',
        user_action: 'PAY_NOW',
        return_url: `${returnBase()}/api/payments/paypal/return${nextQuery}`,
        cancel_url: `${returnBase()}/api/payments/paypal/cancel${nextQuery}`,
      },
    }),
  });
  if (!result.ok || typeof result.body.id !== 'string') {
    const error = new Error('PayPal could not start the payment.');
    error.status = 502;
    throw error;
  }
  const approve = (result.body.links || []).find((link) => link.rel === 'approve');
  if (!approve || typeof approve.href !== 'string') {
    const error = new Error('PayPal could not start the payment.');
    error.status = 502;
    throw error;
  }
  return { orderId: result.body.id, approveUrl: approve.href };
}

async function captureOrder(orderId) {
  const result = await paypalFetch(`/v2/checkout/orders/${encodeURIComponent(orderId)}/capture`, {
    method: 'POST',
    body: '{}',
  });
  if (result.ok && result.body.status === 'COMPLETED') {
    return true;
  }
  // A second return visit can arrive after PayPal has already captured the order.
  if (result.status === 422) {
    const existing = await paypalFetch(`/v2/checkout/orders/${encodeURIComponent(orderId)}`, {
      method: 'GET',
    });
    return existing.ok && existing.body.status === 'COMPLETED';
  }
  return false;
}

module.exports = { createOrder, captureOrder, safeAppUrl };
