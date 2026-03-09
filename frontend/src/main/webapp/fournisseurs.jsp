<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Fournisseurs</title>
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Fournisseurs</h1></div>
            <div class="user-info" id="user-display">
                <button id="add-btn" onclick="openModal('add-modal')" style="padding: 0.5rem 1rem; display: none;">+ Nouveau Fournisseur</button>
            </div>
        </header>

        <main class="content-body">
            <section>
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem;">
                    <h2>Liste des Partenaires</h2>
                </div>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Désignation de l'entreprise</th>
                                <th>Statut</th>
                                <th id="th-actions" style="display: none;">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="supplier-table-body">
                            <!-- Data injected by JS -->
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <!-- Modal: Add Supplier -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Nouveau Fournisseur</h3>
                <button class="modal-close" onclick="closeModal('add-modal')">✕</button>
            </div>
            <form id="add-form">
                <div class="form-group">
                    <label>Nom de l'entreprise</label>
                    <input type="text" id="nom" required placeholder="Nom du fournisseur">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Enregistrer</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal: Edit Supplier -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Modifier le Fournisseur</h3>
                <button class="modal-close" onclick="closeModal('edit-modal')">✕</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="form-group">
                    <label>Nom de l'entreprise</label>
                    <input type="text" id="edit-nom" required>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('edit-modal')">Annuler</button>
                    <button type="submit">Mettre à jour</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal: Delete Confirmation -->
    <div id="delete-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Confirmer la suppression</h3>
                <button class="modal-close" onclick="closeModal('delete-modal')">✕</button>
            </div>
            <input type="hidden" id="delete-id">
            <p style="color: var(--text-muted); margin-bottom: 1.5rem;">Voulez-vous vraiment supprimer <strong id="delete-item-name"></strong> ? Cette action est irréversible.</p>
            <div class="modal-footer">
                <button class="btn-secondary" onclick="closeModal('delete-modal')">Annuler</button>
                <button id="confirm-delete-btn" style="background: var(--danger);">Supprimer</button>
            </div>
        </div>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        let currentUser = null;
        let suppliersMap = {};

        document.addEventListener('DOMContentLoaded', async () => {
            currentUser = checkAuth();
            if (!currentUser) return;
            
            if (currentUser.role === 'client') {
                document.getElementById('add-btn').style.display = 'block';
                document.getElementById('th-actions').style.display = 'table-cell';
            }

            const navItems = [
                { href: 'index.jsp', icon: '🏠', label: 'Dashboard', roles: ['superviseur', 'client'] },
                { href: 'produits.jsp', icon: '📦', label: 'Produits', roles: ['superviseur', 'client'] },
                { href: 'fournisseurs.jsp', icon: '🤝', label: 'Fournisseurs', roles: ['superviseur', 'client'] },
                { href: 'approvisionnement.jsp', icon: '📥', label: 'Approvisionnement', roles: ['superviseur', 'client'] },
                { href: 'audit.jsp', icon: '📜', label: 'Audit Logs', roles: ['superviseur'] },
                { href: 'dashboard.jsp', icon: '📊', label: 'Stats Avancées', roles: ['superviseur'] }
            ];
            const navHtml = navItems.filter(i => i.roles.includes(currentUser.role)).map(i => {
                const cls = window.location.pathname.endsWith(i.href) ? 'active' : '';
                return '<li class="' + cls + '"><a href="' + i.href + '"><span>' + i.icon + '</span> ' + i.label + '</a></li>';
            }).join('');

            document.getElementById('sidebar-container').innerHTML =
                '<div class="sidebar"><div class="sidebar-header">' +
                '<div style="width:32px;height:32px;background:var(--primary-color);border-radius:8px;display:flex;align-items:center;justify-content:center;color:white;font-weight:bold;">S</div>' +
                '<h2>StockPro</h2></div><nav class="sidebar-nav"><ul>' + navHtml +
                '<li><a href="#" onclick="localStorage.removeItem(\'stockpro_user\'); window.location.href=\'login.jsp\'"><span>🚪</span> Déconnexion</a></li>' +
                '</ul></nav></div>';
            document.getElementById('user-display').insertAdjacentHTML('beforeend',
                '<span class="user-badge">' + currentUser.username + ' (' + currentUser.role + ')</span>');

            loadSuppliers();

            // Persistent click delegation for action buttons
            document.getElementById('supplier-table-body').addEventListener('click', function(e) {
                const btn = e.target.closest('button[data-action]');
                if (!btn) return;
                const s = suppliersMap[btn.dataset.id];
                if (!s) return;
                if (btn.dataset.action === 'edit') prepareEdit(s);
                if (btn.dataset.action === 'delete') prepareDelete(s);
            });
        });

        function openModal(id) { document.getElementById(id).classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }

        async function loadSuppliers() {
            const suppliers = await fetchData('suppliers');
            const tbody = document.getElementById('supplier-table-body');
            tbody.innerHTML = '';
            suppliersMap = {};
            if (suppliers && suppliers.length > 0) {
                suppliers.forEach(s => {
                    suppliersMap[s.n_frs] = s;
                    let actionsHtml = '';
                    if (currentUser && currentUser.role === 'client') {
                        actionsHtml = '<td><div class="actions">' +
                            '<button class="btn-icon btn-secondary" data-id="' + s.n_frs + '" data-action="edit" title="Modifier">✏️</button>' +
                            '<button class="btn-icon btn-secondary" data-id="' + s.n_frs + '" data-action="delete" title="Supprimer" style="color:var(--danger)">🗑️</button>' +
                            '</div></td>';
                    }
                    const row = document.createElement('tr');
                    row.innerHTML = '<td><strong>#' + s.n_frs + '</strong></td>' +
                        '<td>' + s.nom + '</td>' +
                        '<td><span style="color:var(--success);font-weight:600;">Vérifié</span></td>' +
                        actionsHtml;
                    tbody.appendChild(row);
                });

            } else {
                tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;padding:2rem;color:var(--text-muted)">Aucun fournisseur trouvé.</td></tr>';
            }
        }

        function prepareEdit(s) {
            document.getElementById('edit-id').value = s.n_frs;
            document.getElementById('edit-nom').value = s.nom;
            openModal('edit-modal');
        }

        function prepareDelete(s) {
            document.getElementById('delete-id').value = s.n_frs;
            document.getElementById('delete-item-name').innerText = s.nom;
            openModal('delete-modal');
        }

        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('suppliers', { nom: document.getElementById('nom').value });
            if (result) { closeModal('add-modal'); document.getElementById('add-form').reset(); loadSuppliers(); }
        });

        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('suppliers/update', {
                n_frs: document.getElementById('edit-id').value,
                nom: document.getElementById('edit-nom').value
            });
            if (result) { closeModal('edit-modal'); loadSuppliers(); }
        });

        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const result = await postData('suppliers/delete', { n_frs: document.getElementById('delete-id').value });
            if (result) { closeModal('delete-modal'); loadSuppliers(); }
        });
    </script>
</body>
</html>
