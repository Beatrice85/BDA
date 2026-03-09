<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Historique d'Audit</title>
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Historique des Services</h1></div>
            <div class="user-info" id="user-display"></div>
        </header>

        <main class="content-body">
            <section>
                <h2>Logs d'activités</h2>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Action</th>
                                <th>Horodatage</th>
                                <th>Article</th>
                                <th>Ancien</th>
                                <th>Nouveau</th>
                                <th>Auteur</th>
                            </tr>
                        </thead>
                        <tbody id="audit-table-body">
                            <!-- Data injected by JS -->
                        </tbody>
                    </table>
                </div>
            </section>

            <section class="audit-summary">
                <div class="summary-item">
                    <h4>Insertions</h4>
                    <span id="count-insert">0</span>
                </div>
                <div class="summary-item">
                    <h4>Modifications</h4>
                    <span id="count-update">0</span>
                </div>
                <div class="summary-item">
                    <h4>Suppressions</h4>
                    <span id="count-delete">0</span>
                </div>
            </section>
        </main>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', async () => {
            const user = checkAuth();
            if (!user) return;
            if (user.role !== 'superviseur') { window.location.href = 'index.jsp'; return; }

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
            document.getElementById('user-display').innerHTML = `<span class="user-badge">\${user.username} (\${user.role})</span>`;

            const data = await fetchData('audit');
            if (data) {
                const tbody = document.getElementById('audit-table-body');
                tbody.innerHTML = '';
                data.logs.forEach(log => {
                    const badgeClass = 'badge-' + log.type_action.toLowerCase();
                    const row = document.createElement('tr');
                    row.innerHTML = '<td><span class="badge ' + badgeClass + '">' + log.type_action + '</span></td>' +
                                    '<td style="color: var(--text-muted); font-size: 0.8rem;">' + new Date(log.date_mise_a_jour).toLocaleString() + '</td>' +
                                    '<td><strong>' + (log.nom_design || '-') + '</strong></td>' +
                                    '<td>' + (log.qteentree_ancien || '-') + '</td>' +
                                    '<td style="color: var(--primary-color); font-weight: 600;">' + (log.qteentree_nouv || '-') + '</td>' +
                                    '<td>' + log.utilisateur + '</td>';
                    tbody.appendChild(row);
                });

                document.getElementById('count-insert').innerText = data.summary.total_insertions;
                document.getElementById('count-update').innerText = data.summary.total_modifications;
                document.getElementById('count-delete').innerText = data.summary.total_deletions;
            }
        });
    </script>
</body>
</html>
