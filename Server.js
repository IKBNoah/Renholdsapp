import express from 'express';
import db from './db.js';

const app = express();
const port = process.env.PORT;

app.use(express.json());
app.use(express.static('public'));

app.get('/api/test', (req, res) => {
    res.json({ melding: 'Server svarer' });
  });

app.get('/api/rooms', async (req, res) => {
    try {
      const [rows] = await db.execute('SELECT * FROM rooms ORDER BY name');
      res.json(rows);
    } catch (error) {
      console.error(error);
      res.status(500).json({ error: 'Noe gikk galt med databasen' });
    }
  });

  app.post('/api/rooms', async (req, res) => {
    try {
      const name = req.body.name;
      const location = req.body.location;
  
      if (!name || !location) {
        return res.status(400).json({ error: 'Navn og plassering må fylles ut' });
      }
  
      const [result] = await db.execute(
        'INSERT INTO rooms (name, location) VALUES (?, ?)',
        [name, location]
      );
  
      res.status(201).json({
        id: result.insertId,
        name: name,
        location: location
      });
    } catch (error) {
      console.error(error);
      res.status(500).json({ error: 'Noe gikk galt med databasen' });
    }
  });

app.listen(port, (error) => {
  if (error) {
    console.error('Klarte ikke starte server:', error.message);
    process.exit(1);
  }
  console.log(`Server kjører på http://localhost:${port}`);
});