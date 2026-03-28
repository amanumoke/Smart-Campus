import mongoose from 'mongoose';

const materialSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true },
  course: { type: String, required: true },
  type: { type: String, enum: ['pdf', 'video', 'note', 'link'], default: 'pdf' },
  url: { type: String, required: true },
  size: { type: String, default: '' },
  isShared: { type: Boolean, default: false },
  tags: [String],
}, { timestamps: true });

export default mongoose.model('Material', materialSchema);
