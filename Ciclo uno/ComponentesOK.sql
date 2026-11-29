-- MecaData ComponentesOK
    --SV_SERVICIOS
-- Caso 1: La gerente de S02 (8080808080) abre un servicio para el vehiculo GHI789.
-- Queda en la sede de la gerente, con el numero consecutivo, la fecha de hoy y el estado E
SELECT SV_SERVICIOS.ad('8080808080', 'GHI789');
SELECT * FROM SERVICIOS WHERE numero = (SELECT MAX(numero) FROM SERVICIOS);

-- Caso 2: Se le agrega un cambio de aceite a ese servicio.
-- Queda como item 1, en estado E y con el precio local de S02 (155000)
SELECT SV_SERVICIOS.ad_detalle('8080808080', (SELECT MAX(numero) FROM SERVICIOS), 'CS01', '6060606060');

-- Caso 3: A la orden OS26-00000001 (S01) se le agrega una revision de frenos.
-- Queda como item 2 y con el precio base (220000) porque S01 no tiene precio local
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000001', 'CS02', '5050505050');

-- Caso 4: El tecnico 2020202020 finaliza el item 1 de la orden OS26-00000001. Queda en F y con fecha de fin de hoy
SELECT SV_SERVICIOS.up_detalle('2020202020', 'OS26-00000001', 1, 'F', NULL);
SELECT item, estado, fecha_fin, valor_cobrado, tecnico, horas_trabajadas
FROM DETALLE_ORDENES WHERE servicio = 'OS26-00000001' ORDER BY item;

-- Caso 5: Valor total de la orden OS26-00000001: 160000 + 220000 + (1 x 25000) = 405000
SELECT SV_SERVICIOS.co_valorTotal('3030303030', 'OS26-00000001');

-- Caso 6: Estado del servicio del vehiculo ABC123: item 1 en F e item 2 en E
BEGIN;
SELECT SV_SERVICIOS.co_estado('ABC123');
FETCH ALL IN "co_estado";
COMMIT;

-- Caso 7: Se cancela el servicio abierto en el caso 1. Su detalle en proceso queda cancelado
SELECT SV_SERVICIOS.up('8080808080', (SELECT MAX(numero) FROM SERVICIOS), 'C');
SELECT servicio, item, estado FROM DETALLE_ORDENES WHERE servicio = (SELECT MAX(numero) FROM SERVICIOS);

-- Caso 8: Ordenes en proceso de la sede de la gerente 3030303030 (S01): OS26-00000001
BEGIN;
SELECT SV_SERVICIOS.co_enProceso('3030303030');
FETCH ALL IN "co_enProceso";
COMMIT;

-- Caso 9: El tecnico 2020202020 registra el diagnostico del item 1 de OS26-00000001 (sin recomendaciones)
-- y luego le agrega dos recomendaciones: quedan en el arreglo recomendaciones, sin tocar lo demas
SELECT SV_SERVICIOS.up_diagnostico('2020202020', 'OS26-00000001', 1,
    '{"sintomas": ["ruido en el motor"], "hallazgos": "Aceite por debajo del minimo"}');
SELECT SV_SERVICIOS.ad_recomendacion('2020202020', 'OS26-00000001', 1, 'revisar nivel cada 1000 km');
SELECT SV_SERVICIOS.ad_recomendacion('2020202020', 'OS26-00000001', 1, 'cambiar filtro en el proximo servicio');
SELECT diagnostico FROM DETALLE_ORDENES WHERE servicio = 'OS26-00000001' AND item = 1;

-- Caso 10: La tecnica 5050505050 registra 1 pastilla de freno (R002) en su trabajo en proceso
-- (item 2 de OS26-00000001) sin indicar precio: queda el precio de venta (60000) y la fecha de hoy.
-- Las pastillas de S01 bajan de 6 a 5
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R002';
SELECT SV_SERVICIOS.ad_consumo('5050505050', 'OS26-00000001', 2, 'R002', 1, NULL);
SELECT * FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2;
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R002';

-- Caso 11: La gerente de S01 (3030303030) registra 1 liquido de frenos (R006) con descuento (28000)
-- y 2 galones de aceite (R005) con precio NULL: el aceite queda al precio de venta (75000)
SELECT SV_SERVICIOS.ad_consumo('3030303030', 'OS26-00000001', 2, 'R006', 1, 28000);
SELECT SV_SERVICIOS.ad_consumo('3030303030', 'OS26-00000001', 2, 'R005', 2, NULL);
SELECT repuesto, cantidad, precio_unidad FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2 ORDER BY repuesto;

-- Caso 12: La tecnica corrige el aceite a 3 galones y quita el liquido de frenos, que no uso.
-- El liquido de frenos de S01 vuelve a 4 unidades
SELECT SV_SERVICIOS.up_consumo('5050505050', 'OS26-00000001', 2, 'R005', 3);
SELECT SV_SERVICIOS.de_consumo('5050505050', 'OS26-00000001', 2, 'R006');
SELECT repuesto, cantidad, precio_unidad FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2 ORDER BY repuesto;
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R006';

-- Caso 13: Valor total de OS26-00000001: 160000 + 220000 + (1 x 25000) + (1 x 60000) + (3 x 75000) = 690000
SELECT SV_SERVICIOS.co_valorTotal('3030303030', 'OS26-00000001');


    --SV_COMPRAS
-- Caso 14: La gerente de S01 (3030303030) abre una compra al proveedor 900123456.
-- Queda en la sede de la gerente, con el numero consecutivo C000000010 y la fecha de hoy
SELECT SV_COMPRAS.ad('3030303030', '900123456');
SELECT * FROM COMPRAS WHERE numero = 'C000000010';

-- Caso 15: Se agregan 25 filtros de aceite (R001) sin indicar precio.
-- Se toma el precio de referencia del proveedor (20000). Ninguna otra sede tiene 25 filtros libres
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R001', 25, NULL);

-- Caso 16: Se corrige el precio del detalle: el proveedor los deja a 19000
SELECT SV_COMPRAS.up_detalle('3030303030', 'C000000010', 'R001', NULL, 19000);
SELECT * FROM DETALLE_COMPRAS WHERE compra = 'C000000010';

-- Caso 17: El tecnico 2020202020 (S01) consulta el valor total de la compra: 25 x 19000 = 475000
SELECT SV_COMPRAS.co_valorTotal('2020202020', 'C000000010');

-- Caso 18: La gerente de S02 abre la compra C000000011 por error, le agrega un detalle,
-- quita el detalle y elimina la compra
SELECT SV_COMPRAS.ad('8080808080', '900654321');
SELECT SV_COMPRAS.ad_detalle('8080808080', 'C000000011', 'R002', 5, 44000);
SELECT SV_COMPRAS.de_detalle('8080808080', 'C000000011', 'R002');
SELECT SV_COMPRAS.de('8080808080', 'C000000011');
SELECT COUNT(*) AS comprasC5 FROM COMPRAS WHERE numero = 'C000000011';

-- Caso 19: Repuestos por agotarse en la sede de la gerente 3030303030 (S01).
-- Los filtros de aceite ya incluyen las 25 unidades de la compra C000000010
BEGIN;
SELECT SV_COMPRAS.co_porAgotarse('3030303030');
FETCH ALL IN "co_porAgotarse";
COMMIT;


    --SV_TRASLADOS
-- Caso 20: La gerente de S02 (8080808080) solicita 3 filtros de aceite (R001) a S01.
-- Queda con el numero consecutivo TR00000008, la fecha de hoy y en estado P.
-- Los filtros ya salen de S01 (bajan en 3) pero aun no llegan a S02
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;
SELECT SV_TRASLADOS.ad('8080808080', 'R001', 3, 'S01', 'Filtros para ordenes de la Sede Sur');
SELECT * FROM TRASLADOS WHERE numero = 'TR00000008';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 21: La gerente de S02 recibe el traslado: queda en R con la fecha de recibido de hoy
-- y los 3 filtros suman en S02
SELECT SV_TRASLADOS.up('8080808080', 'TR00000008', 'R');
SELECT numero, estado, fecha_solicitud, fecha_recibido FROM TRASLADOS WHERE numero = 'TR00000008';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 22: La gerente de S01 (3030303030), sede que envia, cancela el traslado pendiente TR00000006:
-- S01 recupera los 4 filtros y S02 no los recibe
SELECT SV_TRASLADOS.up('3030303030', 'TR00000006', 'C');
SELECT numero, estado, fecha_recibido FROM TRASLADOS WHERE numero = 'TR00000006';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 23: La gerente de S02 solicita 2 galones de aceite (R005) a S03: queda pendiente (TR00000009)
SELECT SV_TRASLADOS.ad('8080808080', 'R005', 2, 'S03', NULL);
SELECT numero, estado, sede_sale, sede_llega, repuesto, cantidad FROM TRASLADOS WHERE estado = 'P';


    --SV_COMPRAS y SV_TRASLADOS: disponibilidad en otras sedes
-- Caso 24: Lo libre del aceite (R005) en cada sede. S03 tiene 5 galones (ya salieron los 2 pendientes),
-- pero 2 estan reservados por su mantenimiento general en proceso (OS26-00000022) y 1 es su margen: le quedan 2 libres
SELECT * FROM DISPONIBLES_TRASLADO WHERE repuesto = 'R005' ORDER BY sede;

-- Caso 25: La gerente de S01 agrega 5 galones de aceite (R005) a la compra C000000010 sin indicar precio (60000).
-- Se permite comprar: ninguna sede tiene 5 libres, aunque S03 tiene 5 en inventario (estan reservados o son su margen)
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R005', 5, NULL);

-- Caso 26: S02 y S03 tienen liquido de frenos (R006) libre, pero la gerente de S01 fuerza la compra de 2
-- con una justificacion, que queda registrada en el detalle
BEGIN;
SELECT SV_TRASLADOS.co_disponibles('3030303030', 'R006');
FETCH ALL IN "co_disponibles";
COMMIT;
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R006', 2, NULL, 'El proveedor entrega hoy y el traslado tarda dos dias');
SELECT repuesto, cantidad, precio_unidad, justificacion FROM DETALLE_COMPRAS WHERE compra = 'C000000010' ORDER BY repuesto;
