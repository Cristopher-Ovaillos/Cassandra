--Paso N_1: Keyspace crear.
CREATE KEYSPACE farmacia_expo
WITH replication = {
    'class': 'SimpleStrategy',
    'replication_factor': 1
};

DESCRIBE KEYSPACES;
--
USE farmacia_expo;

--Paso N_2: crear tabla de stock
CREATE TABLE farmacia_expo.stock_lotes_vencimiento (
    id_centro UUID,
    id_articulo UUID,
    fecha_vencimiento date,
    id_lote_entregado UUID,
    cantidad_actual int,
    codigo_barras_interno text,
    codigo_lote_fabrica text,
    lugar_fabricacion text,
    fecha_fabricacion date,
    nombre_articulo text,
    PRIMARY KEY ((id_centro, id_articulo), fecha_vencimiento, id_lote_entregado)
) WITH CLUSTERING ORDER BY (fecha_vencimiento ASC);

--Paso N_3: crear tabla de precios (es el historial)
CREATE TABLE farmacia_expo.historial_precios (
    id_centro UUID,
    id_articulo UUID,
    fecha_vigencia timestamp,
    precio_venta decimal,
    porcentaje_iva decimal,
    nombre_articulo text,
    razon_social_prov text,
    PRIMARY KEY ((id_centro, id_articulo), fecha_vigencia)
) WITH CLUSTERING ORDER BY (fecha_vigencia DESC);
