import db from './db.js';
import express from 'express';

const app = express();
const port = process.env.PORT;

app.listen(port, (error) => {
  if (error) {
    console.error('Klarte ikke starte server:', error.message);
    process.exit(1);
  }
  console.log(`Server kjører på http://localhost:${port}`);
});