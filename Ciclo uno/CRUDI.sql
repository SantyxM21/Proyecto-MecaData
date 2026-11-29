-- MecaData CRUDI
CREATE SCHEMA SV_SERVICIOS;

CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad(empleado VARCHAR, vehiculo VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_empleado VARCHAR;
    new_servicio VARCHAR;
BEGIN
    SELECT e.sede INTO sede_empleado
    FROM EMPLEADOS e
    WHERE e.persona = ad.empleado;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La persona no es empleado de ninguna sede';
    END IF;

    INSERT INTO SERVICIOS(vehiculo, sede)
    VALUES(ad.vehiculo, sede_empleado)
    RETURNING numero INTO new_servicio;
    RETURN new_servicio;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up(empleado VARCHAR, numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up.numero
                        AND e.persona = up.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    UPDATE SERVICIOS s
    SET estado = up.estado
    WHERE s.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_detalle(empleado VARCHAR, servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    new_item INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = ad_detalle.servicio
                        AND e.persona = ad_detalle.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(MAX(d.item), 0) + 1 INTO new_item
    FROM DETALLE_ORDENES d
    WHERE d.servicio = ad_detalle.servicio;

    INSERT INTO DETALLE_ORDENES(item, estado, fecha_inicio, catalogo_servicio, servicio, tecnico)
    VALUES(new_item, 'E', CURRENT_DATE, ad_detalle.catalogo_servicio, ad_detalle.servicio, ad_detalle.tecnico);
    RETURN new_item;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_detalle(tecnico VARCHAR, servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET estado = COALESCE(up_detalle.estado, d.estado),
        horas_trabajadas = COALESCE(up_detalle.horas_trabajadas, d.horas_trabajadas),
        fecha_fin = CASE WHEN up_detalle.estado = 'F' THEN CURRENT_DATE ELSE d.fecha_fin END
    WHERE d.servicio = up_detalle.servicio
        AND d.item = up_detalle.item
        AND d.tecnico = up_detalle.tecnico;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o no esta asignado al tecnico';
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_diagnostico(tecnico VARCHAR, servicio VARCHAR, item INTEGER, diagnostico JSONB)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET diagnostico = up_diagnostico.diagnostico
    WHERE d.servicio = up_diagnostico.servicio
        AND d.item = up_diagnostico.item
        AND d.tecnico = up_diagnostico.tecnico;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o no esta asignado al tecnico';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Agrega una recomendacion al diagnostico sin reescribir el JSON:
--jsonb_set reemplaza la llave recomendaciones por el arreglo actual (o [] si no hay) || la nueva.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_recomendacion(tecnico VARCHAR, servicio VARCHAR, item INTEGER, recomendacion VARCHAR)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET diagnostico = jsonb_set(d.diagnostico, '{recomendaciones}',
            COALESCE(d.diagnostico -> 'recomendaciones', '[]'::jsonb)
            || to_jsonb(ad_recomendacion.recomendacion))
    WHERE d.servicio = ad_recomendacion.servicio
        AND d.item = ad_recomendacion.item
        AND d.tecnico = ad_recomendacion.tecnico
        AND d.diagnostico IS NOT NULL;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe, no esta asignado al tecnico o no tiene diagnostico';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Lo registra el tecnico del detalle o el gerente de la sede; solo el gerente indica el precio.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
DECLARE
    es_gerente BOOLEAN;
BEGIN
    SELECT e.cargo = 'G' INTO es_gerente
    FROM DETALLE_ORDENES d
    JOIN SERVICIOS s ON s.numero = d.servicio
    JOIN EMPLEADOS e ON e.persona = ad_consumo.empleado
    WHERE d.servicio = ad_consumo.servicio
        AND d.item = ad_consumo.item
        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona);

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    IF NOT es_gerente AND ad_consumo.precio_unidad IS NOT NULL THEN
        RAISE EXCEPTION 'Solo el gerente de la sede puede indicar el precio del repuesto';
    END IF;

    INSERT INTO CONSUMOS(cantidad, precio_unidad, repuesto, servicio, item)
    VALUES(ad_consumo.cantidad, ad_consumo.precio_unidad, ad_consumo.repuesto, ad_consumo.servicio, ad_consumo.item);
END;
$$ LANGUAGE plpgsql;


--Corrige la cantidad de un repuesto consumido. Lo hace el tecnico asignado al detalle o el gerente de la sede.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d
                    JOIN SERVICIOS s ON s.numero = d.servicio
                    JOIN EMPLEADOS e ON e.persona = up_consumo.empleado
                    WHERE d.servicio = up_consumo.servicio
                        AND d.item = up_consumo.item
                        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona)) THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    UPDATE CONSUMOS co
    SET cantidad = up_consumo.cantidad
    WHERE co.servicio = up_consumo.servicio
        AND co.item = up_consumo.item
        AND co.repuesto = up_consumo.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El repuesto no esta registrado como consumo del detalle';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Quita un repuesto que no se uso. Lo hace el tecnico del detalle o el gerente de la sede.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.de_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d
                    JOIN SERVICIOS s ON s.numero = d.servicio
                    JOIN EMPLEADOS e ON e.persona = de_consumo.empleado
                    WHERE d.servicio = de_consumo.servicio
                        AND d.item = de_consumo.item
                        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona)) THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    DELETE FROM CONSUMOS co
    WHERE co.servicio = de_consumo.servicio
        AND co.item = de_consumo.item
        AND co.repuesto = de_consumo.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El repuesto no esta registrado como consumo del detalle';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Los servicios no se eliminan
CREATE OR REPLACE FUNCTION SV_SERVICIOS.de(empleado VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los servicios';
END;
$$ LANGUAGE plpgsql;


/* Valor total de un servicio (atributo derivado /valorTotal):
la suma de los valores cobrados en sus detalles mas la suma de (cantidad x precio por unidad)
de los repuestos consumidos en ellos. No se cuentan los detalles cancelados. */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_valorTotal(empleado VARCHAR, numero VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total_detalles NUMERIC;
    total_repuestos NUMERIC;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = co_valorTotal.numero
                        AND e.persona = co_valorTotal.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(SUM(d.valor_cobrado), 0) INTO total_detalles
    FROM DETALLE_ORDENES d
    WHERE d.servicio = co_valorTotal.numero AND d.estado <> 'C';

    SELECT COALESCE(SUM(co.cantidad * co.precio_unidad), 0) INTO total_repuestos
    FROM CONSUMOS co
    JOIN DETALLE_ORDENES d ON d.servicio = co.servicio AND d.item = co.item
    WHERE co.servicio = co_valorTotal.numero AND d.estado <> 'C';

    RETURN total_detalles + total_repuestos;
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber que ordenes de servicio de mi sede se encuentran en proceso
PARA PODER mantener un control oportuno de los trabajos que estan siendo realizados
-
Detalle
C: Numero de orden, placa, nombre y apellido del cliente y fecha de inicio.
F: Ordenes en estado E de la sede del empleado que consulta.
O: De la mas antigua a la mas reciente.
 */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_enProceso(empleado VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_enProceso';
BEGIN
    OPEN cur FOR
        SELECT  s.numero,
                s.vehiculo AS placa,
                p.nombre,
                p.apellido,
                s.fecha_inicio
        FROM SERVICIOS s
        JOIN VEHICULOS v ON v.placa = s.vehiculo
        JOIN PERSONAS p ON p.cedula = v.cliente
        JOIN EMPLEADOS e ON e.sede = s.sede
        WHERE s.estado = 'E' AND e.persona = co_enProceso.empleado
        ORDER BY s.fecha_inicio ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber como va la reparacion del vehiculo de un cliente
PARA PODER informarle al cliente el avance de su servicio
-
Detalle
C: Numero de orden, sede, fecha de inicio, servicio del catalogo y estado de cada detalle.
F: Placa del vehiculo y ordenes en estado E.
O: Por fecha de inicio.
 */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_estado(placa VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_estado';
BEGIN
    OPEN cur FOR
        SELECT  s.numero AS numeroOrden,
                s.sede AS sede,
                det.fecha_inicio AS fechaInicio,
                cat.nombre AS servicioRealizado,
                det.estado AS estadoServicio
        FROM SERVICIOS s
        JOIN DETALLE_ORDENES det ON det.servicio = s.numero
        JOIN CATALOGO_SERVICIOS cat ON cat.codigo = det.catalogo_servicio
        WHERE s.vehiculo = co_estado.placa AND s.estado = 'E'
        ORDER BY det.fecha_inicio ASC, det.item ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


/* 
Cierra la orden completa 
Todos sus detalles deben estar finalizados o cancelados
registra el cobro pendiente por el valor total y finaliza la orden.
Devuelve el numero del movimiento de caja. 
*/
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_cierre(empleado VARCHAR, numero VARCHAR, medio_pago VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    placa VARCHAR;
    total NUMERIC;
    nuevo_movimiento VARCHAR;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up_cierre.numero AND e.persona = up_cierre.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    IF (SELECT s.estado FROM SERVICIOS s WHERE s.numero = up_cierre.numero) <> 'E' THEN
        RAISE EXCEPTION 'Solo se pueden cerrar las ordenes en proceso';
    END IF;

    IF EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'E') THEN
        RAISE EXCEPTION 'No se puede cerrar la orden: tiene detalles en proceso (items: %)',
            (SELECT string_agg(d.item::TEXT, ', ' ORDER BY d.item)
            FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'E');
    END IF;

    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'F') THEN
        RAISE EXCEPTION 'No se puede cerrar una orden con detalles que no estan finalizados';
    END IF;

    total := SV_SERVICIOS.co_valorTotal(up_cierre.empleado, up_cierre.numero);
    SELECT s.vehiculo INTO placa FROM SERVICIOS s WHERE s.numero = up_cierre.numero;

    INSERT INTO MOVIMIENTOS (valor, descripcion, estado)
    VALUES (total, 'Cobro orden de servicio ' || placa, 'X')
    RETURNING MOVIMIENTOS.numero INTO nuevo_movimiento;

    INSERT INTO COBROS (movimiento, medio_pago, fecha_expedido, orden)
    VALUES (nuevo_movimiento, up_cierre.medio_pago, CURRENT_DATE, up_cierre.numero);

    UPDATE SERVICIOS s SET estado = 'F' WHERE s.numero = up_cierre.numero;

    RETURN nuevo_movimiento;
END;
$$ LANGUAGE plpgsql;

-- Registra el pago del cobro de una orden.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_cobro(empleado VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up_cobro.numero AND e.persona = up_cobro.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    UPDATE MOVIMIENTOS m
    SET estado = 'P', fecha = CURRENT_DATE
    FROM COBROS c
    WHERE c.movimiento = m.numero AND c.orden = up_cobro.numero AND m.estado = 'X';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La orden no tiene un cobro pendiente';
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Garantias vigentes de un vehiculo.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_garantias(placa VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_garantias';
BEGIN
    OPEN cur FOR
        SELECT  cg.garantia, cg.orden, cg.servicio_cubierto, cg.descripcion, cg.hasta,
                cg.cobertura_km, cg.mk_maximo, cg.km_actual, cg.piezas_cubiertas, cg.exclusiones, cg.cubre_hoy
        FROM COBERTURA_GARANTIAS cg
        WHERE cg.placa = co_garantias.placa
        ORDER BY cg.hasta ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;

-- Reclamo o anulacion 
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_garantia(empleado VARCHAR, garantia VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF up_garantia.estado NOT IN ('R', 'A') THEN
        RAISE EXCEPTION 'Una garantia solo se puede reclamar (R) o anular (A)';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM GARANTIAS g
                    JOIN SERVICIOS s ON s.numero = g.servicio
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE g.numero = up_garantia.garantia AND e.persona = up_garantia.empleado) THEN
        RAISE EXCEPTION 'La garantia no existe o no pertenece a la sede del empleado';
    END IF;

    IF up_garantia.estado = 'R' AND NOT EXISTS (SELECT 1 FROM COBERTURA_GARANTIAS cg
                                                WHERE cg.garantia = up_garantia.garantia AND cg.cubre_hoy) THEN
        RAISE EXCEPTION 'La garantia no cubre hoy (vencida por tiempo o por kilometraje)';
    END IF;

    UPDATE GARANTIAS g SET estado = up_garantia.estado WHERE g.numero = up_garantia.garantia;
END;
$$ LANGUAGE plpgsql;

-- Marca como vencidas las garantias cuya fecha fin ya paso.
--Retorna la cantidad que se anulo
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_vencidas()
RETURNS INTEGER AS $$
DECLARE
    garantias_anuladas INTEGER;
BEGIN
    UPDATE GARANTIAS g SET estado = 'X' WHERE g.estado = 'V' AND g.fecha_fin < CURRENT_DATE;
    GET DIAGNOSTICS garantias_anuladas = ROW_COUNT;
    RETURN garantias_anuladas;
END;
$$ LANGUAGE plpgsql;




CREATE SCHEMA SV_COMPRAS;

CREATE OR REPLACE FUNCTION SV_COMPRAS.ad(gerente VARCHAR, proveedor VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_gerente VARCHAR;
    new_compra VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = ad.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    INSERT INTO COMPRAS(sede, proveedor)
    VALUES(sede_gerente, ad.proveedor)
    RETURNING numero INTO new_compra;
    RETURN new_compra;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.up(gerente VARCHAR, numero VARCHAR, proveedor VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = up.numero
                        AND e.persona = up.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    UPDATE COMPRAS c
    SET proveedor = COALESCE(up.proveedor, c.proveedor)
    WHERE c.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.de(gerente VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = de.numero
                        AND e.persona = de.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = de.numero) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede eliminar';
    END IF;

    DELETE FROM COMPRAS c WHERE c.numero = de.numero;
END;
$$ LANGUAGE plpgsql;


--Con justificacion el gerente fuerza la compra aunque otra sede tenga el repuesto libre.
CREATE OR REPLACE FUNCTION SV_COMPRAS.ad_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR DEFAULT NULL)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = ad_detalle.compra
                        AND e.persona = ad_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    INSERT INTO DETALLE_COMPRAS(cantidad, precio_unidad, compra, repuesto, justificacion)
    VALUES(ad_detalle.cantidad, ad_detalle.precio_unidad, ad_detalle.compra, ad_detalle.repuesto, ad_detalle.justificacion);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.up_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = up_detalle.compra
                        AND e.persona = up_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    UPDATE DETALLE_COMPRAS dc
    SET cantidad = COALESCE(up_detalle.cantidad, dc.cantidad),
        precio_unidad = COALESCE(up_detalle.precio_unidad, dc.precio_unidad)
    WHERE dc.compra = up_detalle.compra AND dc.repuesto = up_detalle.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no pertenece a la compra';
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.de_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = de_detalle.compra
                        AND e.persona = de_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    DELETE FROM DETALLE_COMPRAS dc
    WHERE dc.compra = de_detalle.compra AND dc.repuesto = de_detalle.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no pertenece a la compra';
    END IF;
END;
$$ LANGUAGE plpgsql;


/* Valor total de una compra (atributo derivado /valorTotal):
la suma de (cantidad x precio por unidad) de sus detalles. */
CREATE OR REPLACE FUNCTION SV_COMPRAS.co_valorTotal(empleado VARCHAR, numero VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total NUMERIC;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = co_valorTotal.numero
                        AND e.persona = co_valorTotal.empleado) THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(SUM(dc.cantidad * dc.precio_unidad), 0) INTO total
    FROM DETALLE_COMPRAS dc
    WHERE dc.compra = co_valorTotal.numero;

    RETURN total;
END;
$$ LANGUAGE plpgsql;


/* COMO empleado
QUIERO conocer los repuestos cuyas existencias en mi sede estan por agotarse
PARA PODER avisar u ordenar un traslado o una compra antes de quedarnos sin ese repuesto
-
Detalle
C: Numero de serie y nombre del repuesto, cantidad disponible
(compras + traslados que llegan - traslados que salen - consumos),
cantidad usada y consumo mensual promedio.
F: Sede del empleado que consulta.
O: De menor a mayor por cantidad disponible.
 */
CREATE OR REPLACE FUNCTION SV_COMPRAS.co_porAgotarse(empleado VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_porAgotarse';
BEGIN
    OPEN cur FOR
        SELECT  ra.serie,
                ra.nombre,
                ra.cantidadDisponible,
                ra.cantidadUsada,
                ra.consumoMensualPromedio
        FROM REPUESTOS_POR_AGOTARSE ra
        JOIN EMPLEADOS e ON e.sede = ra.sede
        WHERE e.persona = co_porAgotarse.empleado
        ORDER BY ra.cantidadDisponible ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


CREATE SCHEMA SV_TRASLADOS;

--El gerente de la sede que necesita el repuesto lo solicita a otra sede
CREATE OR REPLACE FUNCTION SV_TRASLADOS.ad(gerente VARCHAR, repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_gerente VARCHAR;
    new_traslado VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = ad.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    INSERT INTO TRASLADOS(cantidad, detalle, sede_llega, sede_sale, repuesto)
    VALUES(ad.cantidad, ad.detalle, sede_gerente, ad.sede_sale, ad.repuesto)
    RETURNING numero INTO new_traslado;
    RETURN new_traslado;
END;
$$ LANGUAGE plpgsql;


--Lo recibe el gerente de la sede que llega lo cancela el de cualquiera de las dos sedes.
CREATE OR REPLACE FUNCTION SV_TRASLADOS.up(gerente VARCHAR, numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
DECLARE
    sede_gerente VARCHAR;
    llega VARCHAR;
BEGIN
    SELECT e.sede, t.sede_llega INTO sede_gerente, llega
    FROM TRASLADOS t
    JOIN EMPLEADOS e ON e.sede IN (t.sede_llega, t.sede_sale)
    WHERE t.numero = up.numero AND e.persona = up.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El traslado no existe o el empleado no es gerente de una de sus sedes';
    END IF;

    IF up.estado = 'R' AND sede_gerente <> llega THEN
        RAISE EXCEPTION 'Solo el gerente de la sede que llega registra el recibido del traslado';
    END IF;

    UPDATE TRASLADOS t
    SET estado = up.estado
    WHERE t.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


--Los traslados no se eliminan
CREATE OR REPLACE FUNCTION SV_TRASLADOS.de(gerente VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los traslados';
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber que otras sedes tienen libre un repuesto
PARA PODER pedir un traslado en lugar de comprarlo
-
Detalle
C: Sede, nombre de la sede, serie y nombre del repuesto, disponible, reservado, margen y libre.
F: Sedes distintas a la del gerente, con unidades libres, del repuesto indicado (todos si es NULL).
O: De mayor a menor por unidades libres.
 */
CREATE OR REPLACE FUNCTION SV_TRASLADOS.co_disponibles(gerente VARCHAR, repuesto VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_disponibles';
    sede_gerente VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = co_disponibles.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    OPEN cur FOR
        SELECT  dt.sede,
                dt.nombreSede,
                dt.repuesto,
                dt.nombre,
                dt.disponible,
                dt.reservado,
                dt.margen,
                dt.libre
        FROM DISPONIBLES_TRASLADO dt
        WHERE dt.sede <> sede_gerente
            AND dt.libre > 0
            AND (co_disponibles.repuesto IS NULL OR dt.repuesto = co_disponibles.repuesto)
        ORDER BY dt.libre DESC, dt.sede;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;
