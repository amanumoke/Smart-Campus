import express from 'express';
import OpenAI from 'openai';
import { protect } from '../middleware/auth.js';

const router = express.Router();
router.use(protect);

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

const SYSTEM_PROMPT = `You are Smart Campus Assistant, an AI academic tutor for university students in Ethiopia.
You help with:
- Explaining academic topics (Computer Science, Math, Physics, etc.)
- Answering study questions
- Generating quiz questions
- Summarizing topics
- Assignment guidance
- Schedule and deadline queries

Be concise, friendly, and educational. Use simple language. When generating quizzes, format them clearly with numbered questions and options A-D.`;

// POST /api/ai/chat
router.post('/chat', async (req, res) => {
  try {
    const { messages } = req.body; // array of { role, content }
    if (!messages?.length) return res.status(400).json({ message: 'Messages required' });

    const completion = await openai.chat.completions.create({
      model: 'gpt-3.5-turbo',
      messages: [{ role: 'system', content: SYSTEM_PROMPT }, ...messages],
      max_tokens: 800,
      temperature: 0.7,
    });

    res.json({ reply: completion.choices[0].message.content });
  } catch (err) {
    // Fallback if no API key
    if (err.code === 'invalid_api_key' || !process.env.OPENAI_API_KEY) {
      return res.json({ reply: "⚠️ AI is not configured yet. Add your OPENAI_API_KEY to the .env file to enable the AI assistant." });
    }
    res.status(500).json({ message: err.message });
  }
});

// POST /api/ai/quiz  — generate quiz for a topic
router.post('/quiz', async (req, res) => {
  try {
    const { topic, count = 5 } = req.body;
    const prompt = `Generate ${count} multiple choice quiz questions about "${topic}". Format each as:
Q1. [question]
A) option  B) option  C) option  D) option
Answer: [letter]

Keep it university level.`;

    const completion = await openai.chat.completions.create({
      model: 'gpt-3.5-turbo',
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 1000,
    });

    res.json({ quiz: completion.choices[0].message.content });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST /api/ai/summarize
router.post('/summarize', async (req, res) => {
  try {
    const { text } = req.body;
    const completion = await openai.chat.completions.create({
      model: 'gpt-3.5-turbo',
      messages: [{ role: 'user', content: `Summarize this for a university student in clear bullet points:\n\n${text}` }],
      max_tokens: 500,
    });
    res.json({ summary: completion.choices[0].message.content });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

export default router;
