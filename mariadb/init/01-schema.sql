CREATE TABLE IF NOT EXISTS clients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(120) NOT NULL,
  secteur VARCHAR(120) NOT NULL,
  date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO clients (nom, secteur) VALUES
  ('M1 Industrie', 'Production'),
  ('NeoFactory', 'Maintenance'),
  ('SecuBuild', 'BTP');

