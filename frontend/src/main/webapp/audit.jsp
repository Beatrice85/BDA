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
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="width: 32px; height: 32px; background: var(--primary-color); border-radius: 8px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold;">S</div>
            <h2>StockPro</h2>
        </div>
        <nav class="sidebar-nav">
            <ul>
                <li><a href="index.jsp"><span>🏠</span> Dashboard</a></li>
                <li><a href="produits.jsp"><span>📦</span> Produits</a></li>
                <li><a href="fournisseurs.jsp"><span>🤝</span> Fournisseurs</a></li>
                <li><a href="approvisionnement.jsp"><span>📥</span> Approvisionnement</a></li>
                <li class="active"><a href="audit.jsp"><span>📜</span> Audit Logs</a></li>
            </ul>
        </nav>
        <div class="sidebar-footer"><p>System Version 2.1</p></div>
    </div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Historique des Services</h1></div>
            <div class="user-info"><span class="user-badge">Administrateur</span></div>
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
