-- MecaData ActoresI
--Quien llama se identifica por su usuario de sesion ('db' + cedula), no por un parametro.
CREATE OR REPLACE FUNCTION fc_empleado_sesion()
RETURNS VARCHAR AS $$
DECLARE
    empleado VARCHAR;
BEGIN
    SELECT e.persona INTO empleado
    FROM EMPLEADOS e
    WHERE session_user LIKE 'db%' AND e.persona = SUBSTRING(session_user FROM 3);

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario % no es empleado de ninguna sede', session_user;
    END IF;

    RETURN empleado;
END;
$$ LANGUAGE plpgsql STABLE;


CREATE SCHEMA SV_GERENTE;

CREATE OR REPLACE FUNCTION SV_GERENTE.ad_servicio(vehiculo VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.ad(fc_empleado_sesion(), ad_servicio.vehiculo);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_servicio(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up(fc_empleado_sesion(), up_servicio.numero, up_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de(fc_empleado_sesion(), de_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR)
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.ad_detalle(fc_empleado_sesion(), ad_detalle_servicio.servicio, ad_detalle_servicio.catalogo_servicio, ad_detalle_servicio.tecnico);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_valorTotalServicio(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_SERVICIOS.co_valorTotal(fc_empleado_sesion(), co_valorTotalServicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_serviciosEnProcesoSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_enProceso(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_estadoServicioVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_estado(co_estadoServicioVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;






CREATE OR REPLACE FUNCTION SV_GERENTE.ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_consumo(fc_empleado_sesion(), ad_consumo_servicio.servicio, ad_consumo_servicio.item, ad_consumo_servicio.repuesto, ad_consumo_servicio.cantidad, ad_consumo_servicio.precio_unidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_consumo(fc_empleado_sesion(), up_consumo_servicio.servicio, up_consumo_servicio.item, up_consumo_servicio.repuesto, up_consumo_servicio.cantidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de_consumo(fc_empleado_sesion(), de_consumo_servicio.servicio, de_consumo_servicio.item, de_consumo_servicio.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_compra(proveedor VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_COMPRAS.ad(fc_empleado_sesion(), ad_compra.proveedor);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_compra(numero VARCHAR, proveedor VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.up(fc_empleado_sesion(), up_compra.numero, up_compra.proveedor);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_compra(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.de(fc_empleado_sesion(), de_compra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR DEFAULT NULL)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.ad_detalle(fc_empleado_sesion(), ad_detalle_compra.compra, ad_detalle_compra.repuesto, ad_detalle_compra.cantidad, ad_detalle_compra.precio_unidad, ad_detalle_compra.justificacion);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.up_detalle(fc_empleado_sesion(), up_detalle_compra.compra, up_detalle_compra.repuesto, up_detalle_compra.cantidad, up_detalle_compra.precio_unidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_detalle_compra(compra VARCHAR, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.de_detalle(fc_empleado_sesion(), de_detalle_compra.compra, de_detalle_compra.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_valorTotalCompra(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_COMPRAS.co_valorTotal(fc_empleado_sesion(), co_valorTotalCompra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_repuestosPorAgotarseSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_COMPRAS.co_porAgotarse(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

--Traslados
CREATE OR REPLACE FUNCTION SV_GERENTE.ad_traslado(repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_TRASLADOS.ad(fc_empleado_sesion(), ad_traslado.repuesto, ad_traslado.cantidad, ad_traslado.sede_sale, ad_traslado.detalle);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_traslado(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_TRASLADOS.up(fc_empleado_sesion(), up_traslado.numero, up_traslado.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_traslado(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_TRASLADOS.de(fc_empleado_sesion(), de_traslado.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_disponiblesTraslado(repuesto VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_TRASLADOS.co_disponibles(fc_empleado_sesion(), co_disponiblesTraslado.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE SCHEMA SV_TECNICO;

CREATE OR REPLACE FUNCTION SV_TECNICO.ad_servicio(vehiculo VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.ad(fc_empleado_sesion(), ad_servicio.vehiculo);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_servicio(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up(fc_empleado_sesion(), up_servicio.numero, up_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.de_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de(fc_empleado_sesion(), de_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico_asignado VARCHAR)
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.ad_detalle(fc_empleado_sesion(), ad_detalle_servicio.servicio, ad_detalle_servicio.catalogo_servicio, ad_detalle_servicio.tecnico_asignado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_valorTotalServicio(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_SERVICIOS.co_valorTotal(fc_empleado_sesion(), co_valorTotalServicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_serviciosEnProcesoSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_enProceso(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_estadoServicioVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_estado(co_estadoServicioVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_detalle_servicio(servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_detalle(fc_empleado_sesion(), up_detalle_servicio.servicio, up_detalle_servicio.item, up_detalle_servicio.estado, up_detalle_servicio.horas_trabajadas);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_diagnostico_servicio(servicio VARCHAR, item INTEGER, diagnostico JSONB)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_diagnostico(fc_empleado_sesion(), up_diagnostico_servicio.servicio, up_diagnostico_servicio.item, up_diagnostico_servicio.diagnostico);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.ad_recomendacion_servicio(servicio VARCHAR, item INTEGER, recomendacion VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_recomendacion(fc_empleado_sesion(), ad_recomendacion_servicio.servicio, ad_recomendacion_servicio.item, ad_recomendacion_servicio.recomendacion);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


--El tecnico no indica el precio: siempre se toma el precio de venta del repuesto.
CREATE OR REPLACE FUNCTION SV_TECNICO.ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_consumo(fc_empleado_sesion(), ad_consumo_servicio.servicio, ad_consumo_servicio.item, ad_consumo_servicio.repuesto, ad_consumo_servicio.cantidad, NULL);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_consumo(fc_empleado_sesion(), up_consumo_servicio.servicio, up_consumo_servicio.item, up_consumo_servicio.repuesto, up_consumo_servicio.cantidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de_consumo(fc_empleado_sesion(), de_consumo_servicio.servicio, de_consumo_servicio.item, de_consumo_servicio.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE OR REPLACE FUNCTION SV_TECNICO.co_valorTotalCompra(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_COMPRAS.co_valorTotal(fc_empleado_sesion(), co_valorTotalCompra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_repuestosPorAgotarseSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_COMPRAS.co_porAgotarse(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE OR REPLACE FUNCTION SV_TECNICO.co_garantiasVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_garantias(co_garantiasVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_cierre_servicio(numero VARCHAR, medio_pago VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.up_cierre(fc_empleado_sesion(), up_cierre_servicio.numero, up_cierre_servicio.medio_pago);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_cobro_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_cobro(fc_empleado_sesion(), up_cobro_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.co_garantiasVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_garantias(co_garantiasVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_garantia_servicio(garantia VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_garantia(fc_empleado_sesion(), up_garantia_servicio.garantia, up_garantia_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_garantiasVencidas()
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.up_vencidas();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;
