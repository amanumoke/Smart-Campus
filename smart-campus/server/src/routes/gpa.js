import express from 'express';
import Grade, { GRADE_POINTS } from '../models/Grade.js';
import { protect } from '../middleware/auth.js';

const router = express.Router();
router.use(protect);

router.get('/', async (req, res) => {
  const grades = await Grade.find({ user: req.user.id }).sort({ year: -1, semester: 1 });
  res.json(grades);
});

router.get('/summary', async (req, res) => {
  const grades = await Grade.find({ user: req.user.id });
  if (!grades.length) return res.json({ gpa: 0, totalCredits: 0, grades: [] });

  const totalPoints = grades.reduce((sum, g) => sum + g.gradePoint * g.creditHours, 0);
  const totalCredits = grades.reduce((sum, g) => sum + g.creditHours, 0);
  const gpa = totalCredits ? (totalPoints / totalCredits).toFixed(2) : 0;

  // Group by semester
  const bySemester = grades.reduce((acc, g) => {
    const key = `${g.semester} ${g.year}`;
    if (!acc[key]) acc[key] = [];
    acc[key].push(g);
    return acc;
  }, {});

  res.json({ gpa: parseFloat(gpa), totalCredits, bySemester });
});

router.post('/', async (req, res) => {
  try {
    const { grade } = req.body;
    const gradePoint = GRADE_POINTS[grade] ?? 0;
    const item = await Grade.create({ ...req.body, gradePoint, user: req.user.id });
    res.status(201).json(item);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    if (req.body.grade) req.body.gradePoint = GRADE_POINTS[req.body.grade] ?? 0;
    const item = await Grade.findOneAndUpdate(
      { _id: req.params.id, user: req.user.id },
      req.body, { new: true }
    );
    res.json(item);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  await Grade.findOneAndDelete({ _id: req.params.id, user: req.user.id });
  res.json({ message: 'Deleted' });
});

export default router;
