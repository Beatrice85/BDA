<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Créer un compte</title>
    <link rel="stylesheet" href="static/css/style.css">
    <style>
        body {
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100vh;
            background: var(--bg-main);
        }
        .register-card {
            background: white;
            padding: 2.5rem;
            border-radius: 16px;
            box-shadow: var(--shadow-lg);
            width: 100%;
            max-width: 400px;
        }
        .register-header {
            text-align: center;
            margin-bottom: 2rem;
        }
        .register-header h2 {
            margin-bottom: 0.5rem;
            color: var(--text-main);
        }
        .form-group {
            margin-bottom: 1.5rem;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
        }
        .form-group input, .form-group select {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            font-size: 1rem;
            background: white;
        }
        .role-info {
            font-size: 0.8rem;
            color: var(--text-muted);
            margin-top: 0.35rem;
        }
        .btn-register {
            width: 100%;
            padding: 0.75rem;
            background: var(--primary-color);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: opacity 0.2s;
        }
        .btn-register:disabled {
            opacity: 0.7;
            cursor: not-allowed;
        }
        .error-msg {
            color: var(--danger);
            font-size: 0.875rem;
            margin-top: 1rem;
            text-align: center;
            display: none;
        }
        .login-link {
            text-align: center;
            margin-top: 1.5rem;
            font-size: 0.875rem;
            color: var(--text-muted);
        }
        .login-link a {
            color: var(--primary-color);
            text-decoration: none;
            font-weight: 600;
        }
    </style>
</head>
<body>
    <div class="register-card">
        <div class="register-header">
            <div style="width: 48px; height: 48px; background: var(--primary-color); border-radius: 12px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold; font-size: 1.5rem; margin: 0 auto 1rem;">S</div>
            <h2>Créer un compte</h2>
            <p style="color: var(--text-muted);">Rejoignez StockPro pour gérer votre stock</p>
        </div>
        <form id="register-form">
            <div class="form-group">
                <label for="username">Nom d'utilisateur</label>
                <input type="text" id="username" required placeholder="Choisissez un pseudo">
            </div>
            <div class="form-group">
                <label for="password">Mot de passe</label>
                <input type="password" id="password" required placeholder="••••••••">
            </div>
            <div class="form-group">
                <label for="confirm-password">Confirmer le mot de passe</label>
                <input type="password" id="confirm-password" required placeholder="••••••••">
            </div>
            <div class="form-group">
                <label for="role">Rôle</label>
                <select id="role" required>
                    <option value="client">👤 Client — Gestion des stocks (CRUD)</option>
                    <option value="superviseur">🔍 Superviseur — Lecture seule + Audit</option>
                </select>
                <p class="role-info" id="role-desc">Accès complet : ajout, modification et suppression de produits, fournisseurs et approvisionnements.</p>
            </div>
            <button type="submit" class="btn-register" id="register-btn">S'inscrire</button>
            <div id="error-msg" class="error-msg"></div>
        </form>
        <div class="login-link">
            Déjà un compte ? <a href="login.jsp">Connectez-vous</a>
        </div>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        // Update role description dynamically
        const roleDescriptions = {
            'client': 'Accès complet : ajout, modification et suppression de produits, fournisseurs et approvisionnements.',
            'superviseur': 'Lecture seule : consultation des audits, statistiques et tableaux de bord.'
        };
        document.getElementById('role').addEventListener('change', function() {
            document.getElementById('role-desc').innerText = roleDescriptions[this.value];
        });

        document.getElementById('register-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const username = document.getElementById('username').value;
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirm-password').value;
            const role = document.getElementById('role').value;
            const errorMsg = document.getElementById('error-msg');
            const registerBtn = document.getElementById('register-btn');

            if (password !== confirmPassword) {
                errorMsg.innerText = "Les mots de passe ne correspondent pas.";
                errorMsg.style.display = 'block';
                return;
            }

            registerBtn.disabled = true;
            registerBtn.innerText = 'Inscription...';
            errorMsg.style.display = 'none';

            try {
                const response = await fetch(`\${BASE_URL}/register`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ username, password, role })
                });

                if (response.ok) {
                    // Success! Redirect to login
                    alert("Compte créé avec succès ! Veuillez vous connecter.");
                    window.location.href = 'login.jsp';
                } else {
                    const data = await response.json();
                    errorMsg.innerText = data.error || "Une erreur est survenue.";
                    errorMsg.style.display = 'block';
                }
            } catch (error) {
                console.error('Registration error:', error);
                errorMsg.innerText = 'Erreur de connexion au serveur.';
                errorMsg.style.display = 'block';
            } finally {
                registerBtn.disabled = false;
                registerBtn.innerText = "S'inscrire";
            }
        });
    </script>
</body>
</html>
