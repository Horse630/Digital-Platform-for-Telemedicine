const mongoose = require('mongoose');

const SPEAKERS = ['user', 'assistant'];

// One line in a chatbot transcript backed by the HKBU GenAI API.
const chatbotMessageSchema = new mongoose.Schema(
  {
    seedKey: { type: String, unique: true, sparse: true },
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    speaker: { type: String, required: true, enum: SPEAKERS },
    text: { type: String, required: true, trim: true, maxlength: 4000 },
  },
  { collection: 'chatbot_messages', timestamps: true },
);

chatbotMessageSchema.index({ user: 1, createdAt: 1 });

module.exports = mongoose.model('ChatbotMessage', chatbotMessageSchema);
