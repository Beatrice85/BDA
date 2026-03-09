-- Triggers for bda_stock database

-- Function to update stock in produit table
CREATE OR REPLACE FUNCTION fn_update_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE produit 
        SET stock = stock + NEW.qteentree 
        WHERE n_produit = NEW.n_produit;
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE produit 
        SET stock = stock - OLD.qteentree + NEW.qteentree 
        WHERE n_produit = NEW.n_produit;
    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE produit 
        SET stock = stock - OLD.qteentree 
        WHERE n_produit = OLD.n_produit;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger: trg_update_stock
DROP TRIGGER IF EXISTS trg_update_stock ON approvisionnement;
CREATE TRIGGER trg_update_stock
AFTER INSERT OR UPDATE OR DELETE ON approvisionnement
FOR EACH ROW EXECUTE FUNCTION fn_update_stock();

-- Function for audit_approvisionnement
CREATE OR REPLACE FUNCTION fn_audit_approvisionnement()
RETURNS TRIGGER AS $$
DECLARE
    v_design VARCHAR(100);
    v_user VARCHAR(50);
BEGIN
    -- Get user from session variable or default to 'system'
    BEGIN
        v_user := current_setting('app.current_user');
    EXCEPTION WHEN OTHERS THEN
        v_user := 'system';
    END;

    IF (TG_OP = 'INSERT') THEN
        SELECT design INTO v_design FROM produit WHERE n_produit = NEW.n_produit;
        INSERT INTO audit_approvisionnement (type_action, nom_design, qteentree_ancien, qteentree_nouv, utilisateur)
        VALUES ('INSERT', v_design, NULL, NEW.qteentree, v_user);
    ELSIF (TG_OP = 'UPDATE') THEN
        SELECT design INTO v_design FROM produit WHERE n_produit = NEW.n_produit;
        INSERT INTO audit_approvisionnement (type_action, nom_design, qteentree_ancien, qteentree_nouv, utilisateur)
        VALUES ('UPDATE', v_design, OLD.qteentree, NEW.qteentree, v_user);
    ELSIF (TG_OP = 'DELETE') THEN
        SELECT design INTO v_design FROM produit WHERE n_produit = OLD.n_produit;
        INSERT INTO audit_approvisionnement (type_action, nom_design, qteentree_ancien, qteentree_nouv, utilisateur)
        VALUES ('DELETE', v_design, OLD.qteentree, NULL, v_user);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger: trg_audit_approvisionnement
DROP TRIGGER IF EXISTS trg_audit_approvisionnement ON approvisionnement;
CREATE TRIGGER trg_audit_approvisionnement
AFTER INSERT OR UPDATE OR DELETE ON approvisionnement
FOR EACH ROW EXECUTE FUNCTION fn_audit_approvisionnement();
