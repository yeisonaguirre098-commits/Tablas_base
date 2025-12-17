# Diagrama Entidad-Relación - Sistema de Parqueadero

## Modelo Relacional Normalizado (1FN, 2FN, 3FN)

### Entidades y Relaciones

```
TABLAS DE CATÁLOGO (Lookup Tables - Normalización)
==================================================

tipos_documento                tipos_usuario              marcas
├─ id_tipo_documento (PK)     ├─ id_tipo_usuario (PK)   ├─ id_marca (PK)
├─ nombre                     ├─ nombre                  └─ nombre
└─ descripcion                └─ descripcion             

modelos                        colores                    tipos_incidencia
├─ id_modelo (PK)             ├─ id_color (PK)          ├─ id_tipo_incidencia (PK)
├─ nombre                     └─ nombre                  ├─ nombre
└─ id_marca (FK)                                         └─ descripcion

tipos_celda                    areas                      puertas_acceso
├─ id_tipo_celda (PK)         ├─ id_area (PK)           ├─ id_puerta (PK)
├─ nombre                     ├─ nombre                  ├─ nombre
└─ descripcion                ├─ piso                    ├─ ubicacion
                              └─ descripcion             └─ activo


TABLAS PRINCIPALES
==================

usuarios
├─ id_usuario (PK) [AUTO_INCREMENT]
├─ id_tipo_documento (FK → tipos_documento)
├─ numero_documento [UNIQUE]
├─ nombre_completo
├─ email [UNIQUE]
├─ celular
├─ fotografia
├─ id_tipo_usuario (FK → tipos_usuario)
├─ contrasena
├─ estado [ENUM: activo, inactivo]
└─ fecha_registro

vehiculos
├─ id_vehiculo (PK) [AUTO_INCREMENT]
├─ placa [UNIQUE]
├─ id_color (FK → colores)
├─ id_modelo (FK → modelos)
├─ id_usuario (FK → usuarios) [PROPIETARIO]
└─ fecha_registro

restricciones_pico_placa
├─ id_restriccion (PK)
├─ dia_semana [ENUM]
├─ ultimo_digito_placa
└─ activo

celdas
├─ id_celda (PK)
├─ codigo [UNIQUE]
├─ id_tipo_celda (FK → tipos_celda)
├─ id_area (FK → areas)
└─ estado [ENUM: disponible, ocupado]

entradas
├─ id_entrada (PK)
├─ id_vehiculo (FK → vehiculos)
├─ id_puerta (FK → puertas_acceso)
├─ id_celda (FK → celdas)
└─ fecha_entrada

salidas
├─ id_salida (PK)
├─ id_entrada (FK → entradas)
├─ id_puerta (FK → puertas_acceso)
├─ fecha_salida
└─ tiempo_permanencia [minutos]

incidencias
├─ id_incidencia (PK)
├─ codigo [UNIQUE, AUTO-GENERADO]
├─ id_vehiculo (FK → vehiculos)
├─ id_tipo_incidencia (FK → tipos_incidencia)
├─ fecha_incidencia
└─ descripcion

notificaciones
├─ id_notificacion (PK)
├─ id_usuario (FK → usuarios)
├─ mensaje
├─ fecha_notificacion
└─ leido
```

## Relaciones (Cardinalidad)

```
1. tipos_documento (1) ──────< (N) usuarios
   Un tipo de documento puede ser usado por muchos usuarios

2. tipos_usuario (1) ────────< (N) usuarios
   Un tipo de usuario puede tener muchos usuarios

3. usuarios (1) ─────────────< (N) vehiculos
   Un usuario puede tener muchos vehículos (propietario)

4. marcas (1) ───────────────< (N) modelos
   Una marca tiene muchos modelos

5. modelos (1) ──────────────< (N) vehiculos
   Un modelo puede estar en muchos vehículos

6. colores (1) ──────────────< (N) vehiculos
   Un color puede estar en muchos vehículos

7. areas (1) ────────────────< (N) celdas
   Un área contiene muchas celdas

8. tipos_celda (1) ──────────< (N) celdas
   Un tipo de celda puede tener muchas celdas

9. vehiculos (1) ────────────< (N) entradas
   Un vehículo puede tener muchas entradas

10. puertas_acceso (1) ──────< (N) entradas
    Una puerta puede registrar muchas entradas

11. celdas (1) ──────────────< (N) entradas
    Una celda puede tener muchas entradas

12. entradas (1) ────────────< (1) salidas
    Una entrada tiene una salida (relación 1:1)

13. puertas_acceso (1) ──────< (N) salidas
    Una puerta puede registrar muchas salidas

14. vehiculos (1) ───────────< (N) incidencias
    Un vehículo puede tener muchas incidencias

15. tipos_incidencia (1) ────< (N) incidencias
    Un tipo puede tener muchas incidencias

16. usuarios (1) ────────────< (N) notificaciones
    Un usuario puede recibir muchas notificaciones
```

## Normalización Aplicada

### Primera Forma Normal (1FN)
✓ Todos los atributos son atómicos
✓ No hay grupos repetitivos
✓ Cada tabla tiene clave primaria
✓ Cada columna contiene un solo valor

### Segunda Forma Normal (2FN)
✓ Cumple 1FN
✓ Todos los atributos no clave dependen completamente de la clave primaria
✓ Se separaron tablas de catálogo: tipos_documento, tipos_usuario, marcas, modelos, colores, tipos_incidencia, tipos_celda
✓ Eliminadas dependencias parciales

### Tercera Forma Normal (3FN)
✓ Cumple 2FN
✓ No existen dependencias transitivas
✓ Separación de áreas, puertas_acceso, restricciones_pico_placa
✓ La marca del vehículo se obtiene a través de modelos (no directamente en vehiculos)
✓ El propietario del vehículo en incidencias se obtiene a través de vehiculos (no duplicado)

## Índices Creados

```sql
-- Índices en usuarios
INDEX idx_numero_documento (numero_documento)
INDEX idx_tipo_usuario (id_tipo_usuario)

-- Índices en vehiculos
INDEX idx_placa (placa)
INDEX idx_propietario (id_usuario)

-- Índices en celdas
INDEX idx_estado (estado)
INDEX idx_area (id_area)

-- Índices en entradas
INDEX idx_fecha_entrada (fecha_entrada)
INDEX idx_vehiculo_entrada (id_vehiculo)

-- Índices en salidas
INDEX idx_fecha_salida (fecha_salida)

-- Índices en incidencias
INDEX idx_fecha_incidencia (fecha_incidencia)

-- Índices en notificaciones
INDEX idx_usuario_notif (id_usuario)
INDEX idx_leido (leido)
```

## Restricciones de Integridad

1. **Claves Primarias**: Todas las tablas tienen PK auto-incremental
2. **Claves Foráneas**: Todas las relaciones tienen FK con integridad referencial
3. **Valores Únicos**: placa, numero_documento, email, codigo_celda, codigo_incidencia
4. **NOT NULL**: Campos obligatorios según requerimientos
5. **ENUM**: Estados y días de semana con valores controlados
6. **DEFAULT**: Valores por defecto para estado, fecha_registro, etc.

## Diagrama Visual

Para visualizar este modelo:
1. Abra MySQL Workbench
2. File → Open Model → Seleccione parking_lot_diagram.mwb
3. O ejecute: Database → Reverse Engineer → Seleccione parking_lot_db

El diagrama mostrará:
- 17 tablas con sus columnas
- Relaciones FK visualizadas con líneas
- Cardinalidad (1:N) en cada relación
- Claves primarias y foráneas marcadas
