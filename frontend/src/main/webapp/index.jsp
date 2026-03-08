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
    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="width: 32px; height: 32px; background: var(--primary-color); border-radius: 8px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold;">S</div>
            <h2>StockPro</h2>
        </div>
        <nav class="sidebar-nav">
            <ul>
                <li class="active"><a href="index.jsp"><span>🏠</span> Dashboard</a></li>
                <li><a href="produits.jsp"><span>📦</span> Produits</a></li>
                <li><a href="fournisseurs.jsp"><span>🤝</span> Fournisseurs</a></li>
                <li><a href="approvisionnement.jsp"><span>📥</span> Approvisionnement</a></li>
                <li><a href="audit.jsp"><span>📜</span> Audit Logs</a></li>
            </ul>
        </nav>
        <div class="sidebar-footer">
            <p>System Version 2.1</p>
        </div>
    </div>

    <!-- Main Content -->
    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand">
                <h1>Tableau de Bord</h1>
            </div>
            <div class="user-info">
                <span class="user-badge">Administrateur</span>
            </div>
        </header>

        <main class="content-body">
            <section class="welcome">
                <h2>Bonjour ! 👋</h2>
                <p style="color: var(--text-muted); margin-top: -1rem; margin-bottom: 2rem;">Voici l'état actuel de votre stock et des dernières activités.</p>
            </section>

            <div class="stats-grid">
                <div class="stat-card">
                    <h3>Total Produits</h3>
                    <p id="total-products">...</p>
                    <span style="font-size: 0.75rem; color: var(--success); font-weight: 600;">En temps réel</span>
                </div>
                <div class="stat-card">
                    <h3>Dernière Activité</h3>
                    <p id="last-audit" style="font-size: 1.1rem; margin-top: 0.5rem;"></p>
                    <span id="last-audit-date" style="font-size: 0.75rem; color: var(--text-muted);"></span>
                </div>
                <div class="stat-card">
                    <h3>Status Système</h3>
                    <p style="color: var(--success); font-size: 1.2rem;">Opérationnel</p>
                    <span style="font-size: 0.75rem; color: var(--text-muted);">Tous les services sont en ligne</span>
                </div>
            </div>

            <section class="quick-actions">
                <h2>Raccourcis</h2>
                <div style="display: flex; gap: 1rem;">
                    <button onclick="window.location.href='produits.jsp'">+ Nouveau Produit</button>
                    <button onclick="window.location.href='approvisionnement.jsp'" style="background: white; color: var(--text-main); border: 1px solid var(--border-color);">+ Approvisionnement</button>
                </div>
            </section>
        </main>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', async () => {
            const products = await fetchData('products');
            if (products) document.getElementById('total-products').innerText = products.length;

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
