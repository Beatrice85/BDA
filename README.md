# Gestion de Stock - Sujet 19

Ce projet est un système de gestion de stock professionnel avec un backend **Python Flask (MVC)**, une base de données **PostgreSQL** (avec triggers) et un frontend **JSP**.

## 🚀 Guide de Démarrage Rapide

### 1. Base de Données (PostgreSQL)
1.  Assurez-vous que PostgreSQL est installé et tourne sur `localhost:5432`.
2.  Créez la base de données :
    ```sql
    CREATE DATABASE bda_stock;
    ```
3.  Exécutez les scripts dans l'ordre :
    -   `database/schema.sql` (Tables)
    -   `database/triggers.sql` (Logique de stock et audit)

> **Note** : Le mot de passe par défaut configuré dans le backend est `devsecops`.

### 2. Backend (Flask)
1.  Allez dans le dossier `backend/`.
2.  Installez les dépendances :
    ```bash
    pip install -r requirements.txt
    ```
3.  Lancez le serveur :
    ```bash
    python run.py
    ```
    *L'API sera disponible sur http://localhost:5000.*

### 3. Frontend (JSP)
1.  Déployez le contenu du dossier `frontend/` sur un serveur **Apache Tomcat**.
2.  Accédez à l'application via `http://localhost:8080/votre_projet/index.jsp`.

---

## 🏗️ Architecture du Projet

-   **`backend/`** : Logique serveur Flask (Modèles, Contrôleurs, Services).
-   **`frontend/`** : Interface utilisateur JSP (WEB-INF/jsp, static/css, static/js).
-   **`database/`** : Scripts SQL pour le schéma et les triggers.

## 🛠️ Triggers Implémentés
-   `trg_update_stock` : Met à jour automatiquement la colonne `stock` de la table `produit` lors de chaque insertion, modification ou suppression dans `approvisionnement`.
-   `trg_audit_approvisionnement` : Enregistre chaque action dans la table `audit_approvisionnement` pour un suivi complet des modifications.
