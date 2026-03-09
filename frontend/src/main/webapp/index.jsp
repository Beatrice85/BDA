<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Dashboard</title>
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Tableau de Bord</h1></div>
            <div class="user-info" id="user-display"></div>
        </header>

        <main class="content-body">
            <section class="welcome">
                <h2>Bonjour <span id="welcome-name">...</span> ! 👋</h2>
                <p style="color: var(--text-muted); margin-top: -1rem; margin-bottom: 2rem;">Voici l'état actuel de votre stock et des dernières activités.</p>
            </section>

            <div class="stats-grid">
                <div class="stat-card">
                    <h3>Total Produits</h3>
                    <p id="total-products">...</p>
                    <span style="font-size: 0.75rem; color: var(--success); font-weight: 600;">En temps réel</span>
                </div>
                <div class="stat-card" id="supervisor-only-stat" style="display: none;">
                    <h3>Stock Total</h3>
                    <p id="total-stock-all">...</p>
                    <span style="font-size: 0.75rem; color: var(--primary-color); font-weight: 600;">Superviseur</span>
                </div>
                <div class="stat-card">
                    <h3>Dernière Activité</h3>
                    <p id="last-audit" style="font-size: 1.1rem; margin-top: 0.5rem;"></p>
                    <span id="last-audit-date" style="font-size: 0.75rem; color: var(--text-muted);"></span>
                </div>
            </div>

            <section class="quick-actions" id="client-actions" style="display: none;">
                <h2>Raccourcis Client</h2>
                <div style="display: flex; gap: 1rem;">
                    <button onclick="window.location.href='produits.jsp'">+ Nouveau Produit</button>
                    <button onclick="window.location.href='approvisionnement.jsp'" style="background: white; color: var(--text-main); border: 1px solid var(--border-color);">+ Approvisionnement</button>
                </div>
            </section>
            
            <section class="quick-actions" id="supervisor-actions" style="display: none;">
                <h2>Accès Rapide Superviseur</h2>
                <div style="display: flex; gap: 1rem;">
                    <button onclick="window.location.href='dashboard.jsp'">📊 Voir Statistiques</button>
                    <button onclick="window.location.href='audit.jsp'" style="background: white; color: var(--text-main); border: 1px solid var(--border-color);">📜 Consulter Audit</button>
                </div>
            </section>
        </main>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', async () => {
            const user = checkAuth();
            if (!user) return;

            document.getElementById('welcome-name').innerText = user.username;
            document.getElementById('user-display').innerHTML = `\${user.username} (\${user.role})`;
            
            if (user.role === 'superviseur') {
                document.getElementById('supervisor-only-stat').style.display = 'flex';
                document.getElementById('supervisor-actions').style.display = 'block';
            } else {
                document.getElementById('client-actions').style.display = 'block';
            }

            // Sidebar Injection
            const navItems = [
                { href: 'index.jsp', icon: '🏠', label: 'Dashboard', roles: ['superviseur', 'client'] },
                { href: 'produits.jsp', icon: '📦', label: 'Produits', roles: ['superviseur', 'client'] },
                { href: 'fournisseurs.jsp', icon: '🤝', label: 'Fournisseurs', roles: ['superviseur', 'client'] },
                { href: 'approvisionnement.jsp', icon: '📥', label: 'Approvisionnement', roles: ['superviseur', 'client'] },
                { href: 'audit.jsp', icon: '📜', label: 'Audit Logs', roles: ['superviseur'] },
                { href: 'dashboard.jsp', icon: '📊', label: 'Stats Avancées', roles: ['superviseur'] }
            ];

            const sidebarHtml = `
                <div class="sidebar">
                    <div class="sidebar-header">
                        <div style="width: 32px; height: 32px; background: var(--primary-color); border-radius: 8px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold;">S</div>
                        <h2>StockPro</h2>
                    </div>
                    <nav class="sidebar-nav">
                        <ul>
                            \${navItems.filter(item => item.roles.includes(user.role)).map(item => `
                                <li class="\${window.location.pathname.endsWith(item.href) ? 'active' : ''}">
                                    <a href="\${item.href}"><span>\${item.icon}</span> \${item.label}</a>
                                </li>
                            `).join('')}
                            <li><a href="#" onclick="localStorage.removeItem('stockpro_user'); window.location.href='login.jsp'"><span>🚪</span> Déconnexion</a></li>
                        </ul>
                    </nav>
                </div>
            `;
            document.getElementById('sidebar-container').innerHTML = sidebarHtml;

            const products = await fetchData('products');
            if (products) document.getElementById('total-products').innerText = products.length;

            if (user.role === 'superviseur') {
                const stats = await fetchData('supervisor/stats');
                if (stats) document.getElementById('total-stock-all').innerText = stats.total_stock;
            }

            const auditData = await fetchData('audit');
            if (auditData && auditData.logs && auditData.logs.length > 0) {
                const lastLog = auditData.logs[0];
                document.getElementById('last-audit').innerText = lastLog.type_action + " - " + (lastLog.nom_design || "Movement");
                document.getElementById('last-audit-date').innerText = "Le " + new Date(lastLog.date_mise_a_jour).toLocaleDateString();
            } else {
                document.getElementById('last-audit').innerText = "Aucun audit";
            }
        });
    </script>
</body>
</html>
