-- ============================================================
-- EVALUACION FINAL TRANSVERSAL
-- CONSULTA DE BASES DE DATOS - PRY2205
-- ============================================================


-- ============================================================
-- CASO 1: CREACION DE USUARIOS, ROLES Y PRIVILEGIOS
-- ============================================================

SHOW USER;

CREATE USER PRY2205_EFT
IDENTIFIED BY "OracleEFT2026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;

CREATE USER PRY2205_EFT_DES
IDENTIFIED BY "OracleDES2026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;

CREATE USER PRY2205_EFT_CON
IDENTIFIED BY "OracleCON2026"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON DATA;


-- CREACION DE ROLES

CREATE ROLE PRY2205_ROL_D;

CREATE ROLE PRY2205_ROL_C;


-- PRIVILEGIOS DEL PROPIETARIO

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE,
      CREATE SYNONYM,
      CREATE PUBLIC SYNONYM
TO PRY2205_EFT;


-- PRIVILEGIOS DEL DESARROLLADOR

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE SEQUENCE,
      CREATE TRIGGER
TO PRY2205_EFT_DES;


-- PRIVILEGIOS DEL CONSULTOR

GRANT CREATE SESSION
TO PRY2205_EFT_CON;


-- ASIGNACION DE ROLES

GRANT PRY2205_ROL_D TO PRY2205_EFT_DES;

GRANT PRY2205_ROL_C TO PRY2205_EFT_CON;


-- COMPROBACION DE USUARIOS

SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
FROM DBA_USERS
WHERE username IN (
    'PRY2205_EFT',
    'PRY2205_EFT_DES',
    'PRY2205_EFT_CON'
)
ORDER BY username;


-- COMPROBACION DE ROLES

SELECT grantee,
       granted_role
FROM DBA_ROLE_PRIVS
WHERE grantee IN (
    'PRY2205_EFT',
    'PRY2205_EFT_DES',
    'PRY2205_EFT_CON'
)
ORDER BY grantee;


-- COMPROBACION DE PRIVILEGIOS

SELECT grantee,
       privilege
FROM DBA_SYS_PRIVS
WHERE grantee IN (
    'PRY2205_EFT',
    'PRY2205_EFT_DES',
    'PRY2205_EFT_CON',
    'PRY2205_ROL_D',
    'PRY2205_ROL_C'
)
ORDER BY grantee, privilege;


-- ============================================================
-- COMPROBACION DEL ESQUEMA
-- USUARIO: PRY2205_EFT
-- ============================================================

SHOW USER;

SELECT table_name
FROM USER_TABLES
ORDER BY table_name;

SELECT COUNT(*) AS TOTAL_CLIENTES
FROM CLIENTE;

SELECT COUNT(*) AS TOTAL_TARJETAS
FROM TARJETA_CLIENTE;

SELECT COUNT(*) AS TOTAL_TRANSACCIONES
FROM TRANSACCION_TARJETA_CLIENTE;

SELECT COUNT(*) AS TOTAL_CUOTAS
FROM CUOTA_TRANSAC_TARJETA_CLIENTE;

SELECT COUNT(*) AS TOTAL_PAGOS
FROM PAGO_MENSUAL_TARJETA_CLIENTE;


-- ============================================================
-- CASO 1: SINONIMOS Y PERMISOS
-- USUARIO: PRY2205_EFT
-- ============================================================

SHOW USER;


-- SINONIMOS PUBLICOS

CREATE PUBLIC SYNONYM SYN_CLIENTE
FOR PRY2205_EFT.CLIENTE;

CREATE PUBLIC SYNONYM SYN_TARJETA_CLIENTE
FOR PRY2205_EFT.TARJETA_CLIENTE;

CREATE PUBLIC SYNONYM SYN_TRANSACCION_TARJETA
FOR PRY2205_EFT.TRANSACCION_TARJETA_CLIENTE;

CREATE PUBLIC SYNONYM SYN_CUOTA_TRANSACCION
FOR PRY2205_EFT.CUOTA_TRANSAC_TARJETA_CLIENTE;

CREATE PUBLIC SYNONYM SYN_PAGO_MENSUAL
FOR PRY2205_EFT.PAGO_MENSUAL_TARJETA_CLIENTE;


-- SINONIMOS PRIVADOS

CREATE SYNONYM SYN_PRIV_CLIENTE
FOR CLIENTE;

CREATE SYNONYM SYN_PRIV_TARJETA
FOR TARJETA_CLIENTE;

CREATE SYNONYM SYN_PRIV_TIPO_CLIENTE
FOR TIPO_CLIENTE;

CREATE SYNONYM SYN_PRIV_PROFESION
FOR PROFESION_OFICIO;

CREATE SYNONYM SYN_PRIV_COMUNA
FOR COMUNA;

CREATE SYNONYM SYN_PRIV_REGION
FOR REGION;


-- PERMISOS DEL ROL DESARROLLADOR

GRANT SELECT ON CLIENTE
TO PRY2205_ROL_D;

GRANT SELECT ON TARJETA_CLIENTE
TO PRY2205_ROL_D;

GRANT SELECT ON TRANSACCION_TARJETA_CLIENTE
TO PRY2205_ROL_D;

GRANT SELECT ON CUOTA_TRANSAC_TARJETA_CLIENTE
TO PRY2205_ROL_D;

GRANT SELECT ON PAGO_MENSUAL_TARJETA_CLIENTE
TO PRY2205_ROL_D;


-- COMPROBACION DE SINONIMOS PUBLICOS

SELECT owner,
       synonym_name,
       table_owner,
       table_name
FROM ALL_SYNONYMS
WHERE owner = 'PUBLIC'
AND table_owner = 'PRY2205_EFT'
ORDER BY synonym_name;


-- COMPROBACION DE SINONIMOS PRIVADOS

SELECT synonym_name,
       table_owner,
       table_name
FROM USER_SYNONYMS
ORDER BY synonym_name;


-- COMPROBACION DE PERMISOS

SELECT grantee,
       table_name,
       privilege
FROM USER_TAB_PRIVS_MADE
WHERE grantee = 'PRY2205_ROL_D'
ORDER BY table_name, privilege;


-- ============================================================
-- CASO 1: COMPROBACION DE ACCESO
-- USUARIO: PRY2205_EFT_DES
-- ============================================================

SHOW USER;

SELECT COUNT(*) AS TOTAL_CLIENTES
FROM SYN_CLIENTE;

SELECT COUNT(*) AS TOTAL_TARJETAS
FROM SYN_TARJETA_CLIENTE;

SELECT COUNT(*) AS TOTAL_TRANSACCIONES
FROM SYN_TRANSACCION_TARJETA;

SELECT COUNT(*) AS TOTAL_CUOTAS
FROM SYN_CUOTA_TRANSACCION;

SELECT COUNT(*) AS TOTAL_PAGOS
FROM SYN_PAGO_MENSUAL;


-- ============================================================
-- CASO 2: PREPARACION DEL INFORME DE COBROS MENSUALES
-- USUARIO: PRY2205_EFT
-- ============================================================

SHOW USER;

CREATE PUBLIC SYNONYM SYN_COBRO_MENSUAL
FOR PRY2205_EFT.COBRO_MENSUAL_TARJETA;

GRANT SELECT, INSERT, DELETE
ON COBRO_MENSUAL_TARJETA
TO PRY2205_ROL_D;

GRANT SELECT
ON COBRO_MENSUAL_TARJETA
TO PRY2205_EFT_DES
WITH GRANT OPTION;

ALTER TABLE COBRO_MENSUAL_TARJETA
MODIFY (FECHA_ULTIMO_PAGO NULL);


-- ============================================================
-- CASO 2: GENERACION DEL INFORME DE COBROS MENSUALES
-- USUARIO: PRY2205_EFT_DES
-- ============================================================

SHOW USER;

DEFINE periodo = 202403

DELETE FROM SYN_COBRO_MENSUAL
WHERE fecha_proceso = &periodo;

INSERT INTO SYN_COBRO_MENSUAL (
    fecha_proceso,
    nro_tarjeta,
    run_cliente,
    nombre_cliente,
    cupo_total_asignado,
    cupo_disponible_antes_pago,
    valor_pago_mes,
    saldo_pago_mes_ant,
    valor_total_pagar_mes,
    cupo_disponible_dp_pago,
    fecha_ultimo_pago
)
SELECT
    &periodo AS fecha_proceso,

    t.nro_tarjeta AS nro_tarjeta,

    TO_CHAR(c.numrun) || '-' ||
    UPPER(c.dvrun) AS run_cliente,

    TRIM(c.pnombre) || ' ' ||
    TRIM(c.appaterno) AS nombre_cliente,

    ROUND(
        t.cupo_compra + t.cupo_super_avance
    ) AS cupo_total_asignado,

    ROUND(
        t.cupo_disp_compra + t.cupo_disp_sp_avance
    ) AS cupo_disponible_antes_pago,

    ROUND(q.valor_pago_mes) AS valor_pago_mes,

    ROUND(
        NVL(p.saldo_anterior, 0)
    ) AS saldo_pago_mes_ant,

    ROUND(
        q.valor_pago_mes + NVL(p.saldo_anterior, 0)
    ) AS valor_total_pagar_mes,

    ROUND(
        t.cupo_disp_compra +
        t.cupo_disp_sp_avance +
        q.valor_pago_mes
    ) AS cupo_disponible_dp_pago,

    p.fecha_ultimo_pago AS fecha_ultimo_pago

FROM SYN_CLIENTE c

JOIN SYN_TARJETA_CLIENTE t
    ON c.numrun = t.numrun

JOIN (
    SELECT nro_tarjeta,
           SUM(valor_cuota) AS valor_pago_mes
    FROM SYN_CUOTA_TRANSACCION
    WHERE TO_CHAR(fecha_venc_cuota, 'YYYYMM') =
          TO_CHAR(&periodo)
    GROUP BY nro_tarjeta
) q
    ON t.nro_tarjeta = q.nro_tarjeta

LEFT JOIN (
    SELECT nro_tarjeta,

           SUM(
               CASE
                   WHEN anno_mes_pago =
                       TO_NUMBER(
                           TO_CHAR(
                               ADD_MONTHS(
                                   TO_DATE(
                                       TO_CHAR(&periodo),
                                       'YYYYMM'
                                   ),
                                   -1
                               ),
                               'YYYYMM'
                           )
                       )
                   THEN saldo_por_pagar
                   ELSE 0
               END
           ) AS saldo_anterior,

           MAX(fecha_pago) AS fecha_ultimo_pago

    FROM SYN_PAGO_MENSUAL
    WHERE anno_mes_pago < &periodo
    GROUP BY nro_tarjeta
) p
    ON t.nro_tarjeta = p.nro_tarjeta

ORDER BY fecha_proceso, nro_tarjeta;

COMMIT;


-- VISUALIZACION DEL INFORME

SET NUMWIDTH 30

COLUMN NRO_TARJETA FORMAT 999999999999999999999999999999

SELECT *
FROM SYN_COBRO_MENSUAL
ORDER BY fecha_proceso, nro_tarjeta;

SELECT COUNT(*) AS TOTAL_COBROS
FROM SYN_COBRO_MENSUAL
WHERE fecha_proceso = &periodo;


-- PERMISOS DEL CONSULTOR

GRANT SELECT
ON PRY2205_EFT.COBRO_MENSUAL_TARJETA
TO PRY2205_ROL_C;


-- ============================================================
-- CASO 2: COMPROBACIONES DEL INFORME
-- USUARIO: PRY2205_EFT_DES
-- ============================================================

SHOW USER;


-- COMPROBACION DE CUOTAS MENSUALES

SELECT
    i.nro_tarjeta,
    i.valor_pago_mes AS valor_informe,
    q.total_cuotas AS valor_original
FROM (
    SELECT *
    FROM SYN_COBRO_MENSUAL
    WHERE fecha_proceso = &periodo
) i
FULL OUTER JOIN (
    SELECT nro_tarjeta,
           SUM(valor_cuota) AS total_cuotas
    FROM SYN_CUOTA_TRANSACCION
    WHERE TO_CHAR(fecha_venc_cuota, 'YYYYMM') =
          TO_CHAR(&periodo)
    GROUP BY nro_tarjeta
) q
    ON i.nro_tarjeta = q.nro_tarjeta
WHERE i.valor_pago_mes <> ROUND(q.total_cuotas)
OR i.nro_tarjeta IS NULL
OR q.nro_tarjeta IS NULL;


-- COMPROBACION DE SALDOS ANTERIORES

SELECT
    anno_mes_pago,
    COUNT(*) AS cantidad_pagos,
    SUM(saldo_por_pagar) AS saldo_pendiente
FROM SYN_PAGO_MENSUAL
WHERE anno_mes_pago < &periodo
GROUP BY anno_mes_pago
ORDER BY anno_mes_pago;


-- COMPROBACION DE CALCULOS

SELECT *
FROM SYN_COBRO_MENSUAL
WHERE fecha_proceso = &periodo
AND (
    valor_total_pagar_mes <>
        valor_pago_mes + saldo_pago_mes_ant
    OR
    cupo_disponible_dp_pago <>
        cupo_disponible_antes_pago + valor_pago_mes
);


-- COMPROBACION DE FECHAS DE PAGO

SELECT *
FROM SYN_COBRO_MENSUAL
WHERE fecha_proceso = &periodo
AND fecha_ultimo_pago >=
    TO_DATE(TO_CHAR(&periodo), 'YYYYMM');


-- CLIENTES SIN PAGOS ANTERIORES

SELECT nro_tarjeta,
       nombre_cliente,
       fecha_ultimo_pago
FROM SYN_COBRO_MENSUAL
WHERE fecha_proceso = &periodo
AND fecha_ultimo_pago IS NULL;


-- ============================================================
-- CASO 2: CONSULTA DEL INFORME
-- USUARIO: PRY2205_EFT_CON
-- ============================================================

SHOW USER;

SET NUMWIDTH 30

COLUMN NRO_TARJETA FORMAT 999999999999999999999999999999

SELECT *
FROM SYN_COBRO_MENSUAL
ORDER BY fecha_proceso, nro_tarjeta;

SELECT COUNT(*) AS TOTAL_COBROS
FROM SYN_COBRO_MENSUAL;


-- ============================================================
-- CASO 3.1: CREACION DE LA VISTA DE CLIENTES
-- USUARIO: PRY2205_EFT
-- ============================================================

SHOW USER;

CREATE OR REPLACE VIEW VW_INFO_CLIENTE_COMPLETA AS

SELECT
    ROW_NUMBER() OVER (
        ORDER BY c.numrun
    ) AS correlativo,

    TO_CHAR(
        c.numrun,
        'FM99G999G999',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) || '-' || UPPER(c.dvrun) AS run_cliente,

    TRIM(c.pnombre) || ' ' ||
    TRIM(c.appaterno) AS nombre_cliente,

    tc.nombre_tipo_cliente AS tipo_cliente,

    po.nombre_prof_ofic AS profesion_oficio,

    co.nombre_comuna AS comuna,

    r.nombre_region AS region,

    CASE
        WHEN c.cod_tipo_cliente BETWEEN 10 AND 20
            THEN 'ALTO INGRESO'
        WHEN c.cod_tipo_cliente = 30
            THEN 'MEDIO INGRESO'
        ELSE 'BAJO INGRESO'
    END AS nivel_ingreso,

    t.nro_tarjeta AS nro_tarjeta

FROM SYN_PRIV_CLIENTE c

LEFT JOIN SYN_PRIV_TIPO_CLIENTE tc
    ON c.cod_tipo_cliente = tc.cod_tipo_cliente

LEFT JOIN SYN_PRIV_PROFESION po
    ON c.cod_prof_ofic = po.cod_prof_ofic

LEFT JOIN SYN_PRIV_COMUNA co
    ON c.cod_comuna = co.cod_comuna
    AND c.cod_provincia = co.cod_provincia
    AND c.cod_region = co.cod_region

LEFT JOIN SYN_PRIV_REGION r
    ON c.cod_region = r.cod_region

LEFT JOIN (
    SELECT numrun,
           MIN(nro_tarjeta) AS nro_tarjeta
    FROM SYN_PRIV_TARJETA
    GROUP BY numrun
) t
    ON c.numrun = t.numrun

WITH READ ONLY;


-- VISUALIZACION DE LA VISTA

SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;


-- COMPROBACION DE CLIENTES

SELECT COUNT(*) AS TOTAL_CLIENTES
FROM CLIENTE;

SELECT COUNT(*) AS TOTAL_REGISTROS_VISTA
FROM VW_INFO_CLIENTE_COMPLETA;

SELECT COUNT(DISTINCT run_cliente) AS CLIENTES_DISTINTOS
FROM VW_INFO_CLIENTE_COMPLETA;


-- COMPROBACION DE NIVELES DE INGRESO

SELECT nivel_ingreso,
       COUNT(*) AS cantidad_clientes
FROM VW_INFO_CLIENTE_COMPLETA
GROUP BY nivel_ingreso
ORDER BY nivel_ingreso;


-- SINONIMO PUBLICO DE LA VISTA

CREATE PUBLIC SYNONYM SYN_INFO_CLIENTE_COMPLETA
FOR PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA;


-- PERMISOS DEL CONSULTOR

GRANT SELECT
ON VW_INFO_CLIENTE_COMPLETA
TO PRY2205_ROL_C;


-- ============================================================
-- CASO 3.1: CONSULTA DE LA VISTA
-- USUARIO: PRY2205_EFT_CON
-- ============================================================

SHOW USER;

SET NUMWIDTH 30

COLUMN NRO_TARJETA FORMAT 999999999999999999999999999999

SELECT *
FROM SYN_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;

SELECT COUNT(*) AS TOTAL_CLIENTES
FROM SYN_INFO_CLIENTE_COMPLETA;


-- ============================================================
-- CASO 3.2: OPTIMIZACION MEDIANTE INDICES
-- USUARIO: PRY2205_EFT
-- ============================================================

SHOW USER;


-- PLAN DE EJECUCION ANTES DEL INDICE

EXPLAIN PLAN SET STATEMENT_ID = 'ANTES_INDICES' FOR

SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'ANTES_INDICES',
        'TYPICAL'
    )
);


-- COMPROBACION DE INDICES EXISTENTES

SELECT
    i.table_name,
    i.index_name,
    c.column_name,
    c.column_position,
    i.uniqueness
FROM USER_INDEXES i
JOIN USER_IND_COLUMNS c
    ON i.index_name = c.index_name
WHERE i.table_name IN (
    'CLIENTE',
    'TARJETA_CLIENTE',
    'TIPO_CLIENTE',
    'PROFESION_OFICIO',
    'COMUNA',
    'REGION'
)
ORDER BY
    i.table_name,
    i.index_name,
    c.column_position;


-- CREACION DEL INDICE

CREATE INDEX IDX_TARJETA_NUMRUN_NRO
ON TARJETA_CLIENTE (NUMRUN, NRO_TARJETA);


-- ACTUALIZACION DE ESTADISTICAS

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => 'PRY2205_EFT',
        tabname => 'TARJETA_CLIENTE',
        cascade => TRUE
    );
END;
/


-- PLAN DE EJECUCION DESPUES DEL INDICE

EXPLAIN PLAN SET STATEMENT_ID = 'DESPUES_INDICES' FOR

SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'DESPUES_INDICES',
        'TYPICAL'
    )
);


-- COMPROBACION DEL INDICE

SELECT index_name,
       table_name,
       status
FROM USER_INDEXES
WHERE index_name = 'IDX_TARJETA_NUMRUN_NRO';


-- COMPARACION DE COSTOS DE EJECUCION

SELECT statement_id,
       plan_id,
       cost
FROM PLAN_TABLE
WHERE statement_id IN (
    'ANTES_INDICES',
    'DESPUES_INDICES'
)
AND id = 0
ORDER BY plan_id;


-- ============================================================
-- COMPROBACION FINAL DE LOS INFORMES
-- USUARIO: PRY2205_EFT_CON
-- ============================================================

SHOW USER;

SET NUMWIDTH 30

COLUMN NRO_TARJETA FORMAT 999999999999999999999999999999


-- INFORME DEL CASO 2

SELECT *
FROM SYN_COBRO_MENSUAL
ORDER BY fecha_proceso, nro_tarjeta;


-- INFORME DEL CASO 3.1

SELECT *
FROM SYN_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;


-- COMPROBACION FINAL DE REGISTROS

SELECT COUNT(*) AS TOTAL_COBROS
FROM SYN_COBRO_MENSUAL;

SELECT COUNT(*) AS TOTAL_CLIENTES
FROM SYN_INFO_CLIENTE_COMPLETA;


-- ============================================================
-- FIN EVALUACION FINAL TRANSVERSAL
-- ============================================================