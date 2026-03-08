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
                <li class="active"><a href="approvisionnement.jsp"><span>📥</span> Approvisionnement</a></li>
                <li><a href="audit.jsp"><span>📜</span> Audit Logs</a></li>
            </ul>
        </nav>
        <div class="sidebar-footer"><p>System Version 2.1</p></div>
    </div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Approvisionnements</h1></div>
            <div class="user-info">
                <button onclick="openModal('add-modal')" style="padding: 0.5rem 1rem;">+ Nouvel Approvisionnement</button>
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
                                <th>Actions</th>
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

    <!-- Add Provisioning Modal -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Nouvel Approvisionnement</h3>
                <button class="close-modal" onclick="closeModal('add-modal')">&times;</button>
            </div>
            <form id="add-form">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="n_frs">Fournisseur</label>
                        <select id="n_frs" required>
                            <option value="">Sélectionnez un fournisseur</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="n_produit">Produit</label>
                        <select id="n_produit" required>
                            <option value="">Sélectionnez un produit</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="qteentree">Quantité Entrée</label>
                        <input type="number" id="qteentree" required min="1" placeholder="ex: 100">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Valider</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Provisioning Modal -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Modifier l'Approvisionnement</h3>
                <button class="close-modal" onclick="closeModal('edit-modal')">&times;</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="edit-n_frs">Fournisseur</label>
                        <select id="edit-n_frs" required></select>
                    </div>
                    <div class="form-group">
                        <label for="edit-n_produit">Produit</label>
                        <select id="edit-n_produit" required></select>
                    </div>
                    <div class="form-group">
                        <label for="edit-qteentree">Quantité Entrée</label>
                        <input type="number" id="edit-qteentree" required min="1">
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
                <p>Êtes-vous sûr de vouloir supprimer cet enregistrement d'approvisionnement ?</p>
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
        // Store for names mapping
        let suppliersMap = {};
        let productsMap = {};

        // Modal helpers
        function openModal(id) {
            document.getElementById(id).classList.add('active');
        }
        function closeModal(id) {
            document.getElementById(id).classList.remove('active');
        }

        async function loadData() {
            const [suppliers, products, provisionings] = await Promise.all([
                fetchData('suppliers'),
                fetchData('products'),
                fetchData('provisioning')
            ]);

            // Fill selects and maps
            const frsSelects = [document.getElementById('n_frs'), document.getElementById('edit-n_frs')];
            const prodSelects = [document.getElementById('n_produit'), document.getElementById('edit-n_produit')];
            
            frsSelects.forEach(s => s.innerHTML = '<option value="">Sélectionnez un fournisseur</option>');
            prodSelects.forEach(s => s.innerHTML = '<option value="">Sélectionnez un produit</option>');

            suppliers.forEach(s => {
                suppliersMap[s.n_frs] = s.nom;
                frsSelects.forEach(sel => {
                    const opt = document.createElement('option');
                    opt.value = s.n_frs;
                    opt.textContent = s.nom;
                    sel.appendChild(opt);
                });
            });

            products.forEach(p => {
                productsMap[p.n_produit] = p.design;
                prodSelects.forEach(sel => {
                    const opt = document.createElement('option');
                    opt.value = p.n_produit;
                    opt.textContent = p.design + ' (Stock: ' + p.stock + ')';
                    sel.appendChild(opt);
                });
            });

            // Fill table
            const tbody = document.getElementById('provisioning-table-body');
            tbody.innerHTML = '';
            if (provisionings && provisionings.length > 0) {
                provisionings.forEach(p => {
                    const row = document.createElement('tr');
                    const frsName = suppliersMap[p.n_frs] || 'Inconnu';
                    const prodName = productsMap[p.n_produit] || 'Inconnu';
                    row.innerHTML = '<td><strong>#' + p.n_appro + '</strong></td>' +
                                    '<td>' + frsName + '</td>' +
                                    '<td>' + prodName + '</td>' +
                                    '<td>' + p.qteentree + '</td>' +
                                    '<td><div class="actions">' +
                                        '<button class="btn-icon btn-secondary" onclick=\'prepareEdit(' + JSON.stringify(p) + ')\' title="Modifier">✏️</button>' +
                                        '<button class="btn-icon btn-secondary" style="color: var(--danger)" onclick=\'prepareDelete(' + JSON.stringify(p) + ')\' title="Supprimer">🗑️</button>' +
                                    '</div></td>';
                    tbody.appendChild(row);
                });
            } else {
                tbody.innerHTML = '<tr><td colspan="5" style="text-align:center; padding: 2rem; color: var(--text-muted)">Aucun approvisionnement trouvé.</td></tr>';
            }
        }

        // Prepare Edit
        function prepareEdit(p) {
            document.getElementById('edit-id').value = p.n_appro;
            document.getElementById('edit-n_frs').value = p.n_frs;
            document.getElementById('edit-n_produit').value = p.n_produit;
            document.getElementById('edit-qteentree').value = p.qteentree;
            openModal('edit-modal');
        }

        // Prepare Delete
        function prepareDelete(p) {
            document.getElementById('delete-id').value = p.n_appro;
            openModal('delete-modal');
        }

        // Submit Add
        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const data = {
                n_frs: document.getElementById('n_frs').value,
                n_produit: document.getElementById('n_produit').value,
                qteentree: document.getElementById('qteentree').value
            };
            const result = await postData('provisioning', data);
            if (result) {
                closeModal('add-modal');
                document.getElementById('add-form').reset();
                loadData();
            }
        });

        // Submit Edit
        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const id = document.getElementById('edit-id').value;
            const data = {
                n_appro: id,
                n_frs: document.getElementById('edit-n_frs').value,
                n_produit: document.getElementById('edit-n_produit').value,
                qteentree: document.getElementById('edit-qteentree').value
            };
            const result = await postData('provisioning/update', data);
            if (result) {
                closeModal('edit-modal');
                loadData();
            }
        });

        // Submit Delete
        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const id = document.getElementById('delete-id').value;
            const result = await postData('provisioning/delete', { n_appro: id });
            if (result) {
                closeModal('delete-modal');
                loadData();
            }
        });

        document.addEventListener('DOMContentLoaded', loadData);
    </script>
</body>
</html>
