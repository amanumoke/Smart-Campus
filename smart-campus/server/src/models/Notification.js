import mongoose from 'mongoose';

const notificationSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true },
  message: { type: String, required: true },
  type: { type: String, enum: ['exam', 'assignment', 'class', 'general'], default: 'general' },
  isRead: { type: Boolean, default: false },
  scheduledFor: { type: Date },
}, { timestamps: true });

export default mongoose.model('Notification', notificationSchema);
