-- schema.sql
-- Database for Renholdsapp.
-- OBS: Filen sletter tabellene først, så alle data forsvinner.
-- Kjøres i databasen renholderapp (velg den i phpMyAdmin før import).

-- Alle tabellene bruker ENGINE=InnoDB. Det er motoren i MySQL som
-- støtter fremmednøkler. Uten den kan WAMP velge MyISAM og gi feil.

-- assignments slettes først fordi den peker på users og rooms.
DROP TABLE IF EXISTS assignments;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS users;

-- Brukere: renholdere og administratorer (innlogging med to roller).
-- Passordet lagres aldri i klartekst, bare som en bcrypt-hash.
-- Personvern: vi lagrer bare navn og e-post (e-posten brukes til innlogging).
-- Vi lagrer bevisst ikke telefonnummer, adresse eller annet,
-- fordi systemet ikke trenger det.
-- active: brukere deaktiveres i stedet for å slettes, slik at gamle
-- tildelinger beholder sin historikk. Serveren skal nekte innlogging
-- hvis active er FALSE.
CREATE TABLE users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('cleaner', 'admin') NOT NULL DEFAULT 'cleaner',
    active        BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- Rom som skal vaskes.
-- cleaning_interval_days sier hvor ofte rommet skal vaskes (f.eks. 5 = 5 dager i uken).
-- Kolonnen er veiledning for administrator når hun lager tildelinger.
-- Systemet lager ikke tildelinger automatisk, siden hver tildeling har en fast dato.
-- CHECK hindrer 0 og negative tall (håndheves i MySQL 8.0.16+ og MariaDB 10.2.1+).
-- Valider også verdien i API-et.
CREATE TABLE rooms (
    id                     INT AUTO_INCREMENT PRIMARY KEY,
    name                   VARCHAR(100) NOT NULL,
    location               VARCHAR(100) NOT NULL,
    cleaning_interval_days INT NOT NULL DEFAULT 5,
    CHECK (cleaning_interval_days > 0)
) ENGINE=InnoDB;

-- Tildelinger: én rad per rom som en renholder skal vaske på en fast dato.
-- user_id er renholderen som skal vaske rommet. Serveren lar bare denne
-- renholderen markere tildelingen som vasket, så user_id er også den som gjorde det.
-- Radene slettes ikke når rommet er vasket, completed_at fylles ut i stedet.
-- Slik blir gamle tildelinger historikk.
-- Status regnes ut med SQL, den lagres ikke:
--   vasket     = completed_at er ikke NULL
--   forsinket  = completed_at er NULL og scheduled_date er før i dag
--   gjenstår   = completed_at er NULL og scheduled_date er i dag eller senere
-- UNIQUE hindrer at samme rom får to tildelinger på samme dato.
-- ON DELETE RESTRICT gjør det tydelig at rom eller brukere med tildelinger
-- ikke kan slettes, slik at historikken beskyttes.
CREATE TABLE assignments (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    room_id        INT NOT NULL,
    user_id        INT NOT NULL,
    scheduled_date DATE NOT NULL,
    completed_at   DATETIME NULL,
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (room_id, scheduled_date),
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------
-- Testdata
-- Alle testbrukerne har passordet: passord123
-- Hashen under må være en ekte bcrypt-hash av passord123.
-- Test innloggingen tidlig. Du kan lage en ny hash i Node med:
--   node -e "import('bcrypt').then(b => b.default.hash('passord123', 10).then(console.log))"
-- (krever at du har kjørt npm install bcrypt)
-- ---------------------------------------------------------------

INSERT INTO users (name, email, password_hash, role, active) VALUES
    ('Adam Admin', 'adam@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'admin', TRUE),
    ('Såpe Simon', 'simon@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'cleaner', TRUE),
    ('Rene Roger', 'roger@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'cleaner', TRUE);

INSERT INTO rooms (name, location, cleaning_interval_days) VALUES
    ('143', 'Bygg A, 1. etasje', 5),
    ('144', 'Bygg A, 1. etasje', 5),
    ('145', 'Bygg A, 1. etasje', 5),
    ('146', 'Bygg A, 1. etasje', 5),
    ('147', 'Bygg A, 1. etasje', 5);

-- Rom 143 gjenstår i dag, 144 er vasket i dag, 145 gjenstår for Roger,
-- 146 er forsinket og 147 ligger frem i tid.
INSERT INTO assignments (room_id, user_id, scheduled_date, completed_at) VALUES
    (1, 2, CURDATE(),                  NULL),
    (2, 2, CURDATE(),                  NOW() - INTERVAL 2 HOUR),
    (3, 3, CURDATE(),                  NULL),
    (4, 3, CURDATE() - INTERVAL 1 DAY, NULL),
    (5, 3, CURDATE() + INTERVAL 2 DAY, NULL);