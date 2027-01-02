import bcrypt from 'bcrypt';
import session from 'express-session';
import express from 'express';
import db from './db.js';

const app = express();
const port = process.env.PORT || 3000;

app.use(express.json());
app.use(express.static('public'));
app.use(session({
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
}));

function requireLogin(req, res, next) {
  if (!req.session.user) {
    return res.status(401).json({ error: 'Du må være logget inn' });
  }
  next();
}

function requireAdmin(req, res, next) {
  if (!req.session.user) {
    return res.status(401).json({ error: 'Du må være logget inn' });
  }
  if (req.session.user.role !== 'admin') {
    return res.status(403).json({ error: 'Du har ikke tilgang' });
  }
  next();
}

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

app.post('/api/rooms', requireAdmin, async (req, res) => {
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

app.post('/api/users', requireAdmin, async (req, res) => {
  try {
    const name = req.body.name;
    const email = req.body.email;
    const password = req.body.password;
    const role = req.body.role || 'cleaner';

    if (!name || !email || !password) {
      return res.status(400).json({ error: 'Navn, e-post og passord må fylles ut' });
    }

    if (role !== 'cleaner' && role !== 'admin') {
      return res.status(400).json({ error: 'Rollen må være cleaner eller admin' });
    }

    const [existing] = await db.execute('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(400).json({ error: 'E-posten er allerede i bruk' });
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const [result] = await db.execute(
      'INSERT INTO users (name, email, password_hash, role) VALUES (?, ?, ?, ?)',
      [name, email, passwordHash, role]
    );

    res.status(201).json({
      id: result.insertId,
      name: name,
      email: email,
      role: role
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Noe gikk galt med databasen' });
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const email = req.body.email;
    const password = req.body.password;

    if (!email || !password) {
      return res.status(400).json({ error: 'E-post og passord må fylles ut' });
    }

    const [rows] = await db.execute('SELECT * FROM users WHERE email = ?', [email]);
    const user = rows[0];

    if (!user) {
      return res.status(401).json({ error: 'Feil e-post eller passord' });
    }

    if (!user.active) {
      return res.status(403).json({ error: 'Brukeren er deaktivert' });
    }

    const passwordOk = await bcrypt.compare(password, user.password_hash);
    if (!passwordOk) {
      return res.status(401).json({ error: 'Feil e-post eller passord' });
    }

    req.session.user = { id: user.id, name: user.name, role: user.role };
    res.json(req.session.user);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Noe gikk galt med databasen' });
  }
});

app.post('/api/logout', (req, res) => {
  req.session.destroy((err) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Kunne ikke logge ut' });
    }
    res.json({ melding: 'Logget ut' });
  });
});

app.get('/api/me', requireLogin, (req, res) => {
  res.json(req.session.user);
});

app.listen(port, (error) => {
  if (error) {
    console.error('Klarte ikke starte server:', error.message);
    process.exit(1);
  }
  console.log(`Server kjører på http://localhost:${port}`);
});