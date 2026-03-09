<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Approvisionnement</title>
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Approvisionnements</h1></div>
            <div class="user-info" id="user-display">
                <button id="add-btn" onclick="openModal('add-modal')" style="padding: 0.5rem 1rem; display: none;">+ Nouvel Approvisionnement</button>
            </div>
        </header>

        <main class="content-body">
            <section>
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem;">
                    <h2>Historique des Approvisionnements</h2>
                </div>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Fournisseur</th>
                                <th>Produit</th>
                                <th>Quantité</th>
                                <th id="th-actions" style="display: none;">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="provisioning-table-body">
                            <!-- Data injected by JS -->
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <!-- Modal: Add Provisioning -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Nouvel Approvisionnement</h3>
                <button class="modal-close" onclick="closeModal('add-modal')">✕</button>
            </div>
            <form id="add-form">
                <div class="form-group">
                    <label>Fournisseur</label>
                    <select id="n_frs" required>
                        <option value="">Sélectionnez un fournisseur</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Produit</label>
                    <select id="n_produit" required>
                        <option value="">Sélectionnez un produit</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Quantité entrée</label>
                    <input type="number" id="qteentree" required placeholder="0" min="1">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Enregistrer</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal: Edit Provisioning -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Modifier l'Approvisionnement</h3>
                <button class="modal-close" onclick="closeModal('edit-modal')">✕</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="form-group">
                    <label>Fournisseur</label>
                    <select id="edit-n_frs" required>
                        <option value="">Sélectionnez un fournisseur</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Produit</label>
                    <select id="edit-n_produit" required>
                        <option value="">Sélectionnez un produit</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Quantité entrée</label>
                    <input type="number" id="edit-qteentree" required min="1">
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
            <p style="color: var(--text-muted); margin-bottom: 1.5rem;">Voulez-vous vraiment supprimer cet approvisionnement ? Cette action est irréversible.</p>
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
        let productsMap = {};
        let provisioningsMap = {};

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

            loadData();

            // Persistent click delegation for action buttons
            document.getElementById('provisioning-table-body').addEventListener('click', function(e) {
                const btn = e.target.closest('button[data-action]');
                if (!btn) return;
                const p = provisioningsMap[btn.dataset.id];
                if (!p) return;
                if (btn.dataset.action === 'edit') prepareEdit(p);
                if (btn.dataset.action === 'delete') prepareDelete(p);
            });
        });

        function openModal(id) { document.getElementById(id).classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }

        async function loadData() {
            const [suppliers, products, provisionings] = await Promise.all([
                fetchData('suppliers'),
                fetchData('products'),
                fetchData('provisioning')
            ]);

            suppliersMap = {};
            productsMap = {};
            provisioningsMap = {};

            const frsSelects = [document.getElementById('n_frs'), document.getElementById('edit-n_frs')];
            const prodSelects = [document.getElementById('n_produit'), document.getElementById('edit-n_produit')];
            
            frsSelects.forEach(s => s.innerHTML = '<option value="">Sélectionnez un fournisseur</option>');
            prodSelects.forEach(s => s.innerHTML = '<option value="">Sélectionnez un produit</option>');

            if (suppliers) suppliers.forEach(s => {
                suppliersMap[s.n_frs] = s.nom;
                frsSelects.forEach(sel => {
                    const opt = document.createElement('option');
                    opt.value = s.n_frs; opt.textContent = s.nom;
                    sel.appendChild(opt);
                });
            });

            if (products) products.forEach(p => {
                productsMap[p.n_produit] = p.design;
                prodSelects.forEach(sel => {
                    const opt = document.createElement('option');
                    opt.value = p.n_produit; opt.textContent = p.design + ' (Stock: ' + p.stock + ')';
                    sel.appendChild(opt);
                });
            });

            const tbody = document.getElementById('provisioning-table-body');
            tbody.innerHTML = '';
            if (provisionings && provisionings.length > 0) {
                provisionings.forEach(p => {
                    provisioningsMap[p.n_appro] = p;
                    const frsName = suppliersMap[p.n_frs] || 'Inconnu';
                    const prodName = productsMap[p.n_produit] || 'Inconnu';

                    let actionsHtml = '';
                    if (currentUser && currentUser.role === 'client') {
                        actionsHtml = '<td><div class="actions">' +
                            '<button class="btn-icon btn-secondary" data-id="' + p.n_appro + '" data-action="edit" title="Modifier">✏️</button>' +
                            '<button class="btn-icon btn-secondary" data-id="' + p.n_appro + '" data-action="delete" title="Supprimer" style="color:var(--danger)">🗑️</button>' +
                            '</div></td>';
                    }

                    const row = document.createElement('tr');
                    row.innerHTML = '<td><strong>#' + p.n_appro + '</strong></td>' +
                        '<td>' + frsName + '</td>' +
                        '<td>' + prodName + '</td>' +
                        '<td>' + p.qteentree + '</td>' +
                        actionsHtml;
                    tbody.appendChild(row);
                });

            } else {
                tbody.innerHTML = '<tr><td colspan="5" style="text-align:center;padding:2rem;color:var(--text-muted)">Aucun approvisionnement trouvé.</td></tr>';
            }
        }

        function prepareEdit(p) {
            document.getElementById('edit-id').value = p.n_appro;
            document.getElementById('edit-n_frs').value = p.n_frs;
            document.getElementById('edit-n_produit').value = p.n_produit;
            document.getElementById('edit-qteentree').value = p.qteentree;
            openModal('edit-modal');
        }

        function prepareDelete(p) {
            document.getElementById('delete-id').value = p.n_appro;
            openModal('delete-modal');
        }

        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('provisioning', {
                n_frs: document.getElementById('n_frs').value,
                n_produit: document.getElementById('n_produit').value,
                qteentree: parseInt(document.getElementById('qteentree').value) || 0
            });
            if (result) { closeModal('add-modal'); document.getElementById('add-form').reset(); loadData(); }
        });

        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('provisioning/update', {
                n_appro: document.getElementById('edit-id').value,
                n_frs: document.getElementById('edit-n_frs').value,
                n_produit: document.getElementById('edit-n_produit').value,
                qteentree: parseInt(document.getElementById('edit-qteentree').value) || 0
            });
            if (result) { closeModal('edit-modal'); loadData(); }
        });

        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const result = await postData('provisioning/delete', { n_appro: document.getElementById('delete-id').value });
            if (result) { closeModal('delete-modal'); loadData(); }
        });
    </script>
</body>
</html>
