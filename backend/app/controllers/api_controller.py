from flask import Blueprint, request, jsonify
from app.models.models import db, Product, Supplier, Provisioning, Audit, User, set_current_user
from sqlalchemy import text, func

api_bp = Blueprint('api', __name__)

@api_bp.route('/login', methods=['POST'])
def login():
    data = request.json
    username = data.get('username')
    password = data.get('password')
    
    user = User.query.filter_by(username=username, password=password).first()
    if user:
        return jsonify(user.to_dict())
    return jsonify({"error": "Identifiants invalides"}), 401

@api_bp.route('/register', methods=['POST'])
def register():
    data = request.json
    username = data.get('username')
    password = data.get('password')
    role = data.get('role', 'client')
    
    # Validate role
    if role not in ['client', 'superviseur']:
        return jsonify({"error": "Rôle invalide"}), 400
    
    # Check if username exists
    if User.query.filter_by(username=username).first():
        return jsonify({"error": "Cet utilisateur existe déjà"}), 400
    
    new_user = User(username=username, password=password, role=role)
    db.session.add(new_user)
    db.session.commit()
    
    return jsonify(new_user.to_dict()), 201

@api_bp.route('/products', methods=['GET', 'POST'])
def manage_products():
    if request.method == 'POST':
        data = request.json
        # Set current user for audit trigger
        current_user = data.get('current_user', 'system')
        set_current_user(current_user)
        
        new_prod = Product(design=data.get('design'), stock=data.get('stock', 0))
        db.session.add(new_prod)
        db.session.commit()
        return jsonify(new_prod.to_dict()), 201
    products = Product.query.all()
    return jsonify([p.to_dict() for p in products])

@api_bp.route('/products/update', methods=['POST'])
def update_product():
    data = request.json
    current_user = data.get('current_user', 'system')
    set_current_user(current_user)
    
    prod = Product.query.get(data.get('n_produit'))
    if prod:
        prod.design = data.get('design')
        prod.stock = data.get('stock')
        db.session.commit()
        return jsonify(prod.to_dict())
    return jsonify({"error": "Product not found"}), 404

@api_bp.route('/products/delete', methods=['POST'])
def delete_product():
    data = request.json
    current_user = data.get('current_user', 'system')
    set_current_user(current_user)
    
    prod = Product.query.get(data.get('n_produit'))
    if prod:
        db.session.delete(prod)
        db.session.commit()
        return jsonify({"message": "Product deleted"})
    return jsonify({"error": "Product not found"}), 404

@api_bp.route('/suppliers', methods=['GET', 'POST'])
def manage_suppliers():
    if request.method == 'POST':
        data = request.json
        new_sup = Supplier(nom=data.get('nom'))
        db.session.add(new_sup)
        db.session.commit()
        return jsonify(new_sup.to_dict()), 201
    suppliers = Supplier.query.all()
    return jsonify([s.to_dict() for s in suppliers])

@api_bp.route('/suppliers/update', methods=['POST'])
def update_supplier():
    data = request.json
    sup = Supplier.query.get(data.get('n_frs'))
    if sup:
        sup.nom = data.get('nom')
        db.session.commit()
        return jsonify(sup.to_dict())
    return jsonify({"error": "Supplier not found"}), 404

@api_bp.route('/suppliers/delete', methods=['POST'])
def delete_supplier():
    data = request.json
    sup = Supplier.query.get(data.get('n_frs'))
    if sup:
        db.session.delete(sup)
        db.session.commit()
        return jsonify({"message": "Supplier deleted"})
    return jsonify({"error": "Supplier not found"}), 404

@api_bp.route('/provisioning', methods=['GET', 'POST'])
def manage_provisioning():
    if request.method == 'POST':
        data = request.json
        current_user = data.get('current_user', 'system')
        set_current_user(current_user)
        
        new_appo = Provisioning(
            n_frs=data.get('n_frs'),
            n_produit=data.get('n_produit'),
            qteentree=data.get('qteentree')
        )
        db.session.add(new_appo)
        db.session.commit()
        return jsonify(new_appo.to_dict()), 201
    
    provisioning = Provisioning.query.all()
    return jsonify([p.to_dict() for p in provisioning])

@api_bp.route('/provisioning/update', methods=['POST'])
def update_provisioning():
    data = request.json
    current_user = data.get('current_user', 'system')
    set_current_user(current_user)
    
    appo = Provisioning.query.get(data.get('n_appro'))
    if appo:
        appo.n_frs = data.get('n_frs')
        appo.n_produit = data.get('n_produit')
        appo.qteentree = data.get('qteentree')
        db.session.commit()
        return jsonify(appo.to_dict())
    return jsonify({"error": "Provisioning not found"}), 404

@api_bp.route('/provisioning/delete', methods=['POST'])
def delete_provisioning():
    data = request.json
    current_user = data.get('current_user', 'system')
    set_current_user(current_user)
    
    appo = Provisioning.query.get(data.get('n_appro'))
    if appo:
        db.session.delete(appo)
        db.session.commit()
        return jsonify({"message": "Provisioning deleted"})
    return jsonify({"error": "Provisioning not found"}), 404

@api_bp.route('/audit', methods=['GET'])
def get_audit_logs():
    logs = Audit.query.order_by(Audit.date_mise_a_jour.desc()).all()
    
    summary = {
        'total_insertions': Audit.query.filter_by(type_action='INSERT').count(),
        'total_modifications': Audit.query.filter_by(type_action='UPDATE').count(),
        'total_deletions': Audit.query.filter_by(type_action='DELETE').count()
    }
    
    return jsonify({
        'logs': [l.to_dict() for l in logs],
        'summary': summary
    })

@api_bp.route('/supervisor/stats', methods=['GET'])
def get_supervisor_stats():
    # Min, Max, Total and Total per product
    total_stock = db.session.query(func.sum(Product.stock)).scalar() or 0
    max_stock = db.session.query(func.max(Product.stock)).scalar() or 0
    min_stock = db.session.query(func.min(Product.stock)).scalar() or 0
    
    product_stats = db.session.query(Product.design, Product.stock).all()
    
    return jsonify({
        'total_stock': total_stock,
        'max_stock': max_stock,
        'min_stock': min_stock,
        'product_stats': [{'design': p[0], 'stock': p[1]} for p in product_stats]
    })
