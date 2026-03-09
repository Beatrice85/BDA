from app import db
from datetime import datetime
from sqlalchemy import text

class Supplier(db.Model):
    __tablename__ = 'fournisseur'
    n_frs = db.Column(db.Integer, primary_key=True)
    nom = db.Column(db.String(100), nullable=False)

    def to_dict(self):
        return {'n_frs': self.n_frs, 'nom': self.nom}

class Product(db.Model):
    __tablename__ = 'produit'
    n_produit = db.Column(db.Integer, primary_key=True)
    design = db.Column(db.String(100), nullable=False)
    stock = db.Column(db.Integer, default=0)

    def to_dict(self):
        return {'n_produit': self.n_produit, 'design': self.design, 'stock': self.stock}

class Provisioning(db.Model):
    __tablename__ = 'approvisionnement'
    n_appro = db.Column(db.Integer, primary_key=True)
    n_frs = db.Column(db.Integer, db.ForeignKey('fournisseur.n_frs'))
    n_produit = db.Column(db.Integer, db.ForeignKey('produit.n_produit'))
    qteentree = db.Column(db.Integer, nullable=False)

    def to_dict(self):
        return {
            'n_appro': self.n_appro,
            'n_frs': self.n_frs,
            'n_produit': self.n_produit,
            'qteentree': self.qteentree
        }

class User(db.Model):
    __tablename__ = 'utilisateur'
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(50), unique=True, nullable=False)
    password = db.Column(db.String(100), nullable=False)
    role = db.Column(db.String(20), nullable=False)

    def to_dict(self):
        return {'id': self.id, 'username': self.username, 'role': self.role}

class Audit(db.Model):
    __tablename__ = 'audit_approvisionnement'
    id = db.Column(db.Integer, primary_key=True)
    type_action = db.Column(db.String(10), nullable=False)
    date_mise_a_jour = db.Column(db.DateTime, default=datetime.utcnow)
    nom_design = db.Column(db.String(100))
    qteentree_ancien = db.Column(db.Integer)
    qteentree_nouv = db.Column(db.Integer)
    utilisateur = db.Column(db.String(50))

    def to_dict(self):
        return {
            'id': self.id,
            'type_action': self.type_action,
            'date_mise_a_jour': self.date_mise_a_jour.isoformat(),
            'nom_design': self.nom_design,
            'qteentree_ancien': self.qteentree_ancien,
            'qteentree_nouv': self.qteentree_nouv,
            'utilisateur': self.utilisateur
        }

def set_current_user(username):
    """Sets the current user in the PostgreSQL session for triggers."""
    db.session.execute(text(f"SET LOCAL \"app.current_user\" = '{username}'"))
