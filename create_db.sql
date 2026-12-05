--
-- Autor: David Ruiz
-- Fecha: Octubre de 2026
-- Descripción: script para crear el esquema de la BD
--

DROP DATABASE IF EXISTS shows_db;
CREATE DATABASE shows_db;
USE shows_db;

-- Crear la tabla TiposEspectáculos
CREATE OR REPLACE TABLE show_types (
    show_type_id INT AUTO_INCREMENT,
    type_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (show_type_id)
);

-- Crear la tabla zonas
CREATE OR REPLACE TABLE areas (
    area_id INT AUTO_INCREMENT,
    area_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (area_id)
);

-- Crear la tabla precios
CREATE OR REPLACE TABLE prices (
    price_id INT AUTO_INCREMENT,
    area_id INT NOT NULL,
    show_type_id INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (price_id),
    FOREIGN KEY (area_id) REFERENCES areas(area_id),
    FOREIGN KEY (show_type_id) REFERENCES show_types(show_type_id),
    CONSTRAINT uq_prices_area_show_type UNIQUE (area_id, show_type_id),
    CONSTRAINT ck_prices_nonnegative CHECK (price >= 0)
);

-- Crear la tabla localidades
CREATE OR REPLACE TABLE seats (
    seat_id INT AUTO_INCREMENT,
    area_id INT NOT NULL,
    seat_row INT NOT NULL,
    seat_number INT NOT NULL,
    PRIMARY KEY (seat_id),
    FOREIGN KEY (area_id) REFERENCES areas(area_id) ON DELETE CASCADE,
    CONSTRAINT uq_seats_area_row_number UNIQUE (area_id, seat_row, seat_number)
);

-- Crear la tabla Espectáculos
CREATE OR REPLACE TABLE shows (
    show_id INT AUTO_INCREMENT,
    show_type_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description VARCHAR(255) NOT NULL,
    duration DECIMAL(3, 1) NOT NULL, -- horas
    PRIMARY KEY (show_id),
    FOREIGN KEY (show_type_id) REFERENCES show_types(show_type_id) ON DELETE CASCADE
);

-- Crear la tabla representaciones
CREATE OR REPLACE TABLE performances (
    performance_id INT AUTO_INCREMENT,
    show_id INT NOT NULL,
    start_datetime DATETIME NOT NULL,
    PRIMARY KEY (performance_id),
    FOREIGN KEY (show_id) REFERENCES shows(show_id) ON DELETE CASCADE,
    CONSTRAINT uq_performances_show_start UNIQUE (show_id, start_datetime)
);

-- Crear la tabla entradas
CREATE OR REPLACE TABLE tickets (
    ticket_id INT AUTO_INCREMENT,
    performance_id INT NOT NULL,
    seat_id INT NOT NULL,
    purchase_datetime DATETIME NOT NULL,
    channel VARCHAR(255) NOT NULL,
    purchase_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (ticket_id),
    FOREIGN KEY (performance_id) REFERENCES performances(performance_id),
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id),
    CONSTRAINT uq_tickets_performance_seat UNIQUE (performance_id, seat_id),
    CONSTRAINT ck_tickets_channel CHECK (channel IN ('Web', 'Taquilla', 'Invitación')),
    CONSTRAINT ck_tickets_purchase_price CHECK (purchase_price >= 0),
    CONSTRAINT ck_tickets_rn02_invitation CHECK (channel <> 'Invitación' OR purchase_price = 0)
);
