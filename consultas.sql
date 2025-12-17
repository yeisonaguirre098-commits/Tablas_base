-- ============================================
-- CONSULTAS REQUERIDAS - SISTEMA PARQUEADERO
-- ============================================
-- Ejecutar estas consultas DESPUÉS de crear la base de datos
-- con el archivo parking_lot_schema.sql

USE parking_lot_db;

-- ============================================
-- CONSULTA 1: Listado de todos los usuarios
-- ============================================
SELECT 
    u.id_usuario,
    td.nombre AS tipo_documento,
    u.numero_documento,
    u.nombre_completo,
    u.email,
    u.celular,
    u.fotografia,
    tu.nombre AS tipo_usuario,
    u.estado,
    u.fecha_registro
FROM usuarios u
INNER JOIN tipos_documento td ON u.id_tipo_documento = td.id_tipo_documento
INNER JOIN tipos_usuario tu ON u.id_tipo_usuario = tu.id_tipo_usuario
ORDER BY u.id_usuario;

-- ============================================
-- CONSULTA 2: Vehículos con propietarios
-- ============================================
SELECT 
    v.id_vehiculo,
    v.placa,
    c.nombre AS color,
    m.nombre AS marca,
    mo.nombre AS modelo,
    u.id_usuario,
    u.numero_documento,
    u.nombre_completo AS propietario,
    u.email,
    u.celular,
    v.fecha_registro
FROM vehiculos v
INNER JOIN colores c ON v.id_color = c.id_color
INNER JOIN modelos mo ON v.id_modelo = mo.id_modelo
INNER JOIN marcas m ON mo.id_marca = m.id_marca
INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
ORDER BY v.placa;

-- ============================================
-- CONSULTA 3: Entradas al parqueadero
-- ============================================
SELECT 
    e.id_entrada,
    e.fecha_entrada,
    DATE(e.fecha_entrada) AS fecha,
    TIME(e.fecha_entrada) AS hora,
    v.placa,
    m.nombre AS marca,
    mo.nombre AS modelo,
    u.nombre_completo AS propietario,
    p.nombre AS puerta_acceso,
    cel.codigo AS celda
FROM entradas e
INNER JOIN vehiculos v ON e.id_vehiculo = v.id_vehiculo
INNER JOIN modelos mo ON v.id_modelo = mo.id_modelo
INNER JOIN marcas m ON mo.id_marca = m.id_marca
INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
INNER JOIN puertas_acceso p ON e.id_puerta = p.id_puerta
LEFT JOIN celdas cel ON e.id_celda = cel.id_celda
ORDER BY e.fecha_entrada DESC;

-- ============================================
-- CONSULTA 4: Salidas del parqueadero
-- ============================================
SELECT 
    s.id_salida,
    s.fecha_salida,
    DATE(s.fecha_salida) AS fecha,
    TIME(s.fecha_salida) AS hora,
    v.placa,
    m.nombre AS marca,
    mo.nombre AS modelo,
    u.nombre_completo AS propietario,
    p.nombre AS puerta_salida,
    s.tiempo_permanencia AS minutos_permanencia,
    CONCAT(FLOOR(s.tiempo_permanencia / 60), 'h ', MOD(s.tiempo_permanencia, 60), 'm') AS tiempo_formato
FROM salidas s
INNER JOIN entradas e ON s.id_entrada = e.id_entrada
INNER JOIN vehiculos v ON e.id_vehiculo = v.id_vehiculo
INNER JOIN modelos mo ON v.id_modelo = mo.id_modelo
INNER JOIN marcas m ON mo.id_marca = m.id_marca
INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
INNER JOIN puertas_acceso p ON s.id_puerta = p.id_puerta
ORDER BY s.fecha_salida DESC;

-- ============================================
-- CONSULTA 5: Incidencias en el parqueadero
-- ============================================
SELECT 
    i.id_incidencia,
    i.codigo,
    i.fecha_incidencia,
    DATE(i.fecha_incidencia) AS fecha,
    TIME(i.fecha_incidencia) AS hora,
    ti.nombre AS tipo_incidencia,
    v.placa,
    m.nombre AS marca,
    mo.nombre AS modelo,
    u.nombre_completo AS propietario,
    u.celular,
    i.descripcion
FROM incidencias i
INNER JOIN tipos_incidencia ti ON i.id_tipo_incidencia = ti.id_tipo_incidencia
INNER JOIN vehiculos v ON i.id_vehiculo = v.id_vehiculo
INNER JOIN modelos mo ON v.id_modelo = mo.id_modelo
INNER JOIN marcas m ON mo.id_marca = m.id_marca
INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
ORDER BY i.fecha_incidencia DESC;

-- ============================================
-- CONSULTA 6: Vehículos restringidos por pico y placa
-- ============================================
-- Versión para todos los días de la semana
SELECT 
    r.dia_semana AS dia,
    COUNT(DISTINCT v.id_vehiculo) AS total_vehiculos_restringidos,
    GROUP_CONCAT(DISTINCT r.ultimo_digito_placa ORDER BY r.ultimo_digito_placa) AS digitos_restringidos,
    GROUP_CONCAT(DISTINCT v.placa ORDER BY v.placa SEPARATOR ', ') AS placas_ejemplo
FROM restricciones_pico_placa r
INNER JOIN vehiculos v ON RIGHT(v.placa, 1) = r.ultimo_digito_placa
WHERE r.activo = TRUE
GROUP BY r.dia_semana
ORDER BY FIELD(r.dia_semana, 'Lunes', 'Martes', 'Miercoles', 'Jueves', 'Viernes', 'Sabado', 'Domingo');

-- ============================================
-- CONSULTA 7: Celdas ocupadas por día
-- ============================================
-- Versión para múltiples días
SELECT 
    DATE(e.fecha_entrada) AS fecha,
    COUNT(DISTINCT e.id_celda) AS celdas_ocupadas,
    (SELECT COUNT(*) FROM celdas) AS total_celdas,
    ROUND((COUNT(DISTINCT e.id_celda) / (SELECT COUNT(*) FROM celdas)) * 100, 2) AS porcentaje_ocupacion
FROM entradas e
LEFT JOIN salidas s ON e.id_entrada = s.id_entrada
WHERE e.fecha_entrada >= '2024-12-01' AND e.fecha_entrada < '2024-12-08'
GROUP BY DATE(e.fecha_entrada)
ORDER BY fecha;

-- ============================================
-- CONSULTA 8: Celdas más usadas
-- ============================================
SELECT 
    c.codigo AS celda,
    tc.nombre AS tipo_celda,
    a.nombre AS area,
    COUNT(e.id_entrada) AS veces_usada,
    MIN(e.fecha_entrada) AS primera_vez,
    MAX(e.fecha_entrada) AS ultima_vez
FROM entradas e
INNER JOIN celdas c ON e.id_celda = c.id_celda
INNER JOIN tipos_celda tc ON c.id_tipo_celda = tc.id_tipo_celda
INNER JOIN areas a ON c.id_area = a.id_area
WHERE e.fecha_entrada BETWEEN '2024-12-01' AND '2024-12-31'
GROUP BY c.id_celda, c.codigo, tc.nombre, a.nombre
ORDER BY veces_usada DESC, celda
LIMIT 20;

-- ============================================
-- CONSULTA 9: Vehículos que más usan el parqueadero
-- ============================================
SELECT 
    v.placa,
    m.nombre AS marca,
    mo.nombre AS modelo,
    c.nombre AS color,
    u.nombre_completo AS propietario,
    u.celular,
    COUNT(e.id_entrada) AS total_visitas,
    MIN(e.fecha_entrada) AS primera_visita,
    MAX(e.fecha_entrada) AS ultima_visita,
    ROUND(AVG(s.tiempo_permanencia), 0) AS promedio_minutos_permanencia
FROM entradas e
INNER JOIN vehiculos v ON e.id_vehiculo = v.id_vehiculo
INNER JOIN modelos mo ON v.id_modelo = mo.id_modelo
INNER JOIN marcas m ON mo.id_marca = m.id_marca
INNER JOIN colores c ON v.id_color = c.id_color
INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
LEFT JOIN salidas s ON e.id_entrada = s.id_entrada
GROUP BY v.id_vehiculo, v.placa, m.nombre, mo.nombre, c.nombre, u.nombre_completo, u.celular
ORDER BY total_visitas DESC, ultima_visita DESC
LIMIT 20;

-- ============================================
-- CONSULTA 10: Horas y días pico de ocupación
-- ============================================

-- 10A: Por hora del día
SELECT 
    HOUR(e.fecha_entrada) AS hora,
    COUNT(e.id_entrada) AS total_entradas,
    COUNT(DISTINCT DATE(e.fecha_entrada)) AS dias_con_actividad,
    ROUND(COUNT(e.id_entrada) / COUNT(DISTINCT DATE(e.fecha_entrada)), 2) AS promedio_entradas_por_dia
FROM entradas e
GROUP BY HOUR(e.fecha_entrada)
ORDER BY total_entradas DESC;

-- 10B: Por día de la semana
SELECT 
    DAYNAME(e.fecha_entrada) AS dia_semana_ingles,
    CASE DAYOFWEEK(e.fecha_entrada)
        WHEN 1 THEN 'Domingo'
        WHEN 2 THEN 'Lunes'
        WHEN 3 THEN 'Martes'
        WHEN 4 THEN 'Miercoles'
        WHEN 5 THEN 'Jueves'
        WHEN 6 THEN 'Viernes'
        WHEN 7 THEN 'Sabado'
    END AS dia_semana,
    COUNT(e.id_entrada) AS total_entradas,
    COUNT(DISTINCT DATE(e.fecha_entrada)) AS veces_ocurrido,
    ROUND(COUNT(e.id_entrada) / COUNT(DISTINCT DATE(e.fecha_entrada)), 2) AS promedio_entradas
FROM entradas e
GROUP BY DAYOFWEEK(e.fecha_entrada), DAYNAME(e.fecha_entrada)
ORDER BY total_entradas DESC;

-- 10C: Combinado - Día y hora pico
SELECT 
    DATE(e.fecha_entrada) AS fecha,
    CASE DAYOFWEEK(e.fecha_entrada)
        WHEN 1 THEN 'Domingo'
        WHEN 2 THEN 'Lunes'
        WHEN 3 THEN 'Martes'
        WHEN 4 THEN 'Miercoles'
        WHEN 5 THEN 'Jueves'
        WHEN 6 THEN 'Viernes'
        WHEN 7 THEN 'Sabado'
    END AS dia_semana,
    HOUR(e.fecha_entrada) AS hora,
    COUNT(e.id_entrada) AS total_entradas,
    COUNT(DISTINCT e.id_celda) AS celdas_diferentes_usadas
FROM entradas e
GROUP BY DATE(e.fecha_entrada), DAYOFWEEK(e.fecha_entrada), HOUR(e.fecha_entrada)
ORDER BY total_entradas DESC
LIMIT 20;
