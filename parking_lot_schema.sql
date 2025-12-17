-- ============================================
-- SISTEMA DE GESTION DE PARQUEADERO
-- Base de Datos Normalizada (1FN, 2FN, 3FN)
-- ============================================

DROP DATABASE IF EXISTS parking_lot_db;
CREATE DATABASE parking_lot_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parking_lot_db;

-- ============================================
-- TABLAS DE CATALOGO (Normalizadas)
-- ============================================

CREATE TABLE tipos_documento (
    id_tipo_documento INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE tipos_usuario (
    id_tipo_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE marcas (
    id_marca INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE modelos (
    id_modelo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    id_marca INT NOT NULL,
    FOREIGN KEY (id_marca) REFERENCES marcas(id_marca),
    UNIQUE KEY unique_modelo_marca (nombre, id_marca)
) ENGINE=InnoDB;

CREATE TABLE colores (
    id_color INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE tipos_incidencia (
    id_tipo_incidencia INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(200)
) ENGINE=InnoDB;

CREATE TABLE tipos_celda (
    id_tipo_celda INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(100)
) ENGINE=InnoDB;

-- ============================================
-- TABLAS PRINCIPALES
-- ============================================

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    id_tipo_documento INT NOT NULL,
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR(150) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    celular VARCHAR(20) NOT NULL,
    fotografia VARCHAR(255),
    id_tipo_usuario INT NOT NULL,
    contrasena VARCHAR(255),
    estado ENUM('activo', 'inactivo') DEFAULT 'activo',
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_tipo_documento) REFERENCES tipos_documento(id_tipo_documento),
    FOREIGN KEY (id_tipo_usuario) REFERENCES tipos_usuario(id_tipo_usuario),
    INDEX idx_numero_documento (numero_documento),
    INDEX idx_tipo_usuario (id_tipo_usuario)
) ENGINE=InnoDB;

CREATE TABLE vehiculos (
    id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    placa VARCHAR(10) NOT NULL UNIQUE,
    id_color INT NOT NULL,
    id_modelo INT NOT NULL,
    id_usuario INT NOT NULL,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_color) REFERENCES colores(id_color),
    FOREIGN KEY (id_modelo) REFERENCES modelos(id_modelo),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    INDEX idx_placa (placa),
    INDEX idx_propietario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE restricciones_pico_placa (
    id_restriccion INT AUTO_INCREMENT PRIMARY KEY,
    dia_semana ENUM('Lunes', 'Martes', 'Miercoles', 'Jueves', 'Viernes', 'Sabado', 'Domingo') NOT NULL,
    ultimo_digito_placa CHAR(1) NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE KEY unique_dia_digito (dia_semana, ultimo_digito_placa)
) ENGINE=InnoDB;

CREATE TABLE areas (
    id_area INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    piso INT NOT NULL,
    descripcion VARCHAR(200)
) ENGINE=InnoDB;

CREATE TABLE celdas (
    id_celda INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    id_tipo_celda INT NOT NULL,
    id_area INT NOT NULL,
    estado ENUM('disponible', 'ocupado') DEFAULT 'disponible',
    FOREIGN KEY (id_tipo_celda) REFERENCES tipos_celda(id_tipo_celda),
    FOREIGN KEY (id_area) REFERENCES areas(id_area),
    INDEX idx_estado (estado),
    INDEX idx_area (id_area)
) ENGINE=InnoDB;

CREATE TABLE puertas_acceso (
    id_puerta INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    ubicacion VARCHAR(100),
    activo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE entradas (
    id_entrada INT AUTO_INCREMENT PRIMARY KEY,
    id_vehiculo INT NOT NULL,
    id_puerta INT NOT NULL,
    id_celda INT,
    fecha_entrada DATETIME NOT NULL,
    FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    FOREIGN KEY (id_puerta) REFERENCES puertas_acceso(id_puerta),
    FOREIGN KEY (id_celda) REFERENCES celdas(id_celda),
    INDEX idx_fecha_entrada (fecha_entrada),
    INDEX idx_vehiculo_entrada (id_vehiculo)
) ENGINE=InnoDB;

CREATE TABLE salidas (
    id_salida INT AUTO_INCREMENT PRIMARY KEY,
    id_entrada INT NOT NULL,
    id_puerta INT NOT NULL,
    fecha_salida DATETIME NOT NULL,
    tiempo_permanencia INT COMMENT 'Tiempo en minutos',
    FOREIGN KEY (id_entrada) REFERENCES entradas(id_entrada),
    FOREIGN KEY (id_puerta) REFERENCES puertas_acceso(id_puerta),
    INDEX idx_fecha_salida (fecha_salida)
) ENGINE=InnoDB;

CREATE TABLE incidencias (
    id_incidencia INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    id_vehiculo INT NOT NULL,
    id_tipo_incidencia INT NOT NULL,
    fecha_incidencia DATETIME NOT NULL,
    descripcion TEXT,
    FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    FOREIGN KEY (id_tipo_incidencia) REFERENCES tipos_incidencia(id_tipo_incidencia),
    INDEX idx_fecha_incidencia (fecha_incidencia)
) ENGINE=InnoDB;

CREATE TABLE notificaciones (
    id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    mensaje TEXT NOT NULL,
    fecha_notificacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    leido BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    INDEX idx_usuario_notif (id_usuario),
    INDEX idx_leido (leido)
) ENGINE=InnoDB;

-- ============================================
-- INSERCION DE DATOS DE PRUEBA
-- ============================================

INSERT INTO tipos_documento (nombre, descripcion) VALUES
('Cedula de Ciudadania', 'Documento de identidad colombiano'),
('Cedula de Extranjeria', 'Documento para extranjeros residentes'),
('Pasaporte', 'Documento de viaje internacional'),
('Tarjeta de Identidad', 'Para menores de edad'),
('NIT', 'Numero de Identificacion Tributaria'),
('Registro Civil', 'Documento de nacimiento'),
('Permiso Especial', 'Permiso temporal'),
('DNI', 'Documento Nacional de Identidad'),
('Licencia de Conduccion', 'Documento de conducir'),
('Carnet Diplomatico', 'Para personal diplomatico'),
('PEP', 'Permiso Especial de Permanencia'),
('PPT', 'Permiso por Proteccion Temporal'),
('Salvoconducto', 'Documento temporal'),
('Visa', 'Permiso de ingreso al pais'),
('Pasaporte ONU', 'Para funcionarios ONU'),
('Carnet Consular', 'Documento consular'),
('Documento Provisional', 'Temporal mientras se expide definitivo'),
('Certificado Nacido Vivo', 'Para recien nacidos'),
('Pasaporte Diplomatico', 'Para diplomaticos'),
('Pasaporte Oficial', 'Para funcionarios gobierno');

INSERT INTO tipos_usuario (nombre, descripcion) VALUES
('Administrador', 'Control total del sistema'),
('Operador', 'Gestion de entradas y salidas'),
('Usuario', 'Usuario regular del parqueadero');

INSERT INTO marcas (nombre) VALUES
('Toyota'), ('Chevrolet'), ('Mazda'), ('Renault'), ('Nissan'),
('Honda'), ('Hyundai'), ('Kia'), ('Ford'), ('Volkswagen'),
('BMW'), ('Mercedes-Benz'), ('Audi'), ('Suzuki'), ('Mitsubishi'),
('Jeep'), ('Peugeot'), ('Fiat'), ('Subaru'), ('Volvo');

INSERT INTO modelos (nombre, id_marca) VALUES
('Corolla', 1), ('Prius', 1), ('RAV4', 1),
('Spark', 2), ('Onix', 2), ('Tracker', 2),
('CX-5', 3), ('Mazda 3', 3), ('Mazda 6', 3),
('Logan', 4), ('Sandero', 4), ('Duster', 4),
('Sentra', 5), ('Versa', 5), ('Kicks', 5),
('Civic', 6), ('Accord', 6), ('CR-V', 6),
('Tucson', 7), ('Elantra', 7), ('Santa Fe', 7),
('Sportage', 8), ('Rio', 8), ('Seltos', 8),
('Mustang', 9), ('Explorer', 9), ('Ranger', 9),
('Jetta', 10), ('Tiguan', 10), ('Amarok', 10);

INSERT INTO colores (nombre) VALUES
('Blanco'), ('Negro'), ('Gris'), ('Plata'), ('Rojo'),
('Azul'), ('Verde'), ('Amarillo'), ('Naranja'), ('Cafe'),
('Beige'), ('Dorado'), ('Bronce'), ('Violeta'), ('Rosado'),
('Turquesa'), ('Celeste'), ('Vino Tinto'), ('Gris Oscuro'), ('Perla');

INSERT INTO tipos_incidencia (nombre, descripcion) VALUES
('Rayon', 'Dano superficial en pintura'),
('Choque', 'Colision entre vehiculos'),
('Atropellamiento', 'Incidente con peaton'),
('Golpe contra muro', 'Impacto con estructura'),
('Robo', 'Sustraccion de objetos'),
('Vandalismo', 'Dano intencional'),
('Incendio', 'Fuego en vehiculo'),
('Derrame de liquidos', 'Fuga de fluidos'),
('Averia mecanica', 'Falla del vehiculo'),
('Llanta ponchada', 'Dano en neumatico'),
('Vidrio roto', 'Rotura de cristal'),
('Espejo danado', 'Dano en retrovisores'),
('Abolladura', 'Deformacion de carroceria'),
('Robo de placa', 'Sustraccion de matricula'),
('Robo de llantas', 'Sustraccion de neumaticos'),
('Bateria descargada', 'Falta de energia'),
('Bloqueo de celda', 'Vehiculo mal estacionado'),
('Fuga de combustible', 'Derrame de gasolina'),
('Dano electrico', 'Problema en sistema electrico'),
('Otro', 'Incidente no categorizado');

INSERT INTO tipos_celda (nombre, descripcion) VALUES
('Carro Estandar', 'Para automoviles regulares'),
('Moto Estandar', 'Para motocicletas'),
('Carro Grande', 'Para SUVs y camionetas'),
('Carro Compacto', 'Para vehiculos pequenos'),
('Moto Grande', 'Para motos de alto cilindraje'),
('Discapacitados', 'Espacio ampliado'),
('Electrico', 'Con punto de carga'),
('VIP', 'Espacio premium'),
('Visitantes', 'Para no residentes'),
('Carga/Descarga', 'Temporal para mercancia'),
('Bicicletas', 'Para ciclas'),
('Patinetas', 'Para scooters'),
('Embarazadas', 'Cercano a accesos'),
('Familia', 'Espacio amplio'),
('Ejecutivo', 'Zona preferencial'),
('Temporal', 'Uso por horas'),
('Mensual', 'Contrato mensual'),
('Anual', 'Contrato anual'),
('Compartido', 'Uso multiple'),
('Reservado', 'Asignacion fija');

INSERT INTO usuarios (id_tipo_documento, numero_documento, nombre_completo, email, celular, id_tipo_usuario, contrasena, estado) VALUES
(1, '1234567890', 'Carlos Rodriguez Admin', 'carlos.admin@parking.com', '3001234567', 1, 'admin123', 'activo'),
(1, '9876543210', 'Maria Lopez Operador', 'maria.oper@parking.com', '3009876543', 2, 'oper123', 'activo'),
(1, '1122334455', 'Juan Perez', 'juan.perez@email.com', '3101122334', 3, NULL, 'activo'),
(1, '5544332211', 'Ana Garcia', 'ana.garcia@email.com', '3205544332', 3, NULL, 'activo'),
(1, '6677889900', 'Luis Martinez', 'luis.martinez@email.com', '3106677889', 3, NULL, 'activo'),
(2, 'CE123456', 'Sophie Dubois', 'sophie.d@email.com', '3157891234', 3, NULL, 'activo'),
(1, '7788990011', 'Pedro Sanchez', 'pedro.sanchez@email.com', '3207788990', 3, NULL, 'activo'),
(1, '2233445566', 'Laura Fernandez', 'laura.f@email.com', '3152233445', 3, NULL, 'activo'),
(1, '3344556677', 'Diego Torres', 'diego.torres@email.com', '3103344556', 3, NULL, 'activo'),
(1, '4455667788', 'Carolina Ruiz', 'carolina.r@email.com', '3204455667', 3, NULL, 'activo'),
(3, 'PA987654', 'John Smith', 'john.smith@email.com', '3159876543', 3, NULL, 'activo'),
(1, '5566778899', 'Andres Gomez', 'andres.g@email.com', '3105566778', 3, NULL, 'activo'),
(1, '6677889911', 'Valentina Castro', 'valentina.c@email.com', '3206677889', 3, NULL, 'activo'),
(1, '7788990022', 'Santiago Vargas', 'santiago.v@email.com', '3157788990', 3, NULL, 'activo'),
(1, '8899001122', 'Isabella Moreno', 'isabella.m@email.com', '3108899001', 3, NULL, 'activo'),
(1, '9900112233', 'Mateo Herrera', 'mateo.h@email.com', '3209900112', 3, NULL, 'activo'),
(2, 'CE789012', 'Emma Wilson', 'emma.w@email.com', '3159012345', 3, NULL, 'activo'),
(1, '1011121314', 'Sofia Ramirez', 'sofia.r@email.com', '3101011121', 3, NULL, 'activo'),
(1, '1112131415', 'Sebastian Ortiz', 'sebastian.o@email.com', '3201112131', 3, NULL, 'activo'),
(1, '1213141516', 'Camila Jimenez', 'camila.j@email.com', '3151213141', 3, NULL, 'activo'),
(1, '1314151617', 'Daniel Rojas', 'daniel.r@email.com', '3101314151', 3, NULL, 'activo'),
(1, '1415161718', 'Gabriela Mendoza', 'gabriela.m@email.com', '3201415161', 3, NULL, 'activo'),
(1, '1516171819', 'Nicolas Silva', 'nicolas.s@email.com', '3151516171', 3, NULL, 'activo'),
(1, '1617181920', 'Mariana Parra', 'mariana.p@email.com', '3101617181', 3, NULL, 'activo'),
(1, '1718192021', 'Felipe Navarro', 'felipe.n@email.com', '3201718192', 3, NULL, 'activo');

INSERT INTO vehiculos (placa, id_color, id_modelo, id_usuario) VALUES
('ABC123', 1, 1, 3), ('DEF456', 2, 4, 4), ('GHI789', 3, 7, 5),
('JKL012', 4, 10, 6), ('MNO345', 5, 13, 7), ('PQR678', 6, 16, 8),
('STU901', 7, 19, 9), ('VWX234', 1, 22, 10), ('YZA567', 2, 25, 11),
('BCD890', 3, 28, 12), ('EFG123', 4, 2, 13), ('HIJ456', 5, 5, 14),
('KLM789', 6, 8, 15), ('NOP012', 7, 11, 16), ('QRS345', 1, 14, 17),
('TUV678', 2, 17, 18), ('WXY901', 3, 20, 19), ('ZAB234', 4, 23, 20),
('CDE567', 5, 26, 21), ('FGH890', 6, 29, 22), ('IJK123', 7, 3, 23),
('LMN456', 1, 6, 24), ('OPQ789', 2, 9, 25), ('RST012', 3, 12, 3),
('UVW345', 4, 15, 4), ('XYZ678', 5, 18, 5), ('AAA111', 6, 21, 6),
('BBB222', 7, 24, 7), ('CCC333', 1, 27, 8), ('DDD444', 2, 30, 9);

INSERT INTO restricciones_pico_placa (dia_semana, ultimo_digito_placa, activo) VALUES
('Lunes', '1', TRUE), ('Lunes', '2', TRUE),
('Martes', '3', TRUE), ('Martes', '4', TRUE),
('Miercoles', '5', TRUE), ('Miercoles', '6', TRUE),
('Jueves', '7', TRUE), ('Jueves', '8', TRUE),
('Viernes', '9', TRUE), ('Viernes', '0', TRUE),
('Lunes', '3', FALSE), ('Martes', '5', FALSE),
('Miercoles', '7', FALSE), ('Jueves', '9', FALSE),
('Viernes', '1', FALSE), ('Sabado', '2', FALSE),
('Sabado', '4', FALSE), ('Domingo', '6', FALSE),
('Domingo', '8', FALSE), ('Sabado', '0', FALSE);

INSERT INTO areas (nombre, piso, descripcion) VALUES
('Sotano 1 - Norte', -1, 'Primer nivel subterraneo zona norte'),
('Sotano 1 - Sur', -1, 'Primer nivel subterraneo zona sur'),
('Sotano 2 - Norte', -2, 'Segundo nivel subterraneo zona norte'),
('Sotano 2 - Sur', -2, 'Segundo nivel subterraneo zona sur'),
('Planta Baja - Este', 0, 'Nivel de calle zona este'),
('Planta Baja - Oeste', 0, 'Nivel de calle zona oeste'),
('Piso 1 - Norte', 1, 'Primer piso zona norte'),
('Piso 1 - Sur', 1, 'Primer piso zona sur'),
('Piso 2 - Norte', 2, 'Segundo piso zona norte'),
('Piso 2 - Sur', 2, 'Segundo piso zona sur'),
('Piso 3 - Norte', 3, 'Tercer piso zona norte'),
('Piso 3 - Sur', 3, 'Tercer piso zona sur'),
('Zona VIP', 0, 'Area premium planta baja'),
('Zona Motos', -1, 'Area exclusiva motocicletas'),
('Zona Discapacitados', 0, 'Espacios accesibles'),
('Zona Electricos', 0, 'Con cargadores'),
('Zona Visitantes', 1, 'Para no residentes'),
('Zona Ejecutiva', 2, 'Area preferencial'),
('Zona Temporal', 0, 'Rotacion rapida'),
('Zona Mensualidades', -1, 'Contratos mensuales');

INSERT INTO celdas (codigo, id_tipo_celda, id_area, estado) VALUES
('S1N-A01', 1, 1, 'disponible'), ('S1N-A02', 1, 1, 'disponible'), ('S1N-A03', 1, 1, 'ocupado'),
('S1N-A04', 1, 1, 'disponible'), ('S1N-A05', 1, 1, 'ocupado'), ('S1S-B01', 1, 2, 'disponible'),
('S1S-B02', 1, 2, 'ocupado'), ('S1S-B03', 1, 2, 'disponible'), ('S2N-C01', 1, 3, 'disponible'),
('S2N-C02', 1, 3, 'ocupado'), ('S2S-D01', 1, 4, 'disponible'), ('S2S-D02', 1, 4, 'disponible'),
('PB-E01', 1, 5, 'ocupado'), ('PB-E02', 1, 5, 'disponible'), ('PB-O01', 1, 6, 'disponible'),
('P1N-F01', 1, 7, 'ocupado'), ('P1N-F02', 1, 7, 'disponible'), ('P1S-G01', 1, 8, 'disponible'),
('P2N-H01', 1, 9, 'ocupado'), ('P2S-I01', 1, 10, 'disponible'), ('P3N-J01', 1, 11, 'disponible'),
('P3S-K01', 1, 12, 'ocupado'), ('VIP-01', 8, 13, 'disponible'), ('VIP-02', 8, 13, 'ocupado'),
('MOTO-01', 2, 14, 'disponible'), ('MOTO-02', 2, 14, 'ocupado'), ('MOTO-03', 2, 14, 'disponible'),
('DISC-01', 6, 15, 'disponible'), ('DISC-02', 6, 15, 'disponible'), ('ELEC-01', 7, 16, 'ocupado'),
('ELEC-02', 7, 16, 'disponible'), ('VIS-01', 9, 17, 'disponible'), ('VIS-02', 9, 17, 'ocupado'),
('EJEC-01', 15, 18, 'disponible'), ('EJEC-02', 15, 18, 'disponible'), ('TEMP-01', 16, 19, 'ocupado'),
('TEMP-02', 16, 19, 'disponible'), ('MENS-01', 17, 20, 'ocupado'), ('MENS-02', 17, 20, 'ocupado'),
('S1N-A06', 1, 1, 'disponible'), ('S1N-A07', 1, 1, 'disponible'), ('S1N-A08', 1, 1, 'disponible'),
('S1S-B04', 1, 2, 'disponible'), ('S1S-B05', 1, 2, 'disponible'), ('S2N-C03', 1, 3, 'disponible'),
('S2N-C04', 1, 3, 'disponible'), ('PB-E03', 1, 5, 'disponible'), ('PB-E04', 1, 5, 'disponible'),
('P1N-F03', 1, 7, 'disponible'), ('P2N-H02', 1, 9, 'disponible');

INSERT INTO puertas_acceso (nombre, ubicacion, activo) VALUES
('Puerta Principal Norte', 'Calle 100 con Carrera 15', TRUE),
('Puerta Principal Sur', 'Calle 99 con Carrera 15', TRUE),
('Puerta Lateral Este', 'Carrera 16 con Calle 100', TRUE),
('Puerta Lateral Oeste', 'Carrera 14 con Calle 100', TRUE),
('Puerta Sotano 1', 'Acceso subterraneo norte', TRUE),
('Puerta Sotano 2', 'Acceso subterraneo sur', TRUE),
('Puerta VIP', 'Acceso exclusivo zona premium', TRUE),
('Puerta Motos', 'Acceso motocicletas', TRUE),
('Puerta Emergencia Norte', 'Salida emergencia norte', TRUE),
('Puerta Emergencia Sur', 'Salida emergencia sur', TRUE),
('Puerta Peatonal 1', 'Acceso peatones norte', TRUE),
('Puerta Peatonal 2', 'Acceso peatones sur', TRUE),
('Puerta Carga', 'Acceso vehiculos carga', TRUE),
('Puerta Servicio', 'Acceso personal servicio', TRUE),
('Puerta Visitantes', 'Acceso temporal', TRUE),
('Puerta Ejecutiva', 'Acceso zona ejecutiva', TRUE),
('Puerta Nocturna', 'Acceso horario nocturno', TRUE),
('Puerta Automatica 1', 'Barrera automatica entrada', TRUE),
('Puerta Automatica 2', 'Barrera automatica salida', TRUE),
('Puerta Mantenimiento', 'Acceso personal tecnico', FALSE);

INSERT INTO entradas (id_vehiculo, id_puerta, id_celda, fecha_entrada) VALUES
(1, 1, 3, '2024-12-01 08:15:00'), (2, 1, 5, '2024-12-01 08:30:00'),
(3, 2, 7, '2024-12-01 09:00:00'), (4, 1, 10, '2024-12-01 09:15:00'),
(5, 3, 13, '2024-12-01 10:00:00'), (6, 1, 16, '2024-12-01 10:30:00'),
(7, 2, 19, '2024-12-01 11:00:00'), (8, 1, 22, '2024-12-01 11:30:00'),
(9, 1, 24, '2024-12-01 12:00:00'), (10, 4, 26, '2024-12-01 12:30:00'),
(11, 1, 30, '2024-12-02 08:00:00'), (12, 2, 33, '2024-12-02 08:20:00'),
(13, 1, 36, '2024-12-02 09:00:00'), (14, 1, 38, '2024-12-02 09:30:00'),
(15, 3, 39, '2024-12-02 10:00:00'), (16, 1, 3, '2024-12-03 08:15:00'),
(17, 2, 5, '2024-12-03 08:45:00'), (18, 1, 7, '2024-12-03 09:15:00'),
(19, 1, 10, '2024-12-03 10:00:00'), (20, 4, 13, '2024-12-03 10:30:00'),
(21, 1, 16, '2024-12-04 08:00:00'), (22, 1, 19, '2024-12-04 08:30:00'),
(23, 2, 22, '2024-12-04 09:00:00'), (24, 1, 24, '2024-12-04 09:30:00'),
(25, 1, 26, '2024-12-04 10:00:00'), (1, 3, 30, '2024-12-05 08:15:00'),
(2, 1, 33, '2024-12-05 08:45:00'), (3, 1, 36, '2024-12-05 09:15:00'),
(4, 2, 38, '2024-12-05 10:00:00'), (5, 1, 39, '2024-12-05 10:30:00'),
(6, 1, 3, '2024-12-06 08:00:00'), (7, 4, 5, '2024-12-06 08:30:00'),
(8, 1, 7, '2024-12-06 09:00:00'), (9, 1, 10, '2024-12-06 09:30:00'),
(10, 2, 13, '2024-12-06 10:00:00'), (11, 1, 16, '2024-12-07 08:15:00'),
(12, 1, 19, '2024-12-07 08:45:00'), (13, 3, 22, '2024-12-07 09:15:00'),
(14, 1, 24, '2024-12-07 10:00:00'), (15, 1, 26, '2024-12-07 10:30:00');

INSERT INTO salidas (id_entrada, id_puerta, fecha_salida, tiempo_permanencia) VALUES
(1, 2, '2024-12-01 17:30:00', 555), (2, 2, '2024-12-01 18:00:00', 570),
(3, 1, '2024-12-01 18:15:00', 555), (4, 2, '2024-12-01 17:45:00', 510),
(5, 3, '2024-12-01 19:00:00', 540), (6, 2, '2024-12-01 19:30:00', 540),
(7, 1, '2024-12-01 20:00:00', 540), (8, 2, '2024-12-01 20:30:00', 540),
(9, 2, '2024-12-01 21:00:00', 540), (10, 4, '2024-12-01 21:30:00', 540),
(11, 2, '2024-12-02 17:00:00', 540), (12, 1, '2024-12-02 17:30:00', 550),
(13, 2, '2024-12-02 18:00:00', 540), (14, 2, '2024-12-02 18:30:00', 540),
(15, 3, '2024-12-02 19:00:00', 540), (16, 2, '2024-12-03 17:15:00', 540),
(17, 1, '2024-12-03 17:45:00', 540), (18, 2, '2024-12-03 18:15:00', 540),
(19, 2, '2024-12-03 19:00:00', 540), (20, 4, '2024-12-03 19:30:00', 540),
(21, 2, '2024-12-04 17:00:00', 540), (22, 2, '2024-12-04 17:30:00', 540),
(23, 1, '2024-12-04 18:00:00', 540), (24, 2, '2024-12-04 18:30:00', 540),
(25, 2, '2024-12-04 19:00:00', 540), (26, 3, '2024-12-05 17:15:00', 540),
(27, 2, '2024-12-05 17:45:00', 540), (28, 2, '2024-12-05 18:15:00', 540),
(29, 1, '2024-12-05 19:00:00', 540), (30, 2, '2024-12-05 19:30:00', 540),
(31, 2, '2024-12-06 17:00:00', 540), (32, 4, '2024-12-06 17:30:00', 540),
(33, 2, '2024-12-06 18:00:00', 540), (34, 2, '2024-12-06 18:30:00', 540),
(35, 1, '2024-12-06 19:00:00', 540);

INSERT INTO incidencias (codigo, id_vehiculo, id_tipo_incidencia, fecha_incidencia, descripcion) VALUES
('INC-001', 1, 1, '2024-12-01 14:30:00', 'Rayon en puerta lateral derecha'),
('INC-002', 5, 2, '2024-12-01 15:45:00', 'Choque leve en estacionamiento'),
('INC-003', 8, 4, '2024-12-02 10:20:00', 'Golpe contra columna al reversar'),
('INC-004', 12, 1, '2024-12-02 16:30:00', 'Rayon en capo'),
('INC-005', 15, 11, '2024-12-03 11:00:00', 'Vidrio lateral roto'),
('INC-006', 3, 10, '2024-12-03 13:45:00', 'Llanta ponchada'),
('INC-007', 7, 12, '2024-12-04 09:30:00', 'Espejo retrovisor danado'),
('INC-008', 10, 13, '2024-12-04 14:15:00', 'Abolladura en parachoques'),
('INC-009', 18, 1, '2024-12-05 10:00:00', 'Rayon en lateral izquierdo'),
('INC-010', 20, 2, '2024-12-05 15:30:00', 'Choque al salir de celda'),
('INC-011', 2, 16, '2024-12-06 08:45:00', 'Bateria descargada'),
('INC-012', 6, 4, '2024-12-06 12:00:00', 'Golpe leve contra muro'),
('INC-013', 9, 1, '2024-12-07 09:15:00', 'Rayon en parachoques trasero'),
('INC-014', 14, 17, '2024-12-07 11:30:00', 'Vehiculo bloqueando celda'),
('INC-015', 22, 8, '2024-12-08 10:45:00', 'Derrame de aceite'),
('INC-016', 4, 1, '2024-12-08 14:20:00', 'Rayon profundo en puerta'),
('INC-017', 11, 9, '2024-12-09 08:30:00', 'Averia mecanica, no enciende'),
('INC-018', 16, 12, '2024-12-09 13:00:00', 'Espejo roto por otro vehiculo'),
('INC-019', 19, 2, '2024-12-10 10:15:00', 'Choque menor al estacionar'),
('INC-020', 25, 13, '2024-12-10 15:45:00', 'Abolladura en tapa de gasolina'),
('INC-021', 1, 10, '2024-12-11 09:00:00', 'Llanta desinflada'),
('INC-022', 13, 4, '2024-12-11 12:30:00', 'Golpe contra barrera'),
('INC-023', 17, 1, '2024-12-12 08:45:00', 'Rayon en techo por rama'),
('INC-024', 21, 6, '2024-12-12 14:00:00', 'Vandalismo, rayado intencional'),
('INC-025', 23, 11, '2024-12-13 10:30:00', 'Vidrio panoramico fisurado');

INSERT INTO notificaciones (id_usuario, mensaje, fecha_notificacion, leido) VALUES
(1, 'Nueva incidencia reportada: INC-001', '2024-12-01 14:35:00', TRUE),
(1, 'Nueva incidencia reportada: INC-002', '2024-12-01 15:50:00', TRUE),
(3, 'Su vehiculo ABC123 tiene una incidencia registrada', '2024-12-01 14:35:00', TRUE),
(5, 'Su vehiculo GHI789 tiene una incidencia registrada', '2024-12-01 15:50:00', FALSE),
(1, 'Usuario Juan Perez actualizo sus datos', '2024-12-02 10:00:00', TRUE),
(8, 'Su vehiculo PQR678 tiene una incidencia registrada', '2024-12-02 10:25:00', FALSE),
(1, 'Nueva incidencia reportada: INC-004', '2024-12-02 16:35:00', TRUE),
(13, 'Su vehiculo EFG123 tiene una incidencia registrada', '2024-12-02 16:35:00', FALSE),
(1, 'Nueva incidencia reportada: INC-005', '2024-12-03 11:05:00', TRUE),
(5, 'Su vehiculo GHI789 tiene una incidencia registrada', '2024-12-03 13:50:00', FALSE),
(1, 'Usuario Ana Garcia actualizo sus datos', '2024-12-04 09:00:00', FALSE),
(7, 'Su vehiculo STU901 tiene una incidencia registrada', '2024-12-04 09:35:00', FALSE),
(10, 'Su vehiculo VWX234 tiene una incidencia registrada', '2024-12-04 14:20:00', FALSE),
(18, 'Su vehiculo TUV678 tiene una incidencia registrada', '2024-12-05 10:05:00', FALSE),
(20, 'Su vehiculo ZAB234 tiene una incidencia registrada', '2024-12-05 15:35:00', FALSE),
(1, 'Ocupacion del parqueadero al 85%', '2024-12-06 12:00:00', FALSE),
(4, 'Su vehiculo DEF456 tiene una incidencia registrada', '2024-12-06 12:05:00', FALSE),
(9, 'Su vehiculo YZA567 tiene una incidencia registrada', '2024-12-07 09:20:00', FALSE),
(1, 'Nueva incidencia reportada: INC-018', '2024-12-09 13:05:00', FALSE),
(1, 'Sistema de respaldo ejecutado correctamente', '2024-12-10 00:00:00', FALSE);
