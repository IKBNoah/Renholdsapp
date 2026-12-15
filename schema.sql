-- schema.sql
-- Database for Renholdsappen.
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
-- Systemet trenger ikke mer om renholderne.
CREATE TABLE users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('cleaner', 'admin') NOT NULL DEFAULT 'cleaner'
) ENGINE=InnoDB;

-- Rom som skal vaskes.
-- cleaning_interval_days sier hvor ofte rommet skal vaskes (1 = hver dag, 7 = hver uke).
CREATE TABLE rooms (
    id                     INT AUTO_INCREMENT PRIMARY KEY,
    name                   VARCHAR(100) NOT NULL,
    location               VARCHAR(100) NOT NULL,
    cleaning_interval_days INT NOT NULL DEFAULT 7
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
CREATE TABLE assignments (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    room_id        INT NOT NULL,
    user_id        INT NOT NULL,
    scheduled_date DATE NOT NULL,
    completed_at   DATETIME NULL,
    UNIQUE (room_id, scheduled_date),
    FOREIGN KEY (room_id) REFERENCES rooms(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------
-- Testdata
-- Alle testbrukerne har passordet: passord123
-- ---------------------------------------------------------------

INSERT INTO users (name, email, password_hash, role) VALUES
    ('Adam Admin', 'adam@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'admin'),
    ('Såpe-Simon', 'simon@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'cleaner'),
    ('Rene-Roger', 'roger@skole.no',
     '$2b$10$HOHp8PNZ586Vs0aunlI7pOcherKP2/tvxtmI7wVrClMsz3SeFhpD2', 'cleaner');

INSERT INTO rooms (name, location, cleaning_interval_days) VALUES
    ('143', 'Bygg A, 1. etasje', 1),
    ('144', 'Bygg A, 1. etasje', 1),
    ('145', 'Bygg A, 1. etasje', 1),
    ('146', 'Bygg A, 1. etasje', 7),
    ('147', 'Bygg A, 1. etasje', 7);

-- Rom 143 gjenstår i dag, 144 er vasket i dag, 145 gjenstår for Roger,
-- 146 er forsinket og 147 ligger frem i tid.
INSERT INTO assignments (room_id, user_id, scheduled_date, completed_at) VALUES
    (1, 2, CURDATE(),                  NULL),
    (2, 2, CURDATE(),                  NOW() - INTERVAL 2 HOUR),
    (3, 3, CURDATE(),                  NULL),
    (4, 3, CURDATE() - INTERVAL 1 DAY, NULL),
    (5, 3, CURDATE() + INTERVAL 2 DAY, NULL);