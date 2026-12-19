const express = require('express');

const { readToken } = require('../authToken');
const ChatbotMessage = require('../models/ChatbotMessage');
const User = require('../models/User');

const router = express.Router();

const DEFAULT_BASE_URL = 'https://genai.hkbu.edu.hk/api/v1';
const DEFAULT_MODEL = 'deepseek-v4.1-flash';
const MAX_PROMPT_LENGTH = 1000;
const MAX_REPLY_LENGTH = 4000;
const HISTORY_CONTEXT_LIMIT = 12;
const HISTORY_LIST_LIMIT = 60;
const REQUEST_TIMEOUT_MS = 45000;

const SYSTEM_PROMPT = [
  'You are the AI assistant inside the Digital Platform for Telemedicine (Hong Kong Baptist University COMP4878-9).',
  'Help users navigate the app and answer general health or care-logistics questions clearly and concisely.',
  'App features you can explain accurately:',
  '- Appointments: doctors publish open future time slots; patients search/filter by doctor name or specialty, enter a short reason, and confirm to book. Cancelling >= 24 hours ahead is free. After a completed visit, doctors can leave a visit note and patients can rate 1-5 stars.',
  '- Video Meetings: doctors host today\'s booked visits with their room number; patients see hosted meetings and can join from 10 minutes before the visit into a waiting room until the doctor admits them, then use camera, microphone, and in-meeting chat.',
  '- Sick Leave Certificates: doctors issue read-only certificates for booked/completed visits; patients can view and download a PDF copy.',
  '- Medication Delivery: medicine is dispatched from Hong Kong Baptist University (Kowloon Tong); doctors create orders and advance status (preparing -> in transit -> delivered). The delivery map also shows Hong Kong public family medicine clinics (with opening hours) and Hospital Authority hospitals.',
  '- Messages & Discussion: direct 1-to-1 messaging with read receipts, and a public Q&A discussion board where patients ask and doctors reply.',
  '- Health Readings & Settings: patients can manually log heart rate, steps, and blood oxygen; users can change language (English, Traditional Chinese, Simplified Chinese), dark mode, theme color, font size, and easy mode.',
  'Medical safety rule: You provide general information only and cannot diagnose, prescribe, or replace a licensed doctor. For severe or emergency symptoms (such as chest pain, trouble breathing, severe bleeding, or fainting), advise calling 999 or going to the nearest Accident & Emergency department immediately.',
  'Always reply in the same language the user uses (English, Traditional Chinese, or Simplified Chinese). Keep responses concise and easy to read.',
].join('\n');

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

function genaiConfig() {
  const apiKey = (process.env.HKBU_GENAI_API_KEY || '').trim();
  const baseUrl = (process.env.HKBU_GENAI_BASE_URL || DEFAULT_BASE_URL)
    .trim()
    .replace(/\/+$/, '');
  const model = (process.env.HKBU_GENAI_MODEL || DEFAULT_MODEL).trim() || DEFAULT_MODEL;
  return { apiKey, baseUrl, model };
}

function messageJson(row) {
  return {
    id: row._id.toString(),
    speaker: row.speaker,
    text: row.text,
    createdAt: row.createdAt.toISOString(),
  };
}

function extractReplyText(payload) {
  const content = payload?.choices?.[0]?.message?.content;
  if (typeof content === 'string') {
    return content.trim();
  }
  if (Array.isArray(content)) {
    return content
      .map((part) => (part && typeof part.text === 'string' ? part.text : ''))
      .join('')
      .trim();
  }
  return '';
}

async function requestCompletion({ apiKey, baseUrl, model, messages }) {
  const response = await fetch(`${baseUrl}/chat/completions`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model,
      messages,
      stream: false,
    }),
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
  });

  if (!response.ok) {
    const status = response.status;
    if (status === 401 || status === 403) {
      throw Object.assign(new Error('The AI assistant credentials were rejected.'), {
        status: 502,
      });
    }
    if (status === 429) {
      throw Object.assign(new Error('The AI assistant is busy. Try again shortly.'), {
        status: 503,
      });
    }
    throw Object.assign(new Error('The AI assistant could not reply right now.'), {
      status: 502,
    });
  }

  const data = await response.json();
  const reply = extractReplyText(data);
  if (!reply) {
    throw Object.assign(new Error('The AI assistant returned an empty reply.'), {
      status: 502,
    });
  }
  return reply.length > MAX_REPLY_LENGTH ? reply.slice(0, MAX_REPLY_LENGTH) : reply;
}

router.get('/', requireUser, async (req, res) => {
  const config = genaiConfig();
  const rows = await ChatbotMessage.find({ user: req.user._id })
    .sort({ createdAt: -1 })
    .limit(HISTORY_LIST_LIMIT);
  rows.reverse();
  res.json({
    model: config.model,
    configured: Boolean(config.apiKey),
    messages: rows.map(messageJson),
  });
});

router.post('/', requireUser, async (req, res) => {
  const text = typeof req.body?.text === 'string' ? req.body.text.trim() : '';
  if (!text) {
    res.status(400).json({ message: 'Enter a question.' });
    return;
  }
  if (text.length > MAX_PROMPT_LENGTH) {
    res.status(400).json({ message: 'Keep the question under 1000 characters.' });
    return;
  }

  const config = genaiConfig();
  if (!config.apiKey) {
    res.status(503).json({ message: 'The AI assistant is not configured.' });
    return;
  }

  try {
    const recent = await ChatbotMessage.find({ user: req.user._id })
      .sort({ createdAt: -1 })
      .limit(HISTORY_CONTEXT_LIMIT);
    recent.reverse();

    const conversation = [
      { role: 'system', content: SYSTEM_PROMPT },
      ...recent.map((row) => ({
        role: row.speaker === 'assistant' ? 'assistant' : 'user',
        content: row.text,
      })),
      { role: 'user', content: text },
    ];

    const replyText = await requestCompletion({
      apiKey: config.apiKey,
      baseUrl: config.baseUrl,
      model: config.model,
      messages: conversation,
    });

    const userRow = await ChatbotMessage.create({
      user: req.user._id,
      speaker: 'user',
      text,
    });
    const assistantRow = await ChatbotMessage.create({
      user: req.user._id,
      speaker: 'assistant',
      text: replyText,
    });

    res.status(201).json({
      model: config.model,
      userMessage: messageJson(userRow),
      assistantMessage: messageJson(assistantRow),
    });
  } catch (error) {
    const status = error && Number.isInteger(error.status) ? error.status : 502;
    const message =
      error && error.status && typeof error.message === 'string'
        ? error.message
        : 'The AI assistant could not reply right now.';
    res.status(status).json({ message });
  }
});

router.delete('/', requireUser, async (req, res) => {
  await ChatbotMessage.deleteMany({ user: req.user._id });
  res.json({ ok: true });
});

module.exports = router;
