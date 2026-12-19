const mongoose = require('mongoose');

const STATUSES = ['scheduled', 'live', 'ended'];

// One video visit. channelName is the doctor's room number.
// The picture and voice go directly between the two browsers.
// callOffer, callAnswer, and callCandidates are only the connection notes
// the two browsers exchange. No video vendor account is used.
const consultationSchema = new mongoose.Schema(
  {
    seedKey: { type: String, unique: true, sparse: true },
    appointment: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Appointment',
      required: true,
    },
    patient: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    doctor: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    status: { type: String, required: true, enum: STATUSES },
    channelName: { type: String, required: true, trim: true },
    // The patient is in the waiting room until the doctor lets them in.
    waiting: { type: Boolean, default: false },
    admitted: { type: Boolean, default: false },
    // Increases when the doctor lets the patient in, and when that patient joins again.
    callGeneration: { type: Number, default: 0, min: 0 },
    callOffer: { type: String, default: '', maxlength: 100000 },
    callAnswer: { type: String, default: '', maxlength: 100000 },
    callCandidates: {
      type: [
        {
          role: { type: String, enum: ['doctor', 'patient'], required: true },
          candidate: { type: String, required: true, maxlength: 2000 },
          sdpMid: { type: String, default: '', maxlength: 40 },
          sdpMLineIndex: { type: Number, default: 0 },
        },
      ],
      default: [],
    },
  },
  { collection: 'consultations', timestamps: true },
);

module.exports = mongoose.model('Consultation', consultationSchema);
