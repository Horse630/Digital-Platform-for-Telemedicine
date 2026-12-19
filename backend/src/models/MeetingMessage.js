const mongoose = require('mongoose');

// A text line typed inside one live meeting. This is not the Messages tab.
const meetingMessageSchema = new mongoose.Schema(
  {
    consultation: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Consultation',
      required: true,
    },
    sender: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    text: { type: String, required: true, trim: true, maxlength: 500 },
  },
  { collection: 'meeting_messages', timestamps: true },
);

meetingMessageSchema.index({ consultation: 1, createdAt: 1 });

module.exports = mongoose.model('MeetingMessage', meetingMessageSchema);
