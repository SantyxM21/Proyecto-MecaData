-- MecaData CRUDE
/* CRUD de COMPRAS

COMO gerente
QUIERO mantener las compras de repuestos de mi sede
PARA PODER abastecer el inventario y saber cuanto se le debe a cada proveedor
-
Adicion
------------
Se debe asignar automaticamente el numero (C#########) y la fecha (hoy)
SQ_COMPRAS_numero y valores por omision de numero y fecha
La fecha de la compra no puede ser futura.
tg_1_COMPRAS_bi (tg.restringe)
Solo el gerente registra compras, y siempre para su propia sede.
SV_COMPRAS.ad (componente)
La compra la hace una sede existente a un proveedor registrado.
FK_COMPRAS_SEDE, FK_COMPRAS_PROVEEDOR
Cada detalle se identifica por el repuesto dentro de la compra: un repuesto aparece una sola vez por compra.
PK_DETALLE_COMPRAS, FK_DETALLE_COMPRAS_REPUESTO
La cantidad comprada debe ser mayor a cero.
CK_DETALLE_COMPRAS_CANTIDAD
Si no se indica el precio por unidad se toma el precio de referencia del proveedor
si el proveedor no tiene precio de referencia para ese repuesto, el precio se debe indicar.
tg_2_DETALLE_COMPRAS_bi (tg.automatiza)
No se compra un repuesto si otra sede puede trasladar toda la cantidad con sus unidades libres (su inventario
menos lo reservado por sus ordenes en proceso y su margen de seguridad), salvo que el gerente fuerce la compra
indicando una justificacion no vacia, que queda registrada en el detalle.
tg_3_DETALLE_COMPRAS_bi (tg.restringe), CK_DETALLE_COMPRAS_JUSTIFICACION, SV_COMPRAS.ad_detalle (componente),
DISPONIBLES_TRASLADO, RESERVAS (vistas), REQUERIMIENTOS
-
Modificacion
---------------------
Solo el gerente de la sede de la compra la modifica.
SV_COMPRAS.up, SV_COMPRAS.ad_detalle, SV_COMPRAS.up_detalle, SV_COMPRAS.de_detalle (componente)
Una compra que ya tiene pago no se puede modificar. De una compra solo cambia el proveedor,
y solo mientras no tenga detalles; el numero, la fecha y la sede no cambian.
tg_1_COMPRAS_bu (tg.restringe)
Los detalles de una compra que ya tiene pago no se agregan, no se modifican y no se eliminan.
tg_1_DETALLE_COMPRAS_bi, tg_1_DETALLE_COMPRAS_bu, tg_1_DETALLE_COMPRAS_bd (tg.restringe)
Si cambia la cantidad de un detalle sin justificacion, otra sede no puede cubrir la nueva cantidad completa con sus
unidades libres. Los detalles forzados (con justificacion) se modifican sin esa revision.
tg_2_DETALLE_COMPRAS_bu (tg.restringe)
Los pagos de las compras no se modifican ni se eliminan.
tg_1_PAGOS_bu, tg_1_PAGOS_bd (tg.restringe)
-
Eliminacion
-------------------
Solo el gerente de la sede de la compra la elimina.
SV_COMPRAS.de (componente)
Una compra que ya tiene pago no se puede eliminar.
SV_COMPRAS.de (componente), FK_PAGOS_COMPRA
Con la compra se eliminan sus detalles.
FK_DETALLE_COMPRAS_COMPRA (ON DELETE CASCADE) */


/* CRUD de SERVICIOS

COMO gerente
QUIERO mantener las ordenes de servicio de mi sede
PARA PODER llevar el control de los trabajos que se le hacen a cada vehiculo
-
Adicion
------------
Se debe asignar automaticamente el numero (OSAA-########), la fecha de inicio (hoy) y el estado (en proceso)
SQ_SERVICIOS_numero y valores por omision de numero, fecha_inicio y estado
La fecha de inicio no puede ser futura.
tg_1_SERVICIOS_bi (tg.restringe)
El servicio se realiza sobre un vehiculo registrado y en una sede existente.
FK_SERVICIOS_VEHICULO, FK_SERVICIOS_SEDE
Cada detalle se identifica por su item dentro del servicio y aplica un servicio del catalogo.
PK_DETALLE_ORDENES, CK_DETALLE_ORDENES_ITEM, FK_DETALLE_ORDENES_CATALOGO_SERVICIO
Solo se agregan detalles a servicios en proceso y de servicios del catalogo que la sede tiene habilitados.
El valor cobrado es el precio local de la sede; si no tiene, el precio base del catalogo.
SV_SERVICIOS.ad_detalle (componente)
Quien ejecuta el detalle debe ser un tecnico.
FK_DETALLE_ORDENES_TECNICO
-
Modificacion
---------------------
Los servicios finalizados o cancelados no se pueden modificar y la fecha de inicio no puede quedar en el futuro.
tg_1_SERVICIOS_bu (tg.restringe)
Al finalizar un servicio la fecha de fin se asigna automaticamente.
tg_2_SERVICIOS_bu (tg.automatiza), CK_SERVICIOS_ESTADO_FECHA_FIN, CK_SERVICIOS_FECHAS
Al cancelar un servicio sus detalles en proceso quedan cancelados automaticamente.
tg_1_SERVICIOS_au (tg.automatiza)
Un detalle solo se puede finalizar si tiene tecnico, horas trabajadas y fecha de fin.
CK_DETALLE_ORDENES_ESTADO_TECNICO, CK_DETALLE_ORDENES_ESTADO_FECHA_FIN, CK_DETALLE_ORDENES_FECHAS
Las horas trabajadas deben ser mayores a cero.
CK_DETALLE_ORDENES_HORAS_TRABAJADAS
El tecnico agrega recomendaciones al diagnostico de su trabajo sin reescribirlo.
SV_SERVICIOS.ad_recomendacion (componente), CK_DETALLE_ORDENES_DIAGNOSTICO
Los repuestos usados en un detalle los registra el tecnico asignado o el gerente de la sede;
solo el gerente puede indicar un precio por unidad distinto al precio de venta.
SV_SERVICIOS.ad_consumo (componente)
Solo se consumen repuestos en detalles en proceso. Si no se indica el precio por unidad,
se toma el precio de venta del repuesto. La fecha de uso es la de hoy.
tg_1_CONSUMOS_bi (tg.automatiza), valor por omision de fecha_uso, CK_REPUESTOS_PRECIO_VENTA
La fecha de uso no puede ser futura y la sede de la orden debe tener en su inventario la cantidad consumida.
tg_2_CONSUMOS_bi (tg.restringe), CK_CONSUMOS_CANTIDAD
Mientras el detalle esta en proceso, de un consumo solo se corrige la cantidad; si aumenta,
la sede debe tener las unidades adicionales. El precio cobrado no cambia.
SV_SERVICIOS.up_consumo (componente), tg_1_CONSUMOS_bu (tg.restringe)
-
Eliminacion
-------------------
No esta permitido eliminar un servicio; un servicio que no continua se cancela.
tg_2_SERVICIOS_bd (tg.restringe)
Un repuesto que no se uso se quita del detalle mientras este en proceso; sus unidades vuelven al inventario.
Al cancelar la orden, los consumos que quedan son repuestos gastados: no se borran ni se cobran.
SV_SERVICIOS.de_consumo (componente), tg_1_CONSUMOS_bd (tg.restringe) */


/* CRUD de TRASLADOS

COMO gerente
QUIERO solicitar repuestos a otras sedes y registrar cuando llegan
PARA PODER atender las ordenes de mi sede sin comprar lo que ya hay en la empresa
-
Adicion
------------
Se debe asignar automaticamente el numero (TR########) y la fecha de solicitud (hoy).
SQ_TRASLADOS_numero y valores por omision de numero y fecha_solicitud
Solo el gerente solicita traslados, y siempre para su propia sede (la sede que llega).
SV_TRASLADOS.ad (componente)
El traslado es de un repuesto registrado, entre dos sedes existentes y distintas, y la cantidad es mayor a cero.
FK_TRASLADOS_REPUESTO, FK_TRASLADOS_SEDE_LLEGA, FK_TRASLADOS_SEDE_SALE, CK_TRASLADOS_SEDES, CK_TRASLADOS_CANTIDAD
La fecha de solicitud no puede ser futura y la sede que sale debe tener la cantidad libre: su inventario
menos lo reservado por sus ordenes en proceso (lo que requieren sus servicios y aun no consumen) y su margen
de seguridad (un mes de consumo promedio).
tg_1_TRASLADOS_bi (tg.restringe), DISPONIBLES_TRASLADO, RESERVAS (vistas), REQUERIMIENTOS
Todo traslado empieza pendiente y sin fecha de recibido.
valor por omision de estado, T_ESTADO_TRASLADO, CK_TRASLADOS_ESTADO_FECHA_RECIBIDO
Mientras esta pendiente, el repuesto ya resta en la sede que sale pero aun no suma en la que llega.
INVENTARIO (vista)
-
Modificacion
---------------------
El traslado lo recibe el gerente de la sede que llega; lo cancela el gerente de cualquiera de las dos sedes.
SV_TRASLADOS.up (componente)
Solo se modifican los traslados pendientes, y de ellos solo cambia el estado (P a R o P a C).
Al recibir el traslado la fecha de recibido es la de hoy si no se indica, y no puede ser futura;
solo los recibidos tienen fecha de recibido.
tg_1_TRASLADOS_bu (tg.restringe, tg.automatiza), CK_TRASLADOS_ESTADO_FECHA_RECIBIDO, CK_TRASLADOS_FECHAS
Al recibirse, el repuesto suma en la sede que llega; al cancelarse, la sede que sale lo recupera.
INVENTARIO (vista)
-
Eliminacion
-------------------
Los traslados no se eliminan; uno que ya no se necesita o que se registro mal se cancela.
SV_TRASLADOS.de (componente), tg_1_TRASLADOS_bd (tg.restringe) */


/* CRUD de ORDENES

COMO gerente
QUIERO cerrar una orden de servicio de mi sede, cobrarla y dejar sus garantias
PARA PODER entregar el vehiculo y atender despues cualquier reclamo
-
Adicion
------------
Se debe asignar automaticamente la fecha del consumo (hoy), el numero (G##) y el estado (vigente) de la garantia,
y el numero (M##) y la fecha (hoy) del movimiento del cobro.
SQ_GARANTIAS_numero, SQ_MOVIMIENTOS_numero y valores por omision de fecha_uso, estado y numero de garantias,
y de numero y fecha de movimientos
El tecnico asignado o el gerente de la sede registran los consumos de repuestos del trabajo; un repuesto aparece
una sola vez por detalle y la cantidad debe ser mayor a cero.
SV_SERVICIOS.ad_consumo (componente), PK_CONSUMOS, FK_CONSUMOS_REPUESTO, FK_CONSUMOS_DETALLE_ORDEN, CK_CONSUMOS_CANTIDAD
Los consumos solo se registran en detalles en proceso y si la sede tiene existencias.
tg_1_CONSUMOS_bi, tg_2_CONSUMOS_bi
Al finalizar un detalle se genera sola su garantia (si el servicio del catalogo tiene plantilla):
empieza el dia que termina el detalle, dura los meses de la plantilla, guarda el kilometraje
del vehiculo y las piezas consumidas en el detalle. Cada detalle tiene a lo sumo una garantia.
tg_1_DETALLE_ORDENES_au (tg.automatiza), CK_CATALOGO_SERVICIOS_GARANTIA, CK_GARANTIAS_CONDICIONES,
CK_GARANTIAS_KM_INICIO, UK_GARANTIAS_DETALLE_ORDEN, FK_GARANTIAS_DETALLE_ORDEN
Al cerrar la orden se genera un cobro pendiente por el valor total (detalles no cancelados y repuestos consumidos).
SV_SERVICIOS.up_cierre (componente), UK_COBROS_ORDEN, FK_COBROS_MOVIMIENTO, FK_COBROS_ORDEN
-
Modificacion
---------------------
Solo se cierran las ordenes en proceso de la sede del empleado, con todos sus detalles finalizados o cancelados
y al menos uno finalizado.
SV_SERVICIOS.up_cierre (componente), tg_1_SERVICIOS_bu (tg.restringe)
Mientras el detalle esta en proceso, de un consumo solo se corrige la cantidad.
SV_SERVICIOS.up_consumo (componente), tg_1_CONSUMOS_bu (tg.restringe)
El cobro pendiente se paga una sola vez.
SV_SERVICIOS.up_cobro (componente)
De una garantia solo cambia el estado y solo si esta vigente: se reclama si cubre hoy, se anula o se vence.
tg_1_GARANTIAS_bu (tg.restringe), SV_SERVICIOS.up_garantia, SV_SERVICIOS.up_vencidas (componente)
-
Eliminacion
-------------------
Los consumos los quita el tecnico asignado o el gerente, y solo de detalles en proceso.
SV_SERVICIOS.de_consumo (componente), tg_1_CONSUMOS_bd (tg.restringe)
Las garantias no se eliminan.
tg_1_GARANTIAS_bd (tg.restringe)
-
Consulta
-------------------
Que cubre cada garantia vigente de una orden cerrada y si cubre hoy (fecha y kilometraje).
COBERTURA_GARANTIAS (vista), SV_SERVICIOS.co_garantias (componente) */
