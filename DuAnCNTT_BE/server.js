const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const vocabularyRoutes = require('./routers/vocabularyRoutes');
const grammarRoutes = require('./routers/grammarRoutes');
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
app.use('/api/grammar', grammarRoutes);

const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
