-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers

-- Requires a database owner or superuser with CREATEROLE in a practice database.
CREATE SCHEMA q52;
SET search_path TO q52;
CREATE TABLE product(product_id INT PRIMARY KEY,name VARCHAR(60) NOT NULL,
 stock INT NOT NULL CHECK(stock>=0),price NUMERIC(10,2) NOT NULL CHECK(price>=0));
CREATE TABLE product_audit(audit_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 product_id INT NOT NULL,operation VARCHAR(10) NOT NULL,
 old_stock INT,new_stock INT,old_price NUMERIC(10,2),new_price NUMERIC(10,2),
 changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,changed_by TEXT NOT NULL);
-- SECURITY DEFINER permits writing audit records without granting managers direct
-- audit INSERT/UPDATE/DELETE. Explicit search path and qualified table prevent
-- object substitution. Use effective SET ROLE name, otherwise session user.
CREATE FUNCTION audit_product() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,q52 AS $$
DECLARE actor TEXT:=CASE WHEN current_setting('role',true) IS NULL OR
 current_setting('role',true)='none' THEN session_user::TEXT ELSE current_setting('role',true) END;
BEGIN
 IF TG_OP='DELETE' THEN
  INSERT INTO q52.product_audit(product_id,operation,old_stock,new_stock,old_price,new_price,changed_by)
  VALUES(OLD.product_id,TG_OP,OLD.stock,NULL,OLD.price,NULL,actor);
  RETURN OLD;
 ELSIF OLD.stock IS DISTINCT FROM NEW.stock OR OLD.price IS DISTINCT FROM NEW.price THEN
  INSERT INTO q52.product_audit(product_id,operation,old_stock,new_stock,old_price,new_price,changed_by)
  VALUES(OLD.product_id,TG_OP,OLD.stock,NEW.stock,OLD.price,NEW.price,actor);
 END IF;
 RETURN NEW;
END $$;
REVOKE EXECUTE ON FUNCTION audit_product() FROM PUBLIC;
CREATE TRIGGER product_changes AFTER UPDATE OF stock,price OR DELETE ON product
 FOR EACH ROW EXECUTE FUNCTION audit_product();
INSERT INTO product VALUES (1,'Keyboard',15,1000),(2,'Mouse',25,400),(3,'Notebook',40,100);
-- Roles: administrator (manage inventory and inspect audit); manager
-- (read stock and update only price/stock); auditor (read audit only).
CREATE ROLE dbms_admin NOLOGIN;
CREATE ROLE inventory_manager NOLOGIN;
CREATE ROLE read_only_auditor NOLOGIN;
REVOKE ALL ON SCHEMA q52 FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA q52 FROM PUBLIC;
GRANT USAGE ON SCHEMA q52 TO dbms_admin,inventory_manager,read_only_auditor;
GRANT SELECT,INSERT,UPDATE,DELETE ON product TO dbms_admin;
GRANT SELECT ON product_audit TO dbms_admin,read_only_auditor;
GRANT SELECT ON product TO inventory_manager;
GRANT UPDATE(stock,price) ON product TO inventory_manager;
SET ROLE inventory_manager;
UPDATE q52.product SET stock=12,price=1100 WHERE product_id=1;
UPDATE q52.product SET price=450 WHERE product_id=2;
-- Negative permission test.
DO $$
BEGIN
 BEGIN
  DELETE FROM q52.product WHERE product_id=3;
  RAISE EXCEPTION 'Manager unexpectedly allowed to delete';
 EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'Manager DELETE denied.';
 END;
 BEGIN
  DELETE FROM q52.product_audit;
  RAISE EXCEPTION 'Manager unexpectedly allowed to delete audit records';
 EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'Manager audit DELETE denied.';
 END;
END $$;
RESET ROLE;
SET ROLE dbms_admin;
DELETE FROM q52.product WHERE product_id=3;
RESET ROLE;
SET ROLE read_only_auditor;
SELECT audit_id,product_id,operation,old_stock,new_stock,old_price,new_price,changed_at,changed_by
FROM q52.product_audit ORDER BY audit_id;
DO $$
BEGIN
 BEGIN
  UPDATE q52.product_audit SET changed_by='fake';
  RAISE EXCEPTION 'Auditor unexpectedly allowed to write';
 EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'Auditor UPDATE denied.';
 END;
END $$;
RESET ROLE;
SELECT * FROM product ORDER BY product_id;
