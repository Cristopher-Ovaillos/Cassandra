# Trabajo Práctico N° 6: Base de Datos Apache Cassandra

 ***La preparacion de esta documentacion de creacion y modelacion, se realizo en:*** <https://markdownlivepreview.com/>

**Laboratorio de Bases de Datos**

**Fecha_Entrega:** 3 de diciembre de 2025

## Integrantes

![BANNER](/IMG/image.png)

* Joaquin Medel Severini
* Sebastian Angel Iovaldi
* Jonathan Josue Jan
* Cristopher Ovaillos
* Facundo Muñoz

---

## Proyecto

El siguiente trabajo se hizo con el objetivo de analizar y poner a prueba el motor de base de datos **Apache Cassandra**. Se incluye una investigación sobre sus características de escalabilidad, disponibilidad y consistencia eventual, junto con un caso de uso práctico aplicado al dominio de una **Farmacia**.

### Caso: Farmacia Distribuida

Se modelaron dos tablas principales aprovechando el almacenamiento columnar y la alta velocidad de escritura de Cassandra:

1. **Stock de Lotes:** Control de vencimientos, este funciona de la siguiente manera:

**[Primero en vencer]** --> **[primero en salir]**

2. **Historial de Precios:** Registro histórico de la variación de precios de artículos.

## Herramientas

* [Podman](https://podman.io/)

## Entorno de Trabajo

![Imagen 1 del laboratorio](/IMG/img_1.png)

### 1. Iniciar servicios

El proyecto incluye un archivo `compose.yaml` que levanta un nodo de Cassandra y una interfaz.

```bash
# podman
podman-compose up -d
```

### 2. Acceso

El proyecto incluye un archivo `compose.yaml` que levanta un nodo de Cassandra y una interfaz.

WEB: <http://localhost:8080>

Acceso a la consola con el fin de ejecutar querys manualmente.

```bash
# podman
podman exec -it cassandra-server cqlsh
```

## Modelo de Datos

los archivos.cql necesarios para el modelado de las tablas estan en la carpeta `/IMPORTACION`.

### 1. KEYSPACE

CASSANDRA organiza las tablas en Keyspaces. Usamos `SimpleStrategy`con factor de replicacion 1 para la prueba.

### 1.1 Ejecutar el archivo SCR_1.cql

```sql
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
--DESCRIBE TABLES; Para ver si las tablas fueron creadas.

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
```

![Imagen 2 del laboratorio](/IMG/img_2.png)
![Imagen 3 del laboratorio](/IMG/img_3.png)
![Imagen 4 del laboratorio](/IMG/img_4.png)

### 1.2 Cargar datos de prueba SCR_2.cql

```sql
USE farmacia_expo;

-- carga de precios
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2020-01-01 10:00:00', 500.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2021-01-01 10:00:00', 800.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2022-03-01 10:00:00', 1200.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2023-08-01 10:00:00', 2500.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2024-02-01 10:00:00', 4500.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');
INSERT INTO historial_precios (id_centro, id_articulo, fecha_vigencia, precio_venta, porcentaje_iva, nombre_articulo, razon_social_prov) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2025-01-01 10:00:00', 6000.00, 0.21, 'Ibuprofeno 600mg', 'Bayer');

-- carga de stock
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2024-03-01', uuid(), 50, 'B_2024_MAR', 'L_MAR_01', 'BA', '2022-03-01', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2024-04-15', uuid(), 50, 'B_2024_ABR', 'L_ABR_02', 'BA', '2022-04-15', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2024-01-10', uuid(), 20, 'B_2024_ENE', 'L_ENE_03', 'CBA', '2022-01-10', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2025-06-20', uuid(), 100, 'B_2025_JUN', 'L_JUN_04', 'ROS', '2023-06-20', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2025-12-31', uuid(), 100, 'B_2025_DIC', 'L_DIC_05', 'ROS', '2023-12-31', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2022-01-01', uuid(), 1, 'B_OLD_22', 'L_OLD_01', 'BA', '2020-01-01', 'Ibuprofeno 600mg');
INSERT INTO stock_lotes_vencimiento (id_centro, id_articulo, fecha_vencimiento, id_lote_entregado, cantidad_actual, codigo_barras_interno, codigo_lote_fabrica, lugar_fabricacion, fecha_fabricacion, nombre_articulo) VALUES (11111111-1111-1111-1111-111111111111, aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa, '2023-05-05', uuid(), 3, 'B_OLD_23', 'L_OLD_02', 'BA', '2021-05-05', 'Ibuprofeno 600mg');
```

## Pruebas de rendimiento

Para validar la eficiencia del motor, utilizamos la herramiento `TRACCING` de CASSANDRA. Consulta de STOCK filtrando por centro y articulo especifico.

Activar el **tracing** le indica al sistema que registre internamente los pasos exactos y el tiempo que le toma a la base de datos ejecutar la siguiente consulta que envies.
Es una herramienta de diagnostico que no afecta el resultado de la consulta en si, pero te proporciona informacion detallada sobre cómo se obtuvo ese resultado.

```sql
TRACING ON;
SELECT fecha_vencimiento, cantidad_actual, codigo_barras_interno
FROM stock_lotes_vencimiento
WHERE id_centro = 11111111-1111-1111-1111-111111111111
AND id_articulo = aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa;
```

### Resultados y Analisis

![Imagen 5 del laboratorio](/IMG/img_5.png)

Tabla:

![Imagen 5 del laboratorio](/IMG/img_5_1.png)

Exito:

![Imagen 5 del laboratorio](/IMG/img_5_2.png)

Tiempo de ejecucion:

![Imagen 5 del laboratorio](/IMG/img_5_3.png)

```text
fecha_vencimiento | cantidad_actual | codigo_barras_interno
-------------------+-----------------+-----------------------
        2022-01-01 |               1 |              B_OLD_22
        2023-05-05 |               3 |              B_OLD_23
        2024-01-10 |              20 |            B_2024_ENE
        2024-03-01 |              50 |            B_2024_MAR
        2024-04-15 |              50 |            B_2024_ABR
        2025-06-20 |             100 |            B_2025_JUN
        2025-12-31 |             100 |            B_2025_DIC

(7 rows)

Tracing session: 90b14670-d030-11f0-8094-658c35cac9f1

 activity                                   | source_elapsed | client
--------------------------------------------+----------------+-----------
                         Execute CQL3 query |              0 | 127.0.0.1
 Parsing SELECT ... [Native-Transport-Req-1]|            161 | 127.0.0.1
                        Preparing statement |            321 | 127.0.0.1
 Executing single-partition query           |            708 | 127.0.0.1
 Acquiring sstable references               |            749 | 127.0.0.1
 Merged data from memtables and 0 sstables  |            882 | 127.0.0.1
 Read 7 live rows and 0 tombstone cells     |            906 | 127.0.0.1
                           Request complete |           1132 | 127.0.0.1
```

Tracing confirmo la eficiencia del modelo de datos. La consulta para recuperar el stock de un articulo especifico se ejecuto como una single-partition query, accediendo directamente al nodo responsable sin generar ese tráfico innecesario en el cluster.

Ademas, se observo una latencia de respuesta de 1.13 ms. El log indica Merged data from memtables and 0 sstables, lo que significa que los datos fueron servidos directamente desde la memoria RAM (Memtable) sin necesidad de I/O de disco, lo que demuestra una alta velocidad de Cassandra para datos de escritura reciente.

### Documentacion

* **Creación de Keyspaces:** [CREATE KEYSPACE Statement](https://cassandra.apache.org/doc/5.0/cassandra/developing/cql/cql_singlefile.html#createKeyspaceStmt) - Sintaxis oficial para definir el espacio de trabajo.
* **Estrategias de Replicación:** [SimpleStrategy & NetworkTopologyStrategy](https://cassandra.apache.org/doc/5.0/cassandra/architecture/dynamo.html#simple-strategy) - Explicación de la arquitectura Dynamo y por qué usamos `SimpleStrategy` en local.
* **Comandos Básicos (Cheat Sheet):** [K2View: Cassandra Basic Commands](https://support.k2view.com/Academy/articles/02_fabric_architecture/07_cassandra_basic_commands.html) - Guía rápida de comandos comunes.
* **Consultar Keyspaces existentes:** [StackOverflow: How to list keyspaces](https://stackoverflow.com/questions/18712967/how-to-list-all-the-available-keyspaces-in-cassandra#:~:text=login%20to%20cqlsh,SELECT%20keyspace_name%20FROM%20system_schema.keyspaces;) - Solución utilizada para validar la creación de `farmacia_expo`.
