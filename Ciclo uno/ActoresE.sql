-- MecaData ActoresE
/*
SV_GERENTE
-- Servicios
ad_servicio(vehiculo VARCHAR) : VARCHAR
    Abre una orden de servicio en su sede y devuelve su numero
up_servicio(numero VARCHAR, estado VARCHAR) : VOID
    Finaliza o cancela una orden en proceso de su sede
de_servicio(numero VARCHAR) : VOID
    Las ordenes no se eliminan: siempre se rechaza
ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR) : INTEGER
    Agrega un trabajo a una orden en proceso de su sede y devuelve su item
co_valorTotalServicio(numero VARCHAR) : NUMERIC
    Valor total de una orden de su sede
co_serviciosEnProcesoSede() : REFCURSOR
    Ordenes en proceso de su sede
co_estadoServicioVehiculo(placa VARCHAR) : REFCURSOR
    Avance del servicio en proceso de un vehiculo
ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC) : VOID
    Registra un repuesto usado en un trabajo en proceso de su sede; puede indicar el precio o NULL (precio de venta)
up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Corrige la cantidad de un repuesto usado en un trabajo en proceso de su sede
de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR) : VOID
    Quita un repuesto que no se uso en un trabajo en proceso de su sede
-- Compras
ad_compra(proveedor VARCHAR) : VARCHAR
    Registra una compra de su sede y devuelve su numero
up_compra(numero VARCHAR, proveedor VARCHAR) : VOID
    Cambia el proveedor de una compra de su sede sin detalles ni pago
de_compra(numero VARCHAR) : VOID
    Elimina una compra de su sede que no tiene pago
ad_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR) : VOID
    Agrega un repuesto a una compra de su sede sin pago con justificacion la fuerza aunque otra sede lo tenga libre
up_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC) : VOID
    Cambia la cantidad o el precio de un repuesto de una compra sin pago
de_detalle_compra(compra VARCHAR, repuesto VARCHAR) : VOID
    Quita un repuesto de una compra de su sede sin pago
co_valorTotalCompra(numero VARCHAR) : NUMERIC
    Valor total de una compra de su sede
co_repuestosPorAgotarseSede() : REFCURSOR
    Repuestos por agotarse en su sede
-- Traslados
ad_traslado(repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR) : VARCHAR
    Solicita a otra sede un repuesto para su sede y devuelve el numero del traslado
up_traslado(numero VARCHAR, estado VARCHAR) : VOID
    Recibe un traslado pendiente que llega a su sede o cancela uno pendiente de su sede
de_traslado(numero VARCHAR) : VOID
    Los traslados no se eliminan: siempre se rechaza
co_disponiblesTraslado(repuesto VARCHAR) : REFCURSOR
    Otras sedes con unidades libres de un repuesto (o de todos), para pedir un traslado en vez de comprar
-- Ordenes
up_cierre_servicio(numero VARCHAR, medio_pago VARCHAR) : VARCHAR
    Cierra una orden en proceso de su sede, genera el cobro pendiente y devuelve el numero del movimiento
up_cobro_servicio(numero VARCHAR) : VOID
    Registra el pago del cobro pendiente de una orden de su sede
co_garantiasVehiculo(placa VARCHAR) : REFCURSOR
    Garantias vigentes de un vehiculo con lo que cubre cada una
up_garantia_servicio(garantia VARCHAR, estado VARCHAR) : VOID
    Reclama o anula una garantia vigente de su sede
up_garantiasVencidas() : INTEGER
    Marca como vencidas las garantias vigentes cuya fecha de fin ya paso y devuelve cuantas

SV_TECNICO
-- Servicios
ad_servicio(vehiculo VARCHAR) : VARCHAR
    Abre una orden de servicio en su sede y devuelve su numero
up_servicio(numero VARCHAR, estado VARCHAR) : VOID
    Finaliza o cancela una orden en proceso de su sede
de_servicio(numero VARCHAR) : VOID
    Las ordenes no se eliminan: siempre se rechaza
ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico_asignado VARCHAR) : INTEGER
    Agrega un trabajo a una orden en proceso de su sede y devuelve su item
co_valorTotalServicio(numero VARCHAR) : NUMERIC
    Valor total de una orden de su sede
co_serviciosEnProcesoSede() : REFCURSOR
    Ordenes en proceso de su sede
co_estadoServicioVehiculo(placa VARCHAR) : REFCURSOR
    Avance del servicio en proceso de un vehiculo
up_detalle_servicio(servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC) : VOID
    Registra las horas y el estado de un trabajo asignado a el
up_diagnostico_servicio(servicio VARCHAR, item INTEGER, diagnostico JSONB) : VOID
    Registra el diagnostico de un trabajo asignado a el
ad_recomendacion_servicio(servicio VARCHAR, item INTEGER, recomendacion VARCHAR) : VOID
    Agrega una recomendacion al diagnostico de un trabajo asignado a el
ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Registra un repuesto usado en un trabajo en proceso asignado a el, al precio de venta
up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Corrige la cantidad de un repuesto usado en un trabajo en proceso asignado a el
de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR) : VOID
    Quita un repuesto que no se uso en un trabajo en proceso asignado a el
-- Compras
co_valorTotalCompra(numero VARCHAR) : NUMERIC
    Valor total de una compra de su sede
co_repuestosPorAgotarseSede() : REFCURSOR
    Repuestos por agotarse en su sede
-- Ordenes
co_garantiasVehiculo(placa VARCHAR) : REFCURSOR
    Garantias vigentes de un vehiculo con lo que cubre cada una
*/
