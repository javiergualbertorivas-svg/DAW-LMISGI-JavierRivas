-- ==========================================
-- EJERCICIO 1: CREACIÓN DE TABLAS Y RESTRICCIONES
-- ==========================================
CREATE DATABASE IF NOT EXISTS gimnasio;
USE gimnasio;

DROP TABLE IF EXISTS RENT;
DROP TABLE IF EXISTS CLIENT;
DROP TABLE IF EXISTS EQUIPMENT;

CREATE TABLE CLIENT (
    client_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    registration_date DATE NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    CONSTRAINT pk_client PRIMARY KEY (client_id),
    CONSTRAINT uk_client_email UNIQUE (email)
);

CREATE TABLE EQUIPMENT (
    equipment_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    category VARCHAR(20) NOT NULL,
    availability BOOLEAN NOT NULL DEFAULT TRUE,
    quantity INT NOT NULL,
    CONSTRAINT pk_equipment PRIMARY KEY (equipment_id),
    CONSTRAINT ck_equipment_quantity CHECK (quantity > 0),
    CONSTRAINT ck_equipment_category CHECK (category IN ('Free Weight', 'Cardio', 'Strength'))
);

CREATE TABLE RENT (
    rent_id INT AUTO_INCREMENT,
    client_id INT NOT NULL,
    equipment_id INT NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NULL,
    CONSTRAINT pk_rent PRIMARY KEY (rent_id),
    CONSTRAINT fk_rent_client FOREIGN KEY (client_id) REFERENCES CLIENT(client_id),
    CONSTRAINT fk_rent_equipment FOREIGN KEY (equipment_id) REFERENCES EQUIPMENT(equipment_id)
);

-- ==========================================
-- EJERCICIO 2: MODIFICACIONES DDL Y DCL
-- ==========================================
USE gimnasio;

-- 1. Campo tier en EQUIPMENT (Free, Normal, Premium)
ALTER TABLE EQUIPMENT
ADD COLUMN tier VARCHAR(10) NOT NULL,
ADD CONSTRAINT ck_equipment_tier CHECK (tier IN ('Free', 'Normal', 'Premium'));

-- 2. Cantidad >= 3 en EQUIPMENT
ALTER TABLE EQUIPMENT
ADD CONSTRAINT ck_equipment_quantity_min CHECK (quantity >= 3);

-- 3. Fecha de registro posterior al 13 de marzo de 2026 en CLIENT
ALTER TABLE CLIENT
ADD CONSTRAINT ck_client_reg_date CHECK (registration_date > '2026-03-13');

-- 4. Hora de inicio entre 6:00 AM y 9:00 PM en RENT
ALTER TABLE RENT
ADD CONSTRAINT ck_rent_start_time CHECK (TIME(start_date) BETWEEN '06:00:00' AND '21:00:00');

-- 5. Eliminar la restricción anterior sobre cantidad
ALTER TABLE EQUIPMENT
DROP CHECK ck_equipment_quantity_min;

-- 6. Eliminar columna phone_number de CLIENT
ALTER TABLE CLIENT
DROP COLUMN phone_number;

-- 7. Dos equipamientos no pueden tener el mismo nombre
ALTER TABLE EQUIPMENT
ADD CONSTRAINT uk_equipment_name UNIQUE (name);

-- 8. Cambiar clave primaria de RENT a la combinación de identificadores
ALTER TABLE RENT DROP FOREIGN KEY fk_rent_client;
ALTER TABLE RENT DROP FOREIGN KEY fk_rent_equipment;
ALTER TABLE RENT MODIFY COLUMN rent_id INT NOT NULL;
ALTER TABLE RENT
DROP PRIMARY KEY,
ADD CONSTRAINT pk_rent_composite PRIMARY KEY (rent_id, client_id, equipment_id);
ALTER TABLE RENT
ADD CONSTRAINT fk_rent_client FOREIGN KEY (client_id) REFERENCES CLIENT(client_id),
ADD CONSTRAINT fk_rent_equipment FOREIGN KEY (equipment_id) REFERENCES EQUIPMENT(equipment_id);

-- 9. Índice único para validar un equipamiento en uso a la vez por cliente
CREATE UNIQUE INDEX uq_client_active_rent
ON RENT (client_id, end_date);

-- 10. Renombrar tabla CLIENT a MEMBER
RENAME TABLE CLIENT TO MEMBER;

-- 11. Eliminar tabla RENT
DROP TABLE RENT;

-- 12. Crear usuario y dar privilegios SELECT e INSERT sobre EQUIPMENT
DROP USER IF EXISTS 'tu_nombre'@'localhost';
CREATE USER 'tu_nombre'@'localhost' IDENTIFIED BY 'tu_contraseña';
GRANT SELECT, INSERT ON gimnasio.EQUIPMENT TO 'tu_nombre'@'localhost';
FLUSH PRIVILEGES;