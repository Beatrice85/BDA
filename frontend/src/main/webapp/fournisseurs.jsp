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
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="width: 32px; height: 32px; background: var(--primary-color); border-radius: 8px; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold;">S</div>
            <h2>StockPro</h2>
        </div>
        <nav class="sidebar-nav">
            <ul>
                <li><a href="index.jsp"><span>🏠</span> Dashboard</a></li>
                <li><a href="produits.jsp"><span>📦</span> Produits</a></li>
                <li class="active"><a href="fournisseurs.jsp"><span>🤝</span> Fournisseurs</a></li>
                <li><a href="approvisionnement.jsp"><span>📥</span> Approvisionnement</a></li>
                <li><a href="audit.jsp"><span>📜</span> Audit Logs</a></li>
            </ul>
        </nav>
        <div class="sidebar-footer"><p>System Version 2.1</p></div>
    </div>

    <div class="main-wrapper">
        <header class="navbar">
            <div class="navbar-brand"><h1>Gestion des Fournisseurs</h1></div>
            <div class="user-info">
                <button onclick="openModal('add-modal')" style="padding: 0.5rem 1rem;">+ Nouveau Fournisseur</button>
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
                                <th>Actions</th>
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

    <!-- Add Supplier Modal -->
    <div id="add-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Ajouter un Fournisseur</h3>
                <button class="close-modal" onclick="closeModal('add-modal')">&times;</button>
            </div>
            <form id="add-form">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="nom">Nom du Fournisseur</label>
                        <input type="text" id="nom" placeholder="Nom de l'entreprise" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" onclick="closeModal('add-modal')">Annuler</button>
                    <button type="submit">Enregistrer le fournisseur</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Supplier Modal -->
    <div id="edit-modal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Modifier le Fournisseur</h3>
                <button class="close-modal" onclick="closeModal('edit-modal')">&times;</button>
            </div>
            <form id="edit-form">
                <input type="hidden" id="edit-id">
                <div class="modal-body">
                    <div class="form-group">
                        <label for="edit-nom">Nom du Fournisseur</label>
                        <input type="text" id="edit-nom" required>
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
                <p>Êtes-vous sûr de vouloir supprimer ce fournisseur ? Cette action est irréversible.</p>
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

        async function loadSuppliers() {
            const suppliers = await fetchData('suppliers');
            const tbody = document.getElementById('supplier-table-body');
            tbody.innerHTML = '';
            if (suppliers && suppliers.length > 0) {
                suppliers.forEach(s => {
                    const row = document.createElement('tr');
                    row.innerHTML = '<td><strong>#' + s.n_frs + '</strong></td>' +
                                    '<td>' + s.nom + '</td>' +
                                    '<td><span style="color: var(--success); font-weight: 600;">Vérifié</span></td>' +
                                    '<td><div class="actions">' +
                                        '<button class="btn-icon btn-secondary" onclick=\'prepareEdit(' + JSON.stringify(s) + ')\' title="Modifier">✏️</button>' +
                                        '<button class="btn-icon btn-secondary" style="color: var(--danger)" onclick=\'prepareDelete(' + JSON.stringify(s) + ')\' title="Supprimer">🗑️</button>' +
                                    '</div></td>';
                    tbody.appendChild(row);
                });
            } else {
                tbody.innerHTML = '<tr><td colspan="4" style="text-align:center; padding: 2rem; color: var(--text-muted)">Aucun fournisseur trouvé.</td></tr>';
            }
        }

        // Prepare Edit
        function prepareEdit(s) {
            document.getElementById('edit-id').value = s.n_frs;
            document.getElementById('edit-nom').value = s.nom;
            openModal('edit-modal');
        }

        // Prepare Delete
        function prepareDelete(s) {
            document.getElementById('delete-id').value = s.n_frs;
            document.getElementById('delete-item-name').innerText = s.nom;
            openModal('delete-modal');
        }

        // Submit Add
        document.getElementById('add-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const data = { nom: document.getElementById('nom').value };
            const result = await postData('suppliers', data);
            if (result) {
                closeModal('add-modal');
                document.getElementById('add-form').reset();
                loadSuppliers();
            }
        });

        // Submit Edit
        document.getElementById('edit-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const id = document.getElementById('edit-id').value;
            const data = {
                n_frs: id,
                nom: document.getElementById('edit-nom').value
            };
            const result = await postData('suppliers/update', data);
            if (result) {
                closeModal('edit-modal');
                loadSuppliers();
            }
        });

        // Submit Delete
        document.getElementById('confirm-delete-btn').addEventListener('click', async () => {
            const id = document.getElementById('delete-id').value;
            const result = await postData('suppliers/delete', { n_frs: id });
            if (result) {
                closeModal('delete-modal');
                loadSuppliers();
            }
        });

        document.addEventListener('DOMContentLoaded', loadSuppliers);
    </script>
</body>
</html>
