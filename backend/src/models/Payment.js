const mongoose = require('mongoose');

const STATUSES = ['pending', 'paid', 'failed'];
const PURPOSES = ['consultation', 'delivery'];

// A consultation fee. A new booking stays pending until PayPal Sandbox captures it.
const paymentSchema = new mongoose.Schema(
  {
    seedKey: { type: String, unique: true, sparse: true },
    patient: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    appointment: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Appointment',
      required: true,
    },
    amount: { type: Number, required: true, min: 0 },
    currency: { type: String, required: true, default: 'HKD' },
    purpose: { type: String, required: true, enum: PURPOSES },
    status: { type: String, required: true, enum: STATUSES },
    provider: { type: String, required: true, default: 'paypal_sandbox' },
    paypalOrderId: { type: String, trim: true, default: '' },
    // Website that should open again after PayPal finishes or cancels.
    appReturnUrl: { type: String, trim: true, default: '' },
  },
  { collection: 'payments', timestamps: true },
);

module.exports = mongoose.model('Payment', paymentSchema);
