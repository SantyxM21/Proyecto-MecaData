-- MecaData Vistas
--Inventario: unidades disponibles de cada repuesto en cada sede.
--se calcula como = cantidad = compras + traslados recibidos que llegan - traslados que salen - consumos
--Los traslados pendientes ya restan en la sede que sale los cancelados no cuentan.
CREATE VIEW INVENTARIO AS
SELECT  m.sede,
        m.repuesto,
        SUM(m.cantidad) AS cantidad
FROM ( -- Devuelve una tabla con la estrcutura -> sede / repuesto / cantidad (- o + dependiendo)
    SELECT c.sede, dc.repuesto, dc.cantidad
    FROM DETALLE_COMPRAS dc                     -- La cantidad que se compra de un repuesto
    JOIN COMPRAS c ON c.numero = dc.compra
    UNION ALL
    SELECT t.sede_llega, t.repuesto, t.cantidad
    FROM TRASLADOS t                            -- Cuando el traslado llego a la sede
    WHERE t.estado = 'R'
    UNION ALL
    SELECT t.sede_sale, t.repuesto, -t.cantidad
    FROM TRASLADOS t                            -- Cuando el traslado sale de la sede (pendiente o recibido)
    WHERE t.estado IN ('P', 'R')
    UNION ALL
    SELECT s.sede, co.repuesto, -co.cantidad
    FROM CONSUMOS co                            -- La cantidad de respuestos usados en reparaciones 
    JOIN SERVICIOS s ON s.numero = co.servicio
) m
GROUP BY m.sede, m.repuesto;

--Ganancia de cada sede en cada mes (AAAA-MM) en el que hubo movimientos de caja pagados.
--ganancia = total cobrado - total de compras pagadas - salarios mensuales de los empleados de la sede
CREATE VIEW GANANCIAS_SEDES AS
SELECT  t.sede,
        t.nombre,
        t.mes,
        t.totalCobrado,
        t.totalCompras,
        t.totalSalarios,
        t.totalCobrado - t.totalCompras - t.totalSalarios AS ganancia
FROM (
    SELECT  se.numero AS sede,
            se.nombre,
            me.mes,
            COALESCE((SELECT SUM(m.valor)   -- suma de todos los cobros de servicios
                        FROM COBROS c
                        JOIN MOVIMIENTOS m ON m.numero = c.movimiento
                        JOIN SERVICIOS s ON s.numero = c.orden
                        WHERE s.sede = se.numero AND m.estado = 'P'
                        AND TO_CHAR(m.fecha, 'YYYY-MM') = me.mes), 0) AS totalCobrado,
            COALESCE((SELECT SUM(m.valor)   -- suma de todos los pagos hechos a proveedores (resta)
                        FROM PAGOS pg
                        JOIN MOVIMIENTOS m ON m.numero = pg.movimiento
                        JOIN COMPRAS co ON co.numero = pg.compra
                        WHERE co.sede = se.numero AND m.estado = 'P'
                        AND TO_CHAR(m.fecha, 'YYYY-MM') = me.mes), 0) AS totalCompras,
            COALESCE((SELECT SUM(e.salario) -- la suma de los salarios de los empleados que ya trabajaban ese mes
                        FROM EMPLEADOS e
                        WHERE e.sede = se.numero
                        AND TO_CHAR(e.fecha_ingreso, 'YYYY-MM') <= me.mes), 0) AS totalSalarios
    FROM SEDES se
    -- arma la tabla de combinaciones sede × mes
    CROSS JOIN (SELECT DISTINCT TO_CHAR(m.fecha, 'YYYY-MM') AS mes
                FROM MOVIMIENTOS m
                WHERE m.estado = 'P') me
) t;

--Valor generado por cada tecnico en cada mes (AAAA-MM), con sus detalles de orden finalizados.
CREATE VIEW VALORES_TECNICOS AS
SELECT  p.cedula,
        p.nombre,
        p.apellido,
        e.sede,
        TO_CHAR(d.fecha_fin, 'YYYY-MM') AS mes,
        COUNT(*) AS trabajosFinalizados,
        SUM(d.valor_cobrado) AS valorGenerado,          -- este número no refleja la utilidad
        SUM(d.horas_trabajadas) AS horasTrabajadas,
        SUM(cs.tiempo_medio) AS horasEstimadas,
        SUM(d.horas_trabajadas) - SUM(cs.tiempo_medio) AS diferencia
FROM DETALLE_ORDENES d
JOIN EMPLEADOS e ON e.persona = d.tecnico
JOIN PERSONAS p ON p.cedula = e.persona
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE d.estado = 'F'
GROUP BY p.cedula, p.nombre, p.apellido, e.sede, TO_CHAR(d.fecha_fin, 'YYYY-MM');

--Cobros pagados de cada cliente: una fila por orden cobrada, con el vehiculo y la fecha del cobro.
CREATE VIEW COBROS_CLIENTES AS
SELECT  p.cedula,
        p.nombre,
        p.apellido,
        v.placa,
        s.numero AS orden,
        m.fecha,
        m.valor
FROM COBROS c
JOIN MOVIMIENTOS m ON m.numero = c.movimiento
JOIN SERVICIOS s ON s.numero = c.orden
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN PERSONAS p ON p.cedula = v.cliente
WHERE m.estado = 'P';

--Existencias y consumo de cada repuesto en cada sede, para saber cuales estan por agotarse.
CREATE VIEW REPUESTOS_POR_AGOTARSE AS
SELECT  i.sede,
        r.serie,
        r.nombre,
        i.cantidad AS cantidadDisponible,
        COALESCE(u.cantidadUsada, 0) AS cantidadUsada,
        COALESCE(ROUND(u.cantidadUsada / u.meses, 2), 0) AS consumoMensualPromedio
FROM INVENTARIO i       -- inventario trae los respuesto disponibles 
JOIN REPUESTOS r ON r.serie = i.repuesto
LEFT JOIN (             -- este left join trae los consumos
    SELECT  s.sede,
            co.repuesto,
            SUM(co.cantidad) AS cantidadUsada,
            COUNT(DISTINCT TO_CHAR(co.fecha_uso, 'YYYY-MM')) AS meses
    FROM CONSUMOS co
    JOIN SERVICIOS s ON s.numero = co.servicio
    GROUP BY s.sede, co.repuesto
) u ON u.sede = i.sede AND u.repuesto = i.repuesto;


CREATE VIEW COBERTURA_GARANTIAS AS
SELECT  g.numero AS garantia, s.numero AS orden, s.sede AS sede, v.placa AS placa, v.cliente AS cliente,
        cs.nombre AS servicio_cubierto, g.condiciones->>'descripcion' AS descripcion,
        g.fecha_inicio AS desde, g.fecha_fin AS hasta, (g.fecha_fin - CURRENT_DATE) AS dias_restantes,
        (g.condiciones->'cobertura'->>'meses')::INTEGER AS cobertura_meses,
        (g.condiciones->'cobertura'->>'km')::INTEGER AS cobertura_km,
        v.kilometraje AS km_actual,

        (SELECT string_agg(r.nombre, ', ' ORDER BY r.nombre)
         FROM jsonb_array_elements_text(g.condiciones->'piezas') p(serie)
         JOIN REPUESTOS r ON r.serie = p.serie) AS piezas_cubiertas,

        (SELECT string_agg(e, ', ')
         FROM jsonb_array_elements_text(g.condiciones->'exclusiones') e) AS exclusiones,

        (CURRENT_DATE BETWEEN g.fecha_inicio AND g.fecha_fin
            AND (g.condiciones->'cobertura'->>'km' IS NULL
                OR v.kilometraje <= g.km_inicio + (g.condiciones->'cobertura'->>'km')::INTEGER)) AS cubre_hoy,

        g.km_inicio + (g.condiciones->'cobertura'->>'km')::INTEGER AS mk_maximo
FROM GARANTIAS g
JOIN DETALLE_ORDENES d ON d.servicio = g.servicio AND d.item = g.item
JOIN SERVICIOS s ON s.numero = g.servicio
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE g.estado = 'V' AND s.estado = 'F' AND d.estado = 'F';

--Reservas: lo que aun necesitan los detalles en proceso de cada sede (requerido - consumido).
CREATE VIEW RESERVAS AS
SELECT  s.sede,
        rq.repuesto,
        SUM(GREATEST(rq.cantidad - COALESCE(co.cantidad, 0), 0)) AS cantidad
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
JOIN REQUERIMIENTOS rq ON rq.catalogo_servicio = d.catalogo_servicio
LEFT JOIN CONSUMOS co ON co.servicio = d.servicio AND co.item = d.item AND co.repuesto = rq.repuesto
WHERE s.estado = 'E' AND d.estado = 'E'
GROUP BY s.sede, rq.repuesto
HAVING SUM(GREATEST(rq.cantidad - COALESCE(co.cantidad, 0), 0)) > 0;

--Disponibles para traslado: libre = disponible - reservado - margen (consumo de los ultimos 3 meses / 3).
CREATE VIEW DISPONIBLES_TRASLADO AS
SELECT  i.sede,
        se.nombre AS nombreSede,
        i.repuesto,
        r.nombre,
        i.cantidad AS disponible,
        COALESCE(rs.cantidad, 0) AS reservado,
        COALESCE(m.margen, 0) AS margen,
        i.cantidad - COALESCE(rs.cantidad, 0) - COALESCE(m.margen, 0) AS libre
FROM INVENTARIO i
JOIN SEDES se ON se.numero = i.sede
JOIN REPUESTOS r ON r.serie = i.repuesto
LEFT JOIN RESERVAS rs ON rs.sede = i.sede AND rs.repuesto = i.repuesto
LEFT JOIN (             -- margen de seguridad
    SELECT  s.sede,
            co.repuesto,
            CEIL(SUM(co.cantidad) / 3.0)::INTEGER AS margen
    FROM CONSUMOS co
    JOIN SERVICIOS s ON s.numero = co.servicio
    JOIN DETALLE_ORDENES d ON d.servicio = co.servicio AND d.item = co.item
    WHERE d.estado <> 'C' AND co.fecha_uso > CURRENT_DATE - INTERVAL '3 months'
    GROUP BY s.sede, co.repuesto
) m ON m.sede = i.sede AND m.repuesto = i.repuesto;
