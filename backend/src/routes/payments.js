const express = require('express');

const { readToken } = require('../authToken');
const Payment = require('../models/Payment');
const User = require('../models/User');
const { createOrder, captureOrder, safeAppUrl } = require('../paypal');

const router = express.Router();

async function requireUser(req, res, next) {
  try {
    const header = req.get('authorization') || '';
    const token = header.startsWith('Bearer ') ? header.slice('Bearer '.length) : '';
    const payload = readToken(token);
    if (!payload) {
      res.status(401).json({ message: 'Sign in again.' });
      return;
    }
    const user = await User.findById(payload.sub);
    if (!user) {
      res.status(401).json({ message: 'Sign in again.' });
      return;
    }
    req.user = user;
    next();
  } catch (_error) {
    res.status(401).json({ message: 'Sign in again.' });
  }
}

function paymentJson(row) {
  return {
    id: row._id.toString(),
    appointmentId: row.appointment ? row.appointment.toString() : '',
    amount: row.amount,
    currency: row.currency,
    purpose: row.purpose,
    status: row.status,
    provider: row.provider,
  };
}

function page(title, body) {
  return `<!DOCTYPE html><html><head><meta charset="utf-8"><title>${title}</title></head><body><p>${body}</p></body></html>`;
}

function appReturnFrom(req, payment) {
  return safeAppUrl(req.query.next) || safeAppUrl(payment && payment.appReturnUrl);
}

function finishPayment(res, next, status, fallback) {
  if (next) {
    res.redirect(302, `${next}/?payment=${encodeURIComponent(status)}`);
    return;
  }
  res.type('html').send(page('Payment', fallback));
}

// PayPal redirects the browser here. This route has no bearer token.
router.get('/paypal/return', async (req, res) => {
  const orderId = typeof req.query.token === 'string' ? req.query.token : '';
  const payment = orderId ? await Payment.findOne({ paypalOrderId: orderId }) : null;
  const next = appReturnFrom(req, payment);
  if (!payment) {
    if (next) {
      finishPayment(res, next, 'failed', 'That payment was not found.');
      return;
    }
    res.status(404).type('html').send(page('Payment', 'That payment was not found.'));
    return;
  }
  try {
    const paid = await captureOrder(orderId);
    payment.status = paid ? 'paid' : 'failed';
    await payment.save();
    finishPayment(
      res,
      next,
      paid ? 'paid' : 'failed',
      paid
        ? 'Payment received. You can return to the app.'
        : 'PayPal did not complete this payment. You can return to the app and try again.',
    );
  } catch (_error) {
    if (next) {
      finishPayment(res, next, 'failed', 'PayPal could not finish this payment.');
      return;
    }
    res.status(502).type('html').send(page('Payment', 'PayPal could not finish this payment.'));
  }
});

router.get('/paypal/cancel', async (req, res) => {
  const orderId = typeof req.query.token === 'string' ? req.query.token : '';
  const payment = orderId ? await Payment.findOne({ paypalOrderId: orderId }) : null;
  const next = appReturnFrom(req, payment);
  finishPayment(res, next, 'cancelled', 'Payment was cancelled. The fee is still pending.');
});

router.get('/', requireUser, async (req, res) => {
  let query = {};
  if (req.user.role === 'patient') {
    query = { patient: req.user._id };
  } else if (req.user.role !== 'admin') {
    res.json({ payments: [] });
    return;
  }
  const rows = await Payment.find(query).sort({ createdAt: -1 }).limit(50);
  res.json({ payments: rows.map(paymentJson) });
});

router.post('/:id/checkout', requireUser, async (req, res) => {
  if (req.user.role !== 'patient') {
    res.status(403).json({ message: 'Only a patient can pay a fee.' });
    return;
  }
  if (!/^[a-f0-9]{24}$/i.test(req.params.id)) {
    res.status(404).json({ message: 'That payment was not found.' });
    return;
  }
  const payment = await Payment.findOne({ _id: req.params.id, patient: req.user._id });
  if (!payment) {
    res.status(404).json({ message: 'That payment was not found.' });
    return;
  }
  if (payment.status === 'paid') {
    res.status(409).json({ message: 'That fee is already paid.' });
    return;
  }
  if (!(payment.amount > 0)) {
    res.status(400).json({ message: 'That fee cannot be paid.' });
    return;
  }
  try {
    const order = await createOrder(payment, req.body?.returnUrl);
    payment.paypalOrderId = order.orderId;
    payment.provider = 'paypal_sandbox';
    payment.status = 'pending';
    payment.appReturnUrl = safeAppUrl(req.body?.returnUrl);
    await payment.save();
    res.json({ approveUrl: order.approveUrl, payment: paymentJson(payment) });
  } catch (error) {
    const status = error.status || 502;
    res.status(status).json({ message: error.message || 'PayPal could not start the payment.' });
  }
});

module.exports = router;
