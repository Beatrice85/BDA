-- Schema for bda_stock database

DROP TABLE IF EXISTS approvisionnement CASCADE;
DROP TABLE IF EXISTS audit_approvisionnement CASCADE;
DROP TABLE IF EXISTS utilisateur CASCADE;
DROP TABLE IF EXISTS fournisseur CASCADE;
DROP TABLE IF EXISTS produit CASCADE;

-- Table: utilisateur
CREATE TABLE IF NOT EXISTS utilisateur (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('superviseur', 'client'))
);

-- Table: fournisseur
CREATE TABLE IF NOT EXISTS fournisseur (
    n_frs SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL
);

-- Table: produit
CREATE TABLE IF NOT EXISTS produit (
    n_produit SERIAL PRIMARY KEY,
    design VARCHAR(100) NOT NULL,
    stock INTEGER DEFAULT 0
);

-- Table: approvisionnement
CREATE TABLE IF NOT EXISTS approvisionnement (
    n_appro SERIAL PRIMARY KEY,
    n_frs INTEGER REFERENCES fournisseur(n_frs),
    n_produit INTEGER REFERENCES produit(n_produit),
    qteentree INTEGER NOT NULL CHECK (qteentree > 0)
);

-- Table: audit_approvisionnement
CREATE TABLE IF NOT EXISTS audit_approvisionnement (
    id SERIAL PRIMARY KEY,
    type_action VARCHAR(10) NOT NULL, -- 'INSERT', 'UPDATE', 'DELETE'
    date_mise_a_jour TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    nom_design VARCHAR(100),
    qteentree_ancien INTEGER,
    qteentree_nouv INTEGER,
    utilisateur VARCHAR(50)
);

-- Insert default users
INSERT INTO utilisateur (username, password, role) 
VALUES ('admin', 'admin', 'superviseur'),
       ('user', 'user', 'client')
ON CONFLICT (username) DO NOTHING;
