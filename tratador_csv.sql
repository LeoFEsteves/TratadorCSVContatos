/*Permissão necessária */
/*SET GLOBAL local_infile = 1; */

CREATE DATABASE IF NOT EXISTS unfy;
USE unfy;

CREATE TABLE IF NOT EXISTS clientesDesformatados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome_desformatado VARCHAR(255),
    email_desformatado VARCHAR(255),
    instagram_desformatado VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS telefonesDesformatados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    telefone_desformatado VARCHAR(255),
    cliente_desformatado_id INT NOT NULL,
    
    CONSTRAINT fk_tel_desf_cliente
        FOREIGN KEY (cliente_desformatado_id)
        REFERENCES clientesDesformatados(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    arrobaInstagram VARCHAR(30),
    email VARCHAR(254) UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS telefones (
    id_telefone INT AUTO_INCREMENT PRIMARY KEY,
    telefone VARCHAR(11) UNIQUE,
    ddi VARCHAR(3),
    ddd VARCHAR(2),
    cliente_id INT NOT NULL,

    CONSTRAINT fk_telefones_clientes
        FOREIGN KEY (cliente_id)
        REFERENCES clientes(id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;


DELIMITER %%

CREATE PROCEDURE tratar_csv()
BEGIN
    UPDATE clientesDesformatados
    SET
        email_desformatado = LOWER(TRIM(email_desformatado)),
        instagram_desformatado = LOWER(TRIM(REPLACE(instagram_desformatado, '@', '')));

    UPDATE telefonesDesformatados
    SET telefone_desformatado = REGEXP_REPLACE(telefone_desformatado, '[^0-9]', '');

    INSERT INTO clientes (arrobaInstagram, email)
    SELECT DISTINCT
        instagram_desformatado,
        email_desformatado
    FROM clientesDesformatados
    WHERE email_desformatado IS NOT NULL
      AND email_desformatado <> '';

    INSERT INTO telefones (telefone, ddi, ddd, cliente_id)
    SELECT
        SUBSTRING(t.telefone_desformatado, 3),
        '55',
        SUBSTRING(t.telefone_desformatado, 1, 2),
        c.id_cliente
    FROM telefonesDesformatados t
    JOIN clientesDesformatados cd ON cd.id = t.cliente_desformatado_id
    JOIN clientes c ON c.email = cd.email_desformatado
    WHERE LENGTH(t.telefone_desformatado) >= 10;
END %%

DELIMITER ;

