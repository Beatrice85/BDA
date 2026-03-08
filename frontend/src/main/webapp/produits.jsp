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
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="width: 32px; height: 32px; background: var(--primary-color); border-radius: 8px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold;">S</div>
            <h2>StockPro</h2>
        </div>
        <nav class="sidebar-nav">
            <ul>
                <li><a href="index.jsp"><span>🏠</span> Dashboard</a></li>
                <li class="active"><a href="produits.jsp"><span>📦</span> Produits</a></li>
                <li><a href="fournisseurs.jsp"><span>🤝</span> Fournisseurs</a></li>
                <li><a href="approvisionnement.jsp"><span>📥</span> Approvisionnement</a></li>
                <li><a href="audit.jsp"><span>📜</span> Audit Logs</a></li>
            </ul>
        </nav>
        <div class="sidebar-footer"><p>System Version 2.1</p></div>
    </div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Produits</h1></div>
            <div class="user-info">
                <button onclick="openModal('add-modal')" style="padding: 0.5rem 1rem;">+ Nouveau Produit</button>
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
                                <th>Actions</th>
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

    <!-- Add Product Modal -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Ajouter un Produit</h3>
                <button class="close-modal" onclick="closeModal('add-modal')">&times;</button>
            </div>
            <form id="add-form">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="design">Désignation</label>
                        <input type="text" id="design" placeholder="ex: Air Max 2024" required>
                    </div>
                    <div class="form-group">
                        <label for="stock">Stock Initial</label>
                        <input type="number" id="stock" value="0">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Ajouter le produit</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Product Modal -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Modifier le Produit</h3>
                <button class="close-modal" onclick="closeModal('edit-modal')">&times;</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="edit-design">Désignation</label>
                        <input type="text" id="edit-design" required>
                    </div>
                    <div class="form-group">
                        <label for="edit-stock">Stock</label>
                        <input type="number" id="edit-stock" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('edit-modal')">Annuler</button>
                    <button type="submit">Enregistrer les modifications</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Delete Confirm Modal -->
    <div id="delete-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Confirmer la suppression</h3>
                <button class="close-modal" onclick="closeModal('delete-modal')">&times;</button>
            </div>
            <div class="modal-body">
                <p>Êtes-vous sûr de vouloir supprimer ce produit ? Cette action est irréversible.</p>
                <p id="delete-item-name" style="font-weight: 700; margin-top: 0.5rem;"></p>
                <input type="hidden" id="delete-id">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secondary" onclick="closeModal('delete-modal')">Annuler</button>
                <button type="button" class="btn-danger" id="confirm-delete-btn">Supprimer</button>
            </div>
        </div>
    </div>

    <script src="static/js/api.js"></script>
    <script>
        // Modal helpers
        function openModal(id) {
            document.getElementById(id).classList.add('active');
        }
        function closeModal(id) {
            document.getElementById(id).classList.remove('active');
        }

        async function loadProducts() {
            const products = await fetchData('products');
            const tbody = document.getElementById('product-table-body');
            tbody.innerHTML = '';
            if (products && products.length > 0) {
                products.forEach(p => {
                    const status = p.stock > 0 ? '<span style="color: var(--success)">● En Stock</span>' : '<span style="color: var(--danger)">○ Épuisé</span>';
                    const row = document.createElement('tr');
                    row.innerHTML = '<td><strong>#' + p.n_produit + '</strong></td>' +
                                    '<td>' + p.design + '</td>' +
                                    '<td>' + p.stock + '</td>' +
                                    '<td>' + status + '</td>' +
                                    '<td><div class="actions">' +
                                        '<button class="btn-icon btn-secondary" onclick=\'prepareEdit(' + JSON.stringify(p) + ')\' title="Modifier">✏️</button>' +
                                        '<button class="btn-icon btn-secondary" style="color: var(--danger)" onclick=\'prepareDelete(' + JSON.stringify(p) + ')\' title="Supprimer">🗑️</button>' +
                                    '</div></td>';
                    tbody.appendChild(row);
                });
            } else {
                tbody.innerHTML = '<tr><td colspan="5" style="text-align:center; padding: 2rem; color: var(--text-muted)">Aucun produit trouvé.</td></tr>';
            }
        }

        // Prepare Edit
        function prepareEdit(p) {
            document.getElementById('edit-id').value = p.n_produit;
            document.getElementById('edit-design').value = p.design;
            document.getElementById('edit-stock').value = p.stock;
            openModal('edit-modal');
        }

        // Prepare Delete
        function prepareDelete(p) {
            document.getElementById('delete-id').value = p.n_produit;
            document.getElementById('delete-item-name').innerText = p.design;
            openModal('delete-modal');
        }

        // Submit Add
        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const data = {
                design: document.getElementById('design').value,
                stock: document.getElementById('stock').value
            };
            const result = await postData('products', data);
            if (result) {
                closeModal('add-modal');
                document.getElementById('add-form').reset();
                loadProducts();
            }
        });

        // Submit Edit (We'll use POST /products with ID for now, or update API if needed)
        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const id = document.getElementById('edit-id').value;
            const data = {
                n_produit: id,
                design: document.getElementById('edit-design').value,
                stock: document.getElementById('edit-stock').value,
                _method: 'PUT' // Common workaround for simple backends
            };
            // Assuming postData handles updates if we add specific logic or use POST to an update endpoint
            const result = await postData('products/update', data); 
            if (result) {
                closeModal('edit-modal');
                loadProducts();
            }
        });

        // Submit Delete
        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const id = document.getElementById('delete-id').value;
            const result = await postData('products/delete', { n_produit: id });
            if (result) {
                closeModal('delete-modal');
                loadProducts();
            }
        });

        document.addEventListener('DOMContentLoaded', loadProducts);
    </script>
</body>
</html>
