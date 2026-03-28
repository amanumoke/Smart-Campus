import mongoose from 'mongoose';

const scheduleSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  course: { type: String, required: true },
  day: { type: String, enum: ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'], required: true },
  startTime: { type: String, required: true },
  endTime: { type: String, required: true },
  room: { type: String, default: '' },
  color: { type: String, default: '#2563eb' },
  type: { type: String, enum: ['class', 'exam', 'assignment'], default: 'class' },
  deadline: { type: Date },
  notes: { type: String, default: '' },
}, { timestamps: true });

export default mongoose.model('Schedule', scheduleSchema);
