import express from 'express';
import db from './db.js';

const app = express();
const port = process.env.PORT;

app.get('/api/test', (req, res) => {
    res.json({ melding: 'Server svarer' });
  });

app.listen(port, (error) => {
  if (error) {
    console.error('Klarte ikke starte server:', error.message);
    process.exit(1);
  }
  console.log(`Server kjører på http://localhost:${port}`);
});

//henter liste av oppdrag
app.get('/api/assignments', async (req, res) => {
    try {
      const [rows] = await db.execute('SELECT * FROM assignments ORDER BY room_id');
      res.json(rows);
    } catch (error) {
      console.error(error)
      res.status(500).json({error: 'Noe gikk galt'})
    }
  })