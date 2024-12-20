const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const vocabularyRoutes = require('./routes/vocabularyRoutes');
const userRoutes = require('./routes/userRoutes');
const grammarRoutes = require('./routes/grammarRoutes');
const courseRoutes = require('./routes/courseRoutes');
const programRoutes = require('./routes/personalizedProgramRoutes');
const lessonRoutes = require('./routes/lessonRoutes');
const listeningRoutes = require('./routes/listeningRoutes');
const speakingRoutes = require('./routes/speakingRoutes');
const conversationRoutes = require('./routes/conversationRoutes');
const readingRoutes = require('./routes/readingRoutes');
const writingRoutes = require('./routes/writingRoutes');
const testRoutes = require('./routes/testRoutes');
const forumRoutes = require('./routes/forumRoutes');
const studyGroupRoutes = require('./routes/studyGroupRoutes');
const chatRoutes = require('./routes/chatRoutes');
const progressRoutes = require('./routes/progressRoutes');
const reminderRoutes = require('./routes/reminderRoutes');
const subscriptionRoutes = require('./routes/subscriptionRoutes');
const paymentRoutes = require('./routes/paymentRoutes');
const flashcardRoutes = require('./routes/flashcardRoutes');
const quizRoutes = require('./routes/quizRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const leaderboardRoutes = require('./routes/leaderboardRoutes');
const settingsRoutes = require('./routes/settingsRoutes');
const feedbackRoutes = require('./routes/feedbackRoutes');
require('dotenv').config();

const app = express();

app.use(cors({
  origin: '*', 
  methods: ['GET', 'POST'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));


app.use(express.json());
app.use(bodyParser.json());
app.use('/api/vocabulary', vocabularyRoutes);
app.use('/api/users', userRoutes);
app.use('/api/grammar', grammarRoutes);
app.use('/api/courses', courseRoutes);
app.use('/api/personalized-program', programRoutes);
app.use('/api/lessons', lessonRoutes);
app.use('/api/listening-exercises', listeningRoutes);
app.use('/api/speaking-exercises', speakingRoutes);
app.use('/api/conversation-simulations', conversationRoutes);
app.use('/api/reading-exercises', readingRoutes);
app.use('/api/writing-exercises', writingRoutes);
app.use('/api/tests', testRoutes);
app.use('/api/forums', forumRoutes);
app.use('/api/study-groups', studyGroupRoutes);
app.use('/api/chats', chatRoutes);
app.use('/api/progress', progressRoutes);
app.use('/api/reminders', reminderRoutes);
app.use('/api/subscriptions', subscriptionRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/flashcards', flashcardRoutes);
app.use('/api/quizzes', quizRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/leaderboard', leaderboardRoutes);
app.use('/api/settings', settingsRoutes);
app.use('/api', feedbackRoutes);
const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
