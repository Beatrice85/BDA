<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StockPro - Produits</title>
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <div id="sidebar-container"></div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Produits</h1></div>
            <div class="user-info" id="user-display">
                <button id="add-btn" onclick="openModal('add-modal')" style="padding: 0.5rem 1rem; display: none;">+ Nouveau Produit</button>
            </div>
        </header>

        <main class="content-body">
            <section>
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem;">
                    <h2>Liste des Produits</h2>
                </div>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Désignation</th>
                                <th>Stock Actuel</th>
                                <th>Statut</th>
                                <th id="th-actions" style="display: none;">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="product-table-body">
                            <!-- Data injected by JS -->
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <!-- Modal: Add Product -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Nouveau Produit</h3>
                <button class="modal-close" onclick="closeModal('add-modal')">✕</button>
            </div>
            <form id="add-form">
                <div class="form-group">
                    <label>Désignation</label>
                    <input type="text" id="design" required placeholder="Nom du produit">
                </div>
                <div class="form-group">
                    <label>Stock initial</label>
                    <input type="number" id="stock" required placeholder="0" min="0">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Enregistrer</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal: Edit Product -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal">
            <div class="modal-header">
                <h3>Modifier le Produit</h3>
                <button class="modal-close" onclick="closeModal('edit-modal')">✕</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="form-group">
                    <label>Désignation</label>
                    <input type="text" id="edit-design" required>
                </div>
                <div class="form-group">
                    <label>Stock</label>
                    <input type="number" id="edit-stock" required min="0">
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
        let productsMap = {};

        document.addEventListener('DOMContentLoaded', async () => {
            currentUser = checkAuth();
            if (!currentUser) return;
            
            if (currentUser.role === 'client') {
                document.getElementById('add-btn').style.display = 'block';
                document.getElementById('th-actions').style.display = 'table-cell';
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
            const filtered = navItems.filter(item => item.roles.includes(currentUser.role));
            const navHtml = filtered.map(item => {
                const active = window.location.pathname.endsWith(item.href) ? 'active' : '';
                return '<li class="' + active + '"><a href="' + item.href + '"><span>' + item.icon + '</span> ' + item.label + '</a></li>';
            }).join('');

            document.getElementById('sidebar-container').innerHTML =
                '<div class="sidebar">' +
                  '<div class="sidebar-header">' +
                    '<div style="width:32px;height:32px;background:var(--primary-color);border-radius:8px;display:flex;align-items:center;justify-content:center;color:white;font-weight:bold;">S</div>' +
                    '<h2>StockPro</h2>' +
                  '</div>' +
                  '<nav class="sidebar-nav"><ul>' + navHtml +
                    '<li><a href="#" onclick="localStorage.removeItem(\'stockpro_user\'); window.location.href=\'login.jsp\'"><span>🚪</span> Déconnexion</a></li>' +
                  '</ul></nav>' +
                '</div>';

            document.getElementById('user-display').insertAdjacentHTML('beforeend',
                '<span class="user-badge">' + currentUser.username + ' (' + currentUser.role + ')</span>');

            loadProducts();

            // Persistent click delegation for action buttons
            document.getElementById('product-table-body').addEventListener('click', function(e) {
                const btn = e.target.closest('button[data-action]');
                if (!btn) return;
                const id = btn.dataset.id;
                const p = productsMap[id];
                if (!p) return;
                if (btn.dataset.action === 'edit') prepareEdit(p);
                if (btn.dataset.action === 'delete') prepareDelete(p);
            });
        });

        function openModal(id) { document.getElementById(id).classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }

        async function loadProducts() {
            const products = await fetchData('products');
            const tbody = document.getElementById('product-table-body');
            tbody.innerHTML = '';
            productsMap = {};

            if (products && products.length > 0) {
                products.forEach(p => {
                    productsMap[p.n_produit] = p;
                    const status = p.stock > 0
                        ? '<span style="color:var(--success)">● En Stock</span>'
                        : '<span style="color:var(--danger)">○ Épuisé</span>';

                    let actionsHtml = '';
                    if (currentUser && currentUser.role === 'client') {
                        actionsHtml = '<td><div class="actions">' +
                            '<button class="btn-icon btn-secondary" data-id="' + p.n_produit + '" data-action="edit" title="Modifier">✏️</button>' +
                            '<button class="btn-icon btn-secondary" data-id="' + p.n_produit + '" data-action="delete" title="Supprimer" style="color:var(--danger)">🗑️</button>' +
                            '</div></td>';
                    }

                    const row = document.createElement('tr');
                    row.innerHTML = '<td><strong>#' + p.n_produit + '</strong></td>' +
                        '<td>' + p.design + '</td>' +
                        '<td>' + p.stock + '</td>' +
                        '<td>' + status + '</td>' +
                        actionsHtml;
                    tbody.appendChild(row);
                });

            } else {
                tbody.innerHTML = '<tr><td colspan="5" style="text-align:center;padding:2rem;color:var(--text-muted)">Aucun produit trouvé.</td></tr>';
            }
        }

        function prepareEdit(p) {
            document.getElementById('edit-id').value = p.n_produit;
            document.getElementById('edit-design').value = p.design;
            document.getElementById('edit-stock').value = p.stock;
            openModal('edit-modal');
        }

        function prepareDelete(p) {
            document.getElementById('delete-id').value = p.n_produit;
            document.getElementById('delete-item-name').innerText = p.design;
            openModal('delete-modal');
        }

        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('products', {
                design: document.getElementById('design').value,
                stock: parseInt(document.getElementById('stock').value) || 0
            });
            if (result) { closeModal('add-modal'); document.getElementById('add-form').reset(); loadProducts(); }
        });

        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const result = await postData('products/update', {
                n_produit: document.getElementById('edit-id').value,
                design: document.getElementById('edit-design').value,
                stock: parseInt(document.getElementById('edit-stock').value) || 0
            });
            if (result) { closeModal('edit-modal'); loadProducts(); }
        });

        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const result = await postData('products/delete', { n_produit: document.getElementById('delete-id').value });
            if (result) { closeModal('delete-modal'); loadProducts(); }
        });
    </script>
</body>
</html>
