const express = require('express');
const mongoose = require('mongoose');

const { readToken } = require('../authToken');
const Appointment = require('../models/Appointment');
const ChatbotMessage = require('../models/ChatbotMessage');
const Consultation = require('../models/Consultation');
const Delivery = require('../models/Delivery');
const Discussion = require('../models/Discussion');
const DiscussionComment = require('../models/DiscussionComment');
const HealthReading = require('../models/HealthReading');
const Payment = require('../models/Payment');
const SickLeaveCertificate = require('../models/SickLeaveCertificate');
const User = require('../models/User');

const router = express.Router();

const EMAIL_PATTERN = /^\S+@\S+\.\S+$/;
const ROOM_PATTERN = /^[A-Za-z0-9-]{4,12}$/;
const HEALTH_UNITS = {
  heart_rate: 'bpm',
  steps: 'steps',
  blood_oxygen: '%',
};

const COLLECTION_META = [
  {
    key: 'appointments',
    model: Appointment,
    readOnly: false,
    statuses: ['available', 'scheduled', 'completed', 'cancelled'],
  },
  {
    key: 'users',
    model: User,
    readOnly: false,
    statuses: ['admin', 'doctor', 'patient'],
  },
  {
    key: 'consultations',
    model: Consultation,
    readOnly: false,
    statuses: ['scheduled', 'live', 'ended'],
  },
  {
    key: 'deliveries',
    model: Delivery,
    readOnly: false,
    statuses: ['preparing', 'in_transit', 'delivered'],
  },
  {
    key: 'payments',
    model: Payment,
    readOnly: false,
    statuses: ['pending', 'paid', 'failed'],
  },
  {
    key: 'discussions',
    model: Discussion,
    readOnly: false,
    statuses: ['open', 'answered'],
  },
  {
    key: 'discussion_comments',
    model: DiscussionComment,
    readOnly: false,
    statuses: [],
  },
  {
    key: 'sick_leave_certificates',
    model: SickLeaveCertificate,
    readOnly: true,
    statuses: [],
  },
  {
    key: 'health_readings',
    model: HealthReading,
    readOnly: false,
    statuses: ['heart_rate', 'steps', 'blood_oxygen'],
  },
  {
    key: 'chatbot_messages',
    model: ChatbotMessage,
    readOnly: false,
    statuses: ['user', 'assistant'],
  },
];

const META_BY_KEY = new Map(COLLECTION_META.map((item) => [item.key, item]));

async function requireAdmin(req, res, next) {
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
    if (user.role !== 'admin') {
      res.status(403).json({ message: 'Only an admin can access this page.' });
      return;
    }
    req.user = user;
    next();
  } catch (_error) {
    res.status(401).json({ message: 'Sign in again.' });
  }
}

function personName(user) {
  if (!user) {
    return '';
  }
  return user.fullName || user.username || '';
}

function serializeRecord(key, doc) {
  const id = doc._id.toString();
  const createdAt = doc.createdAt ? doc.createdAt.toISOString() : '';

  switch (key) {
    case 'appointments':
      return {
        id,
        title: `${personName(doc.doctor) || 'Doctor'}${doc.patient ? ` · ${personName(doc.patient)}` : ''}`,
        subtitle: doc.reason || 'Open slot',
        status: doc.status,
        createdAt,
        fields: {
          status: doc.status,
          scheduledAt: doc.scheduledAt ? doc.scheduledAt.toISOString() : '',
          doctorName: personName(doc.doctor),
          patientName: personName(doc.patient),
          reason: doc.reason || '',
          visitNote: doc.visitNote || '',
          patientRating: doc.patientRating ?? null,
        },
      };
    case 'users':
      return {
        id,
        title: `${doc.username} (${doc.fullName})`,
        subtitle: doc.email,
        status: doc.role,
        createdAt,
        fields: {
          username: doc.username,
          fullName: doc.fullName,
          email: doc.email,
          role: doc.role,
          description: doc.description || '',
          specialties: Array.isArray(doc.specialties) ? doc.specialties : [],
          specialty: doc.specialty || '',
          licenseNumber: doc.licenseNumber || '',
          meetingRoomCode: doc.meetingRoomCode || '',
          deliveryAddress: doc.deliveryAddress || '',
          allergies: Array.isArray(doc.allergies) ? doc.allergies : [],
        },
      };
    case 'consultations':
      return {
        id,
        title: `${personName(doc.doctor) || 'Doctor'} · ${personName(doc.patient) || 'Patient'}`,
        subtitle: `Room ${doc.channelName || '-'}`,
        status: doc.status,
        createdAt,
        fields: {
          status: doc.status,
          channelName: doc.channelName || '',
          waiting: Boolean(doc.waiting),
          admitted: Boolean(doc.admitted),
          doctorName: personName(doc.doctor),
          patientName: personName(doc.patient),
          appointmentId: doc.appointment ? doc.appointment.toString() : '',
        },
      };
    case 'deliveries':
      return {
        id,
        title: `${doc.medicationName} × ${doc.quantity}`,
        subtitle: `${personName(doc.patient) || 'Patient'} · ${doc.destination}`,
        status: doc.status,
        createdAt,
        fields: {
          status: doc.status,
          medicationName: doc.medicationName,
          quantity: doc.quantity,
          destination: doc.destination,
          patientName: personName(doc.patient),
          appointmentId: doc.appointment ? doc.appointment.toString() : '',
        },
      };
    case 'payments':
      return {
        id,
        title: `${doc.currency} ${doc.amount} · ${doc.purpose}`,
        subtitle: `${personName(doc.patient) || 'Patient'} · ${doc.provider}`,
        status: doc.status,
        createdAt,
        fields: {
          status: doc.status,
          amount: doc.amount,
          currency: doc.currency,
          purpose: doc.purpose,
          provider: doc.provider,
          patientName: personName(doc.patient),
          appointmentId: doc.appointment ? doc.appointment.toString() : '',
        },
      };
    case 'discussions':
      return {
        id,
        title: doc.title,
        subtitle: `${personName(doc.patient) || 'Patient'}`,
        status: doc.status,
        createdAt,
        fields: {
          status: doc.status,
          title: doc.title,
          body: doc.body,
          patientName: personName(doc.patient),
          doctorName: personName(doc.doctor),
        },
      };
    case 'discussion_comments':
      return {
        id,
        title: personName(doc.author) || 'Doctor',
        subtitle: doc.body,
        status: doc.seenByPatient ? 'seen' : 'unread',
        createdAt,
        fields: {
          authorName: personName(doc.author),
          discussionTitle: doc.discussion && doc.discussion.title ? doc.discussion.title : '',
          body: doc.body,
          seenByPatient: Boolean(doc.seenByPatient),
          likeCount: Array.isArray(doc.likes) ? doc.likes.length : 0,
        },
      };
    case 'sick_leave_certificates':
      return {
        id,
        title: `${doc.certificateNumber} · ${personName(doc.patient) || 'Patient'}`,
        subtitle: `${personName(doc.doctor) || 'Doctor'} · ${doc.dayCount} day(s)`,
        status: 'read_only',
        createdAt,
        fields: {
          certificateNumber: doc.certificateNumber,
          patientName: personName(doc.patient),
          doctorName: personName(doc.doctor),
          validFrom: doc.validFrom ? doc.validFrom.toISOString() : '',
          validTo: doc.validTo ? doc.validTo.toISOString() : '',
          dayCount: doc.dayCount,
          patientAddress: doc.patientAddress || '',
          unfitFor: doc.unfitFor || '',
          summary: doc.summary || '',
          signature: doc.signature || '',
          issuedOn: doc.issuedOn ? doc.issuedOn.toISOString() : '',
        },
      };
    case 'health_readings':
      return {
        id,
        title: `${doc.metric}: ${doc.value} ${doc.unit}`,
        subtitle: personName(doc.patient) || 'Patient',
        status: doc.metric,
        createdAt: doc.recordedAt ? doc.recordedAt.toISOString() : createdAt,
        fields: {
          metric: doc.metric,
          value: doc.value,
          unit: doc.unit,
          patientName: personName(doc.patient),
          recordedAt: doc.recordedAt ? doc.recordedAt.toISOString() : '',
        },
      };
    case 'chatbot_messages':
      return {
        id,
        title: `${personName(doc.user) || 'User'} (${doc.speaker})`,
        subtitle: doc.text,
        status: doc.speaker,
        createdAt,
        fields: {
          speaker: doc.speaker,
          userName: personName(doc.user),
          text: doc.text,
        },
      };
    default:
      return { id, title: id, subtitle: '', status: '', createdAt, fields: {} };
  }
}

async function fetchCollectionDocs(key) {
  switch (key) {
    case 'appointments':
      return Appointment.find()
        .populate('doctor', 'fullName username')
        .populate('patient', 'fullName username')
        .sort({ scheduledAt: -1 })
        .limit(200);
    case 'users':
      return User.find().sort({ createdAt: -1 }).limit(200);
    case 'consultations':
      return Consultation.find()
        .populate('doctor', 'fullName username')
        .populate('patient', 'fullName username')
        .sort({ updatedAt: -1 })
        .limit(200);
    case 'deliveries':
      return Delivery.find()
        .populate('patient', 'fullName username')
        .sort({ createdAt: -1 })
        .limit(200);
    case 'payments':
      return Payment.find()
        .populate('patient', 'fullName username')
        .sort({ createdAt: -1 })
        .limit(200);
    case 'discussions':
      return Discussion.find()
        .populate('patient', 'fullName username')
        .populate('doctor', 'fullName username')
        .sort({ createdAt: -1 })
        .limit(200);
    case 'discussion_comments':
      return DiscussionComment.find()
        .populate('author', 'fullName username')
        .populate('discussion', 'title')
        .sort({ createdAt: -1 })
        .limit(200);
    case 'sick_leave_certificates':
      return SickLeaveCertificate.find()
        .populate('patient', 'fullName username')
        .populate('doctor', 'fullName username')
        .sort({ issuedOn: -1 })
        .limit(200);
    case 'health_readings':
      return HealthReading.find()
        .populate('patient', 'fullName username')
        .sort({ recordedAt: -1 })
        .limit(200);
    case 'chatbot_messages':
      return ChatbotMessage.find()
        .populate('user', 'fullName username')
        .sort({ createdAt: -1 })
        .limit(200);
    default:
      return [];
  }
}

async function fetchOneDoc(key, id) {
  if (!mongoose.Types.ObjectId.isValid(id)) {
    return null;
  }
  switch (key) {
    case 'appointments':
      return Appointment.findById(id)
        .populate('doctor', 'fullName username')
        .populate('patient', 'fullName username');
    case 'users':
      return User.findById(id);
    case 'consultations':
      return Consultation.findById(id)
        .populate('doctor', 'fullName username')
        .populate('patient', 'fullName username');
    case 'deliveries':
      return Delivery.findById(id).populate('patient', 'fullName username');
    case 'payments':
      return Payment.findById(id).populate('patient', 'fullName username');
    case 'discussions':
      return Discussion.findById(id)
        .populate('patient', 'fullName username')
        .populate('doctor', 'fullName username');
    case 'discussion_comments':
      return DiscussionComment.findById(id)
        .populate('author', 'fullName username')
        .populate('discussion', 'title');
    case 'sick_leave_certificates':
      return SickLeaveCertificate.findById(id)
        .populate('patient', 'fullName username')
        .populate('doctor', 'fullName username');
    case 'health_readings':
      return HealthReading.findById(id).populate('patient', 'fullName username');
    case 'chatbot_messages':
      return ChatbotMessage.findById(id).populate('user', 'fullName username');
    default:
      return null;
  }
}

function matchesSearch(record, query) {
  if (!query) {
    return true;
  }
  const needle = query.toLowerCase();
  if (
    record.id.toLowerCase().includes(needle) ||
    record.title.toLowerCase().includes(needle) ||
    record.subtitle.toLowerCase().includes(needle) ||
    record.status.toLowerCase().includes(needle)
  ) {
    return true;
  }
  for (const value of Object.values(record.fields || {})) {
    if (value !== null && value !== undefined && String(value).toLowerCase().includes(needle)) {
      return true;
    }
  }
  return false;
}

router.get('/overview', requireAdmin, async (_req, res) => {
  const counts = await Promise.all(
    COLLECTION_META.map(async (item) => ({
      key: item.key,
      count: await item.model.countDocuments(),
      readOnly: item.readOnly,
      statuses: item.statuses,
    })),
  );
  res.json({ collections: counts });
});

router.get('/:collection', requireAdmin, async (req, res) => {
  const meta = META_BY_KEY.get(req.params.collection);
  if (!meta) {
    res.status(404).json({ message: 'Collection not found.' });
    return;
  }
  const query = typeof req.query.q === 'string' ? req.query.q.trim() : '';
  const status = typeof req.query.status === 'string' ? req.query.status.trim() : '';
  const docs = await fetchCollectionDocs(meta.key);
  const records = docs
    .map((doc) => serializeRecord(meta.key, doc))
    .filter((record) => (!status || record.status === status) && matchesSearch(record, query));
  res.json({
    collection: meta.key,
    readOnly: meta.readOnly,
    statuses: meta.statuses,
    records,
  });
});

router.patch('/:collection/:id', requireAdmin, async (req, res) => {
  const meta = META_BY_KEY.get(req.params.collection);
  if (!meta) {
    res.status(404).json({ message: 'Collection not found.' });
    return;
  }
  if (meta.readOnly) {
    res.status(403).json({ message: 'Sick leave certificates are read-only.' });
    return;
  }
  if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
    res.status(404).json({ message: 'Record not found.' });
    return;
  }

  const body = req.body && typeof req.body === 'object' ? req.body : {};

  try {
    const updated = await updateRecord(meta.key, req.params.id, body, req.user);
    if (updated.error) {
      res.status(updated.status || 400).json({ message: updated.error });
      return;
    }
    const fresh = await fetchOneDoc(meta.key, req.params.id);
    if (!fresh) {
      res.status(404).json({ message: 'Record not found.' });
      return;
    }
    res.json(serializeRecord(meta.key, fresh));
  } catch (error) {
    if (error && error.code === 11000) {
      res.status(409).json({ message: 'That value is already used.' });
      return;
    }
    res.status(400).json({ message: 'Could not update the record.' });
  }
});

router.delete('/:collection/:id', requireAdmin, async (req, res) => {
  const meta = META_BY_KEY.get(req.params.collection);
  if (!meta) {
    res.status(404).json({ message: 'Collection not found.' });
    return;
  }
  if (meta.readOnly) {
    res.status(403).json({ message: 'Sick leave certificates are read-only.' });
    return;
  }
  if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
    res.status(404).json({ message: 'Record not found.' });
    return;
  }

  if (meta.key === 'users' && req.params.id === req.user._id.toString()) {
    res.status(400).json({ message: 'You cannot delete your own account.' });
    return;
  }

  const doc = await meta.model.findById(req.params.id);
  if (!doc) {
    res.status(404).json({ message: 'Record not found.' });
    return;
  }

  if (meta.key === 'discussions') {
    await DiscussionComment.deleteMany({ discussion: doc._id });
  }

  const parentDiscussionId = meta.key === 'discussion_comments' ? doc.discussion : null;
  await doc.deleteOne();

  if (parentDiscussionId) {
    const remaining = await DiscussionComment.find({ discussion: parentDiscussionId }).sort({
      createdAt: 1,
    });
    if (remaining.length === 0) {
      await Discussion.updateOne(
        { _id: parentDiscussionId },
        { $unset: { doctor: '' }, $set: { status: 'open' } },
      );
    } else {
      await Discussion.updateOne(
        { _id: parentDiscussionId },
        { $set: { status: 'answered', doctor: remaining[0].author } },
      );
    }
  }

  res.json({ ok: true });
});

async function updateRecord(key, id, body, adminUser) {
  switch (key) {
    case 'appointments':
      return updateAppointment(id, body);
    case 'users':
      return updateUser(id, body, adminUser);
    case 'consultations':
      return updateConsultation(id, body);
    case 'deliveries':
      return updateDelivery(id, body);
    case 'payments':
      return updatePayment(id, body);
    case 'discussions':
      return updateDiscussion(id, body);
    case 'discussion_comments':
      return updateDiscussionComment(id, body);
    case 'health_readings':
      return updateHealthReading(id, body);
    case 'chatbot_messages':
      return updateChatbotMessage(id, body);
    default:
      return { status: 404, error: 'Collection not found.' };
  }
}

async function updateAppointment(id, body) {
  const doc = await Appointment.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  const set = {};
  const unset = {};
  const nextStatus =
    typeof body.status === 'string' && body.status.trim() ? body.status.trim() : doc.status;

  if (!['available', 'scheduled', 'completed', 'cancelled'].includes(nextStatus)) {
    return { status: 400, error: 'Choose a valid appointment status.' };
  }

  if (Object.prototype.hasOwnProperty.call(body, 'scheduledAt')) {
    const date = new Date(body.scheduledAt);
    if (Number.isNaN(date.getTime())) {
      return { status: 400, error: 'Enter a valid date and time.' };
    }
    set.scheduledAt = date;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'visitNote')) {
    const note = typeof body.visitNote === 'string' ? body.visitNote.trim() : '';
    if (note.length > 500) {
      return { status: 400, error: 'Keep the visit note under 500 characters.' };
    }
    set.visitNote = note;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'reason')) {
    const reason = typeof body.reason === 'string' ? body.reason.trim() : '';
    if (reason.length > 200) {
      return { status: 400, error: 'Keep the reason under 200 characters.' };
    }
    if (reason) {
      set.reason = reason;
    } else if (nextStatus === 'available' || nextStatus === 'cancelled') {
      unset.reason = '';
    }
  }

  if (nextStatus === 'available') {
    set.status = 'available';
    unset.patient = '';
    unset.reason = '';
    delete set.reason;
  } else if (nextStatus === 'scheduled' || nextStatus === 'completed') {
    if (!doc.patient) {
      return {
        status: 400,
        error: 'An open slot without a patient cannot be marked scheduled or completed.',
      };
    }
    const effectiveReason = set.reason !== undefined ? set.reason : doc.reason;
    if (!effectiveReason || !effectiveReason.trim()) {
      return { status: 400, error: 'Enter a short reason for the visit.' };
    }
    set.status = nextStatus;
  } else {
    set.status = nextStatus;
  }

  const update = { $set: set };
  if (Object.keys(unset).length > 0) {
    update.$unset = unset;
  }
  await Appointment.updateOne({ _id: doc._id }, update);
  return { ok: true };
}

async function updateUser(id, body, adminUser) {
  const doc = await User.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }

  if (Object.prototype.hasOwnProperty.call(body, 'fullName')) {
    const fullName = typeof body.fullName === 'string' ? body.fullName.trim() : '';
    if (!fullName || fullName.length > 80) {
      return { status: 400, error: 'Enter a name under 80 characters.' };
    }
    doc.fullName = fullName;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'email')) {
    const email = typeof body.email === 'string' ? body.email.trim().toLowerCase() : '';
    if (!EMAIL_PATTERN.test(email)) {
      return { status: 400, error: 'Enter a valid email.' };
    }
    doc.email = email;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'role')) {
    const role = typeof body.role === 'string' ? body.role.trim() : '';
    if (!User.ROLES.includes(role)) {
      return { status: 400, error: 'Choose a valid role.' };
    }
    if (doc._id.equals(adminUser._id) && role !== 'admin') {
      return { status: 400, error: 'You cannot remove your own admin role.' };
    }
    doc.role = role;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'description')) {
    const description = typeof body.description === 'string' ? body.description.trim() : '';
    if (description.length > 280) {
      return { status: 400, error: 'Keep the description under 280 characters.' };
    }
    doc.description = description;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'specialties')) {
    if (!Array.isArray(body.specialties)) {
      return { status: 400, error: 'Choose doctor types from the list.' };
    }
    const chosen = [];
    for (const item of body.specialties) {
      if (!User.DOCTOR_TYPES.includes(item)) {
        return { status: 400, error: 'Choose doctor types from the list.' };
      }
      if (!chosen.includes(item)) {
        chosen.push(item);
      }
    }
    doc.specialties = chosen;
    doc.specialty = chosen.join(', ');
  }

  if (Object.prototype.hasOwnProperty.call(body, 'licenseNumber')) {
    const license = typeof body.licenseNumber === 'string' ? body.licenseNumber.trim() : '';
    if (license.length > 80) {
      return { status: 400, error: 'Keep the license number under 80 characters.' };
    }
    doc.licenseNumber = license;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'meetingRoomCode')) {
    const code = typeof body.meetingRoomCode === 'string' ? body.meetingRoomCode.trim() : '';
    if (code && !ROOM_PATTERN.test(code)) {
      return { status: 400, error: 'Use 4 to 12 letters or numbers for the room number.' };
    }
    doc.meetingRoomCode = code;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'deliveryAddress')) {
    const address = typeof body.deliveryAddress === 'string' ? body.deliveryAddress.trim() : '';
    if (address.length > 200) {
      return { status: 400, error: 'Keep the delivery address under 200 characters.' };
    }
    doc.deliveryAddress = address;
  }

  if (Object.prototype.hasOwnProperty.call(body, 'newPassword')) {
    const password = typeof body.newPassword === 'string' ? body.newPassword : '';
    if (password.length > 0) {
      if (password.length < 8) {
        return { status: 400, error: 'Use at least 8 characters.' };
      }
      doc.passwordHash = await User.hashPassword(password);
    }
  }

  await doc.save();
  return { ok: true };
}

async function updateConsultation(id, body) {
  const doc = await Consultation.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'status')) {
    if (!['scheduled', 'live', 'ended'].includes(body.status)) {
      return { status: 400, error: 'Choose a valid consultation status.' };
    }
    doc.status = body.status;
    if (body.status === 'ended') {
      doc.waiting = false;
      doc.callOffer = '';
      doc.callAnswer = '';
      doc.callCandidates = [];
    }
  }
  if (Object.prototype.hasOwnProperty.call(body, 'channelName')) {
    const channel = typeof body.channelName === 'string' ? body.channelName.trim() : '';
    if (!channel || channel.length > 40) {
      return { status: 400, error: 'Enter a valid room number.' };
    }
    doc.channelName = channel;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'waiting')) {
    doc.waiting = Boolean(body.waiting);
  }
  if (Object.prototype.hasOwnProperty.call(body, 'admitted')) {
    doc.admitted = Boolean(body.admitted);
  }
  await doc.save();
  return { ok: true };
}

async function updateDelivery(id, body) {
  const doc = await Delivery.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'status')) {
    if (!['preparing', 'in_transit', 'delivered'].includes(body.status)) {
      return { status: 400, error: 'Choose a valid delivery status.' };
    }
    doc.status = body.status;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'medicationName')) {
    const name = typeof body.medicationName === 'string' ? body.medicationName.trim() : '';
    if (!name || name.length > 80) {
      return { status: 400, error: 'Enter the medicine name.' };
    }
    doc.medicationName = name;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'quantity')) {
    const quantity = Number(body.quantity);
    if (!Number.isInteger(quantity) || quantity < 1) {
      return { status: 400, error: 'Enter a valid quantity.' };
    }
    doc.quantity = quantity;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'destination')) {
    const destination = typeof body.destination === 'string' ? body.destination.trim() : '';
    if (!destination || destination.length > 200) {
      return { status: 400, error: 'Enter a destination under 200 characters.' };
    }
    doc.destination = destination;
  }
  await doc.save();
  return { ok: true };
}

async function updatePayment(id, body) {
  const doc = await Payment.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'status')) {
    if (!['pending', 'paid', 'failed'].includes(body.status)) {
      return { status: 400, error: 'Choose a valid payment status.' };
    }
    doc.status = body.status;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'purpose')) {
    if (!['consultation', 'delivery'].includes(body.purpose)) {
      return { status: 400, error: 'Choose a valid payment purpose.' };
    }
    doc.purpose = body.purpose;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'amount')) {
    const amount = Number(body.amount);
    if (!Number.isFinite(amount) || amount < 0) {
      return { status: 400, error: 'Enter a valid amount.' };
    }
    doc.amount = amount;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'provider')) {
    const provider = typeof body.provider === 'string' ? body.provider.trim() : '';
    if (!provider || provider.length > 60) {
      return { status: 400, error: 'Enter a valid provider.' };
    }
    doc.provider = provider;
  }
  await doc.save();
  return { ok: true };
}

async function updateDiscussion(id, body) {
  const doc = await Discussion.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'status')) {
    if (!['open', 'answered'].includes(body.status)) {
      return { status: 400, error: 'Choose a valid discussion status.' };
    }
    doc.status = body.status;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'title')) {
    const title = typeof body.title === 'string' ? body.title.trim() : '';
    if (!title || title.length > 120) {
      return { status: 400, error: 'Keep the title under 120 characters.' };
    }
    doc.title = title;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'body')) {
    const text = typeof body.body === 'string' ? body.body.trim() : '';
    if (!text || text.length > 1000) {
      return { status: 400, error: 'Keep the question under 1000 characters.' };
    }
    doc.body = text;
  }
  await doc.save();
  return { ok: true };
}

async function updateDiscussionComment(id, body) {
  const doc = await DiscussionComment.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'body')) {
    const text = typeof body.body === 'string' ? body.body.trim() : '';
    if (!text || text.length > 1000) {
      return { status: 400, error: 'Keep the reply under 1000 characters.' };
    }
    doc.body = text;
  }
  if (Object.prototype.hasOwnProperty.call(body, 'seenByPatient')) {
    doc.seenByPatient = Boolean(body.seenByPatient);
  }
  await doc.save();
  return { ok: true };
}

async function updateHealthReading(id, body) {
  const doc = await HealthReading.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'metric')) {
    if (!HEALTH_UNITS[body.metric]) {
      return { status: 400, error: 'Choose a valid metric.' };
    }
    doc.metric = body.metric;
    doc.unit = HEALTH_UNITS[body.metric];
  }
  if (Object.prototype.hasOwnProperty.call(body, 'value')) {
    const value = Number(body.value);
    if (!Number.isFinite(value) || value < 0 || value > 100000) {
      return { status: 400, error: 'Enter a valid reading value.' };
    }
    doc.value = value;
  }
  await doc.save();
  return { ok: true };
}

async function updateChatbotMessage(id, body) {
  const doc = await ChatbotMessage.findById(id);
  if (!doc) {
    return { status: 404, error: 'Record not found.' };
  }
  if (Object.prototype.hasOwnProperty.call(body, 'text')) {
    const text = typeof body.text === 'string' ? body.text.trim() : '';
    if (!text || text.length > 4000) {
      return { status: 400, error: 'Enter a valid message.' };
    }
    doc.text = text;
  }
  await doc.save();
  return { ok: true };
}

module.exports = router;
