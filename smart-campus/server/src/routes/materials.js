import express from 'express';
import Material from '../models/Material.js';
import { protect } from '../middleware/auth.js';

const router = express.Router();
router.use(protect);

// Get own + shared materials
router.get('/', async (req, res) => {
  const { course, type } = req.query;
  const filter = { $or: [{ user: req.user.id }, { isShared: true }] };
  if (course) filter.course = course;
  if (type) filter.type = type;
  const items = await Material.find(filter).populate('user', 'name').sort({ createdAt: -1 });
  res.json(items);
});

router.post('/', async (req, res) => {
  try {
    const item = await Material.create({ ...req.body, user: req.user.id });
    res.status(201).json(item);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const item = await Material.findOneAndUpdate(
      { _id: req.params.id, user: req.user.id },
      req.body, { new: true }
    );
    res.json(item);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  await Material.findOneAndDelete({ _id: req.params.id, user: req.user.id });
  res.json({ message: 'Deleted' });
});

export default router;
