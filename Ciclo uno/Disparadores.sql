-- MecaData Disparadores
    --Valores por omision
ALTER TABLE SERVICIOS ALTER COLUMN fecha_inicio SET DEFAULT CURRENT_DATE;
ALTER TABLE SERVICIOS ALTER COLUMN estado SET DEFAULT 'E'; --E: En proceso

ALTER TABLE GARANTIAS ALTER COLUMN estado SET DEFAULT 'V'; --V: Vigente
ALTER TABLE MOVIMIENTOS ALTER COLUMN fecha SET DEFAULT CURRENT_DATE;

--Consecutivo del numero de la orden (OSAA-########) con secuencia.
CREATE SEQUENCE SQ_SERVICIOS_numero OWNED BY SERVICIOS.numero;
SELECT setval('SQ_SERVICIOS_numero',
                (SELECT COALESCE(MAX(SPLIT_PART(numero, '-', 2)::INTEGER), 0) + 1 FROM SERVICIOS), false);
ALTER TABLE SERVICIOS ALTER COLUMN numero SET DEFAULT
    'OS' || TO_CHAR(CURRENT_DATE, 'YY') || '-' || LPAD(nextval('SQ_SERVICIOS_numero')::TEXT, 8, '0');


CREATE SEQUENCE SQ_GARANTIAS_numero OWNED BY GARANTIAS.numero;
SELECT setval('SQ_GARANTIAS_numero', (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM GARANTIAS), false);
ALTER TABLE GARANTIAS ALTER COLUMN numero SET DEFAULT 'G' || LPAD(nextval('SQ_GARANTIAS_numero')::TEXT, 2, '0');


CREATE SEQUENCE SQ_MOVIMIENTOS_numero OWNED BY MOVIMIENTOS.numero;
SELECT setval('SQ_MOVIMIENTOS_numero', (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM MOVIMIENTOS), false);
ALTER TABLE MOVIMIENTOS ALTER COLUMN numero SET DEFAULT 'M' || LPAD(nextval('SQ_MOVIMIENTOS_numero')::TEXT, 2, '0');

    --Adicionar

--Al crear un servicio, su fecha de inicio no puede ser futura.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_inicio > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de inicio del servicio no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_bi
    BEFORE INSERT ON SERVICIOS 
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_bi();


    --Modificar
--De un servicio solo se modifica el estado, y solo mientras esta en proceso: se finaliza o se cancela.
--El numero, la fecha de inicio, el vehiculo y la sede no cambian. Un servicio no se finaliza si tiene detalles en proceso.
--Al finalizar o cancelar se puede indicar la fecha de fin si no se indica, es la de hoy.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF OLD.estado = 'F' THEN
        RAISE EXCEPTION 'No se pueden modificar los servicios finalizados';
    END IF;

    IF OLD.estado = 'C' THEN
        RAISE EXCEPTION 'No se pueden modificar los servicios cancelados';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero -- Verifica que solo el estado es el que cambie
        OR NEW.fecha_inicio IS DISTINCT FROM OLD.fecha_inicio
        OR NEW.vehiculo IS DISTINCT FROM OLD.vehiculo
        OR NEW.sede IS DISTINCT FROM OLD.sede
        OR (NEW.estado = 'E' AND NEW.fecha_fin IS DISTINCT FROM OLD.fecha_fin) THEN
        RAISE EXCEPTION 'De un servicio solo se puede modificar el estado';
    END IF;

    IF NEW.estado = 'F' -- Si hay detalles en proceso no permite pasar a Finalizado
        AND EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = NEW.numero AND d.estado = 'E') THEN
        RAISE EXCEPTION 'No se puede finalizar un servicio con detalles en proceso';
    END IF;

    IF NEW.estado IN ('F', 'C') THEN
        IF NEW.fecha_fin IS NULL THEN
            NEW.fecha_fin := CURRENT_DATE;
        ELSIF NEW.fecha_fin > CURRENT_DATE THEN
            RAISE EXCEPTION 'La fecha de fin del servicio no puede ser futura';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_bu
    BEFORE UPDATE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_bu();


--Al cancelar un servicio, sus detalles de orden en proceso tambien quedan cancelados.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_au() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.estado = 'C' AND OLD.estado <> 'C' THEN
        UPDATE DETALLE_ORDENES
        SET estado = 'C'
        WHERE servicio = NEW.numero AND estado = 'E';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_au
    AFTER UPDATE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_au();


    --Eliminar
--No se permite eliminar los servicios de la base de datos
CREATE OR REPLACE FUNCTION fc_tg_2_SERVICIOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los servicios';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_SERVICIOS_bd
    BEFORE DELETE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_SERVICIOS_bd();


    --DETALLE_ORDENES
--Solo se agregan detalles a servicios en proceso y de servicios del catalogo que la sede tiene habilitados.
--El tecnico del detalle debe trabajar en la sede del servicio.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bi() RETURNS TRIGGER AS
$$
DECLARE
    estado_servicio VARCHAR;
    sede_servicio VARCHAR;
BEGIN
    SELECT s.estado, s.sede INTO estado_servicio, sede_servicio FROM SERVICIOS s WHERE s.numero = NEW.servicio;

    IF estado_servicio <> 'E' THEN
        RAISE EXCEPTION 'Solo se pueden agregar detalles a los servicios en proceso';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM OFERTAS_SERVICIOS o
                    WHERE o.sede = sede_servicio
                        AND o.catalogo_servicio = NEW.catalogo_servicio
                        AND o.habilitado = TRUE) THEN
        RAISE EXCEPTION 'La sede no tiene habilitado ese servicio del catalogo';
    END IF;

    IF EXISTS (SELECT 1 FROM EMPLEADOS e WHERE e.persona = NEW.tecnico AND e.sede <> sede_servicio) THEN
        RAISE EXCEPTION 'El tecnico no trabaja en la sede del servicio';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bi
    BEFORE INSERT ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bi();


--Los detalles solo se modifican mientras el servicio esta en proceso 
--Del detalle no cambian el servicio, el item, el servicio del catalogo ni el valor cobrado.
--El tecnico del detalle debe trabajar en la sede del servicio.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bu() RETURNS TRIGGER AS
$$
DECLARE
    estado_servicio VARCHAR;
    sede_servicio VARCHAR;
BEGIN
    SELECT s.estado, s.sede INTO estado_servicio, sede_servicio FROM SERVICIOS s WHERE s.numero = NEW.servicio;

    IF NEW.servicio IS DISTINCT FROM OLD.servicio
        OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.catalogo_servicio IS DISTINCT FROM OLD.catalogo_servicio
        OR NEW.valor_cobrado IS DISTINCT FROM OLD.valor_cobrado THEN
        RAISE EXCEPTION 'Del detalle no se puede cambiar el servicio, el item, el servicio del catalogo ni el valor cobrado';
    END IF;

    IF estado_servicio <> 'E'
        AND NOT (estado_servicio = 'C' AND OLD.estado = 'E' AND NEW.estado = 'C') THEN
        RAISE EXCEPTION 'Solo se pueden modificar los detalles de los servicios en proceso';
    END IF;

    IF NEW.tecnico IS DISTINCT FROM OLD.tecnico
        AND EXISTS (SELECT 1 FROM EMPLEADOS e WHERE e.persona = NEW.tecnico AND e.sede <> sede_servicio) THEN
        RAISE EXCEPTION 'El tecnico no trabaja en la sede del servicio';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bu
    BEFORE UPDATE ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bu();


--Los detalles no se eliminan
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los detalles';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bd
    BEFORE DELETE ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bd();


--El valor cobrado es el precio local de la sede si no tiene, el precio base del catalogo.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_ORDENES_bi() RETURNS TRIGGER AS
$$
BEGIN
    SELECT COALESCE(o.precio_local, cs.precio_base) INTO NEW.valor_cobrado
    FROM SERVICIOS s
    JOIN OFERTAS_SERVICIOS o ON o.sede = s.sede
    JOIN CATALOGO_SERVICIOS cs ON cs.codigo = o.catalogo_servicio
    WHERE s.numero = NEW.servicio AND o.catalogo_servicio = NEW.catalogo_servicio;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_ORDENES_bi
    BEFORE INSERT ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_ORDENES_bi();


    --CONSUMOS
    --Valores por omision
ALTER TABLE CONSUMOS ALTER COLUMN fecha_uso SET DEFAULT CURRENT_DATE;

    --Adicionar
--Solo se consumen repuestos en detalles en proceso.
--Si no se indica el precio por unidad, se toma el precio de venta del repuesto.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = NEW.servicio AND d.item = NEW.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se registran consumos en detalles en proceso';
    END IF;

    IF NEW.precio_unidad IS NULL THEN
        SELECT r.precio_venta INTO NEW.precio_unidad
        FROM REPUESTOS r
        WHERE r.serie = NEW.repuesto;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bi
    BEFORE INSERT ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bi();


--La fecha de uso no puede ser futura.
--La sede de la orden debe tener en su inventario la cantidad que se consume.
CREATE OR REPLACE FUNCTION fc_tg_2_CONSUMOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_uso > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de uso del repuesto no puede ser futura';
    END IF;

    IF COALESCE((SELECT i.cantidad
                FROM INVENTARIO i
                JOIN SERVICIOS s ON s.sede = i.sede
                WHERE s.numero = NEW.servicio AND i.repuesto = NEW.repuesto), 0) < NEW.cantidad THEN
        RAISE EXCEPTION 'No hay unidades suficientes del repuesto en la sede';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_CONSUMOS_bi
    BEFORE INSERT ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_CONSUMOS_bi();


    --Modificar
--Los consumos solo se modifican mientras el detalle esta en proceso.
--De un consumo solo cambia la cantidad si aumenta, la sede debe tener las unidades adicionales.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = OLD.servicio AND d.item = OLD.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se modifican los consumos de detalles en proceso';
    END IF;

    IF NEW.servicio IS DISTINCT FROM OLD.servicio
        OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.repuesto IS DISTINCT FROM OLD.repuesto
        OR NEW.precio_unidad IS DISTINCT FROM OLD.precio_unidad
        OR NEW.fecha_uso IS DISTINCT FROM OLD.fecha_uso THEN
        RAISE EXCEPTION 'De un consumo solo se puede modificar la cantidad';
    END IF;

    IF NEW.cantidad > OLD.cantidad
        AND COALESCE((SELECT i.cantidad
                    FROM INVENTARIO i
                    JOIN SERVICIOS s ON s.sede = i.sede
                    WHERE s.numero = NEW.servicio AND i.repuesto = NEW.repuesto), 0)
            < NEW.cantidad - OLD.cantidad THEN
        RAISE EXCEPTION 'No hay unidades suficientes del repuesto en la sede';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bu
    BEFORE UPDATE ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bu();


    --Eliminar
--Los consumos solo se eliminan mientras el detalle esta en proceso.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = OLD.servicio AND d.item = OLD.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se eliminan los consumos de detalles en proceso';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bd
    BEFORE DELETE ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bd();


    --COMPRAS
    --Valores por omision
ALTER TABLE COMPRAS ALTER COLUMN fecha SET DEFAULT CURRENT_DATE;

--Consecutivo del numero de la compra (C#########) con secuencia.
CREATE SEQUENCE SQ_COMPRAS_numero OWNED BY COMPRAS.numero;
SELECT setval('SQ_COMPRAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM COMPRAS), false);
ALTER TABLE COMPRAS ALTER COLUMN numero SET DEFAULT
    'C' || LPAD(nextval('SQ_COMPRAS_numero')::TEXT, 9, '0');

    --Adicionar
--Al registrar una compra, su fecha no puede ser futura
CREATE OR REPLACE FUNCTION fc_tg_1_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de la compra no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COMPRAS_bi
    BEFORE INSERT ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COMPRAS_bi();

    --Modificar
--Una compra pagada no se modifica. De una compra solo cambia el proveedor y solo mientras no tenga detalles
--el numero, la fecha y la sede no cambian
CREATE OR REPLACE FUNCTION fc_tg_1_COMPRAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.numero) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero
        OR NEW.fecha IS DISTINCT FROM OLD.fecha
        OR NEW.sede IS DISTINCT FROM OLD.sede THEN
        RAISE EXCEPTION 'De una compra solo se puede modificar el proveedor';
    END IF;

    IF NEW.proveedor IS DISTINCT FROM OLD.proveedor
        AND EXISTS (SELECT 1 FROM DETALLE_COMPRAS dc WHERE dc.compra = OLD.numero) THEN
        RAISE EXCEPTION 'No se puede cambiar el proveedor de una compra que ya tiene detalles';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COMPRAS_bu
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COMPRAS_bu();


    --DETALLE_COMPRAS
--No se agregan detalles a una compra que ya tiene pago.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = NEW.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bi();


--No se modifican los detalles de una compra que ya tiene pago
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.compra OR pg.compra = NEW.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bu
    BEFORE UPDATE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bu();


--No se eliminan los detalles de una compra que ya tiene pago.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bd() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bd
    BEFORE DELETE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bd();


--Si no se indica el precio por unidad se toma el precio de referencia del proveedor de la compra
--si el proveedor no tiene precio de referencia para ese repuesto, el precio se debe indicar.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.precio_unidad IS NULL THEN
        SELECT su.precio_referencia INTO NEW.precio_unidad
        FROM COMPRAS c
        JOIN SUMINISTROS su ON su.proveedor = c.proveedor
        WHERE c.numero = NEW.compra AND su.repuesto = NEW.repuesto;

        IF NEW.precio_unidad IS NULL THEN
            RAISE EXCEPTION 'Se debe indicar el precio por unidad, el proveedor no tiene precio de referencia para ese repuesto';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_COMPRAS_bi();


--No se compra un repuesto si otra sede puede trasladar toda la cantidad con sus unidades libres,
--salvo que el gerente fuerce la compra indicando una justificacion.
CREATE OR REPLACE FUNCTION fc_tg_3_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
DECLARE
    sedes TEXT;
BEGIN
    IF NEW.justificacion IS NULL THEN
        SELECT string_agg(dt.sede, ', ' ORDER BY dt.sede) INTO sedes --función para unir valor a un solo texto eje: ('S02, S03')
        FROM DISPONIBLES_TRASLADO dt
        JOIN COMPRAS c ON c.numero = NEW.compra
        WHERE dt.repuesto = NEW.repuesto AND dt.sede <> c.sede AND dt.libre >= NEW.cantidad;

        IF sedes IS NOT NULL THEN
            RAISE EXCEPTION 'Hay disponibilidad en otras sedes: %', sedes;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_3_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_3_DETALLE_COMPRAS_bi();


--Si cambia la cantidad de un detalle sin justificacion, otra sede no puede cubrir la nueva cantidad con sus unidades libres.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_COMPRAS_bu() RETURNS TRIGGER AS
$$
DECLARE
    sedes TEXT;
BEGIN
    IF NEW.cantidad IS DISTINCT FROM OLD.cantidad AND NEW.cantidad > 0 AND NEW.justificacion IS NULL THEN
        SELECT string_agg(dt.sede, ', ' ORDER BY dt.sede) INTO sedes --función para unir valor a un solo texto eje: ('S02, S03')
        FROM DISPONIBLES_TRASLADO dt
        JOIN COMPRAS c ON c.numero = NEW.compra
        WHERE dt.repuesto = NEW.repuesto AND dt.sede <> c.sede AND dt.libre >= NEW.cantidad;

        IF sedes IS NOT NULL THEN
            RAISE EXCEPTION 'Hay disponibilidad en otras sedes: %', sedes;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_COMPRAS_bu
    BEFORE UPDATE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_COMPRAS_bu();


    --PAGOS
--Los pagos de las compras no se modifican ni se eliminan
CREATE OR REPLACE FUNCTION fc_tg_1_PAGOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'Los pagos no se pueden modificar ni eliminar';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_PAGOS_bu
    BEFORE UPDATE ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_PAGOS_bu();


CREATE OR REPLACE FUNCTION fc_tg_1_PAGOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'Los pagos no se pueden modificar ni eliminar';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_PAGOS_bd
    BEFORE DELETE ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_PAGOS_bd();


    --MOVIMIENTOS
--Un movimiento de caja es un cobro o un pago, nunca los dos a la vez.
CREATE OR REPLACE FUNCTION fc_tg_2_PAGOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM COBROS co WHERE co.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como cobro, no puede ser tambien un pago';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_PAGOS_bi
    BEFORE INSERT ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_PAGOS_bi();


CREATE OR REPLACE FUNCTION fc_tg_1_COBROS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como pago, no puede ser tambien un cobro';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COBROS_bi
    BEFORE INSERT ON COBROS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COBROS_bi();


CREATE OR REPLACE FUNCTION fc_tg_1_COBROS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como pago, no puede ser tambien un cobro';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COBROS_bu
    BEFORE UPDATE OF movimiento ON COBROS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COBROS_bu();

-- GARANTIAS: se genera sola al finalizar un detalle.
-- Empieza el dia que termina el detalle, con el kilometraje actual del vehiculo y las piezas consumidas.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_au() RETURNS TRIGGER AS
$$
DECLARE
    plantilla JSONB;
    piezas JSONB;
    km_vehiculo INTEGER;
    meses INTEGER;
BEGIN
    SELECT cs.garantia INTO plantilla
    FROM CATALOGO_SERVICIOS cs
    WHERE cs.codigo = NEW.catalogo_servicio;

    IF plantilla IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT v.kilometraje INTO km_vehiculo
    FROM SERVICIOS s
    JOIN VEHICULOS v ON v.placa = s.vehiculo
    WHERE s.numero = NEW.servicio;

    SELECT COALESCE(jsonb_agg(c.repuesto), '[]'::jsonb) INTO piezas
    FROM CONSUMOS c
    WHERE c.servicio = NEW.servicio AND c.item = NEW.item;

    meses := (plantilla -> 'cobertura' ->> 'meses')::INTEGER;

    INSERT INTO GARANTIAS (fecha_inicio, fecha_fin, condiciones, servicio, item, km_inicio)
    VALUES (NEW.fecha_fin,
            NEW.fecha_fin + meses * INTERVAL '1 month',
            jsonb_set(plantilla, '{piezas}', piezas),
            NEW.servicio, NEW.item, km_vehiculo);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_au
    AFTER UPDATE OF estado ON DETALLE_ORDENES
    FOR EACH ROW
    WHEN (OLD.estado = 'E' AND NEW.estado = 'F')
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_au();

-- GARANTIAS: solo cambia el estado, y solo una garantia vigente puede reclamarse o anularse.
CREATE OR REPLACE FUNCTION fc_tg_1_GARANTIAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.numero IS DISTINCT FROM OLD.numero OR NEW.fecha_inicio IS DISTINCT FROM OLD.fecha_inicio
        OR NEW.fecha_fin IS DISTINCT FROM OLD.fecha_fin OR NEW.condiciones IS DISTINCT FROM OLD.condiciones
        OR NEW.servicio IS DISTINCT FROM OLD.servicio OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.km_inicio IS DISTINCT FROM OLD.km_inicio THEN
        RAISE EXCEPTION 'De una garantia solo se puede modificar el estado';
    END IF;

    IF NEW.estado IS DISTINCT FROM OLD.estado AND OLD.estado <> 'V' THEN
        RAISE EXCEPTION 'Solo las garantias vigentes pueden cambiar de estado';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_GARANTIAS_bu
    BEFORE UPDATE ON GARANTIAS
    FOR EACH ROW EXECUTE FUNCTION fc_tg_1_GARANTIAS_bu();

CREATE OR REPLACE FUNCTION fc_tg_1_GARANTIAS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar las garantias';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_GARANTIAS_bd
    BEFORE DELETE ON GARANTIAS
    FOR EACH ROW EXECUTE FUNCTION fc_tg_1_GARANTIAS_bd();


    --TRASLADOS
    --Valores por omision
ALTER TABLE TRASLADOS ALTER COLUMN fecha_solicitud SET DEFAULT CURRENT_DATE;
ALTER TABLE TRASLADOS ALTER COLUMN estado SET DEFAULT 'P'; --P: Pendiente

--Consecutivo del numero del traslado (TR########) con secuencia.
CREATE SEQUENCE SQ_TRASLADOS_numero OWNED BY TRASLADOS.numero;
SELECT setval('SQ_TRASLADOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 3)::INTEGER), 0) + 1 FROM TRASLADOS), false);
ALTER TABLE TRASLADOS ALTER COLUMN numero SET DEFAULT
    'TR' || LPAD(nextval('SQ_TRASLADOS_numero')::TEXT, 8, '0');

    --Adicionar
--La fecha de solicitud no puede ser futura.
--La sede de la que sale el repuesto debe tener libre la cantidad que se traslada.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_solicitud > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de solicitud del traslado no puede ser futura';
    END IF;

    IF COALESCE((SELECT dt.libre
                FROM DISPONIBLES_TRASLADO dt
                WHERE dt.sede = NEW.sede_sale AND dt.repuesto = NEW.repuesto), 0) < NEW.cantidad THEN
        RAISE EXCEPTION 'La sede de salida no tiene unidades libres suficientes del repuesto';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bi
    BEFORE INSERT ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bi();


    --Modificar
--Solo se modifican los traslados pendientes, y de ellos solo cambia el estado (se recibe o se cancela).
--Al recibirlo, si no se indica la fecha de recibido es la de hoy.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF OLD.estado <> 'P' THEN
        RAISE EXCEPTION 'Solo se modifican los traslados pendientes';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero
        OR NEW.cantidad IS DISTINCT FROM OLD.cantidad
        OR NEW.fecha_solicitud IS DISTINCT FROM OLD.fecha_solicitud
        OR NEW.detalle IS DISTINCT FROM OLD.detalle
        OR NEW.sede_llega IS DISTINCT FROM OLD.sede_llega
        OR NEW.sede_sale IS DISTINCT FROM OLD.sede_sale
        OR NEW.repuesto IS DISTINCT FROM OLD.repuesto THEN
        RAISE EXCEPTION 'De un traslado solo se puede modificar el estado';
    END IF;

    IF NEW.estado = 'R' AND NEW.fecha_recibido IS NULL THEN
        NEW.fecha_recibido := CURRENT_DATE;
    ELSIF NEW.fecha_recibido > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de recibido del traslado no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bu
    BEFORE UPDATE ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bu();


    --Eliminar
--Los traslados no se eliminan.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los traslados';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bd
    BEFORE DELETE ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bd();
