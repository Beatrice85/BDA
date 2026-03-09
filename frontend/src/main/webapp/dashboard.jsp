<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Dashboard Superviseur</title>
    <link rel="stylesheet" href="static/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .dashboard-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 1.5rem;
            margin-top: 2rem;
        }
        .chart-container {
            background: white;
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border-color);
            box-shadow: var(--shadow-sm);
        }
        .stats-summary {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        .stat-box {
            background: white;
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border-color);
            text-align: center;
        }
        .stat-box h3 {
            font-size: 0.875rem;
            color: var(--text-muted);
            text-transform: uppercase;
            margin-bottom: 0.5rem;
        }
        .stat-box p {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-color);
        }
    </style>
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Dashboard Superviseur</h1></div>
            <div class="user-info" id="user-display"></div>
        </header>

        <main class="content-body">
            <section class="stats-summary">
                <div class="stat-box">
                    <h3>Stock Total</h3>
                    <p id="total-stock">0</p>
                </div>
                <div class="stat-box">
                    <h3>Stock Max</h3>
                    <p id="max-stock">0</p>
                </div>
                <div class="stat-box">
                    <h3>Stock Min</h3>
                    <p id="min-stock">0</p>
                </div>
            </section>

            <div class="dashboard-grid">
                <div class="chart-container">
                    <h3>Niveaux de Stock par Produit</h3>
                    <canvas id="stockChart"></canvas>
                </div>
                <div class="chart-container">
                    <h3>Répartition des Activités</h3>
                    <canvas id="activityChart"></canvas>
                </div>
            </div>

            <section style="margin-top: 2.5rem;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem;">
                    <h2>Dernières Activités d'Audit</h2>
                    <a href="audit.jsp" style="color: var(--primary-color); font-weight: 600; text-decoration: none;">Voir tout →</a>
                </div>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Action</th>
                                <th>Date</th>
                                <th>Article</th>
                                <th>Utilisateur</th>
                            </tr>
                        </thead>
                        <tbody id="recent-audit-body"></tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', async () => {
            const user = checkAuth();
            if (user && user.role !== 'superviseur') {
                window.location.href = 'index.jsp';
                return;
            }

            // Load Sidebar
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
            document.getElementById('user-display').innerHTML = `<span class="user-badge">\${user.username} (\${user.role})</span>`;

            // Fetch Stats
            const stats = await fetchData('supervisor/stats');
            if (stats) {
                document.getElementById('total-stock').innerText = stats.total_stock;
                document.getElementById('max-stock').innerText = stats.max_stock;
                document.getElementById('min-stock').innerText = stats.min_stock;

                // Stock Chart
                const stockCtx = document.getElementById('stockChart').getContext('2d');
                new Chart(stockCtx, {
                    type: 'bar',
                    data: {
                        labels: stats.product_stats.map(p => p.design),
                        datasets: [{
                            label: 'Stock Actuel',
                            data: stats.product_stats.map(p => p.stock),
                            backgroundColor: '#6366f1',
                            borderRadius: 6
                        }]
                    },
                    options: { responsive: true, plugins: { legend: { display: false } } }
                });
            }

            // Fetch Audit for Activity Chart and Table
            const auditData = await fetchData('audit');
            if (auditData) {
                const activityCtx = document.getElementById('activityChart').getContext('2d');
                new Chart(activityCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Insertions', 'Modifications', 'Suppressions'],
                        datasets: [{
                            data: [
                                auditData.summary.total_insertions,
                                auditData.summary.total_modifications,
                                auditData.summary.total_deletions
                            ],
                            backgroundColor: ['#10b981', '#6366f1', '#ef4444']
                        }]
                    }
                });

                const tbody = document.getElementById('recent-audit-body');
                auditData.logs.slice(0, 5).forEach(log => {
                    const row = document.createElement('tr');
                    row.innerHTML = `<td><span class="badge badge-\${log.type_action.toLowerCase()}">\${log.type_action}</span></td>
                                     <td>\${new Date(log.date_mise_a_jour).toLocaleDateString()}</td>
                                     <td>\${log.nom_design}</td>
                                     <td>\${log.utilisateur}</td>`;
                    tbody.appendChild(row);
                });
            }
        });
    </script>
</body>
</html>
