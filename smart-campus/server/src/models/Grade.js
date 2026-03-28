import mongoose from 'mongoose';

const gradeSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  course: { type: String, required: true },
  creditHours: { type: Number, required: true },
  grade: { type: String, required: true }, // A, B+, B, C+, C, D, F
  gradePoint: { type: Number, required: true },
  semester: { type: String, required: true },
  year: { type: Number, required: true },
}, { timestamps: true });

// Grade point map
export const GRADE_POINTS = { 'A': 4.0, 'A-': 3.7, 'B+': 3.3, 'B': 3.0, 'B-': 2.7, 'C+': 2.3, 'C': 2.0, 'C-': 1.7, 'D': 1.0, 'F': 0.0 };

export default mongoose.model('Grade', gradeSchema);
