-- MecaData DisparadoresNoOK
    --SERVICIOS

-- Caso 1: La fecha de inicio no puede ser futura
-- tg_1_SERVICIOS_bi lanza 'La fecha de inicio del servicio no puede ser futura'
INSERT INTO SERVICIOS (fecha_inicio, vehiculo, sede) VALUES (CURRENT_DATE + 1, 'ABC123', 'S01');

-- Caso 2: De una orden solo cambia el estado
-- tg_1_SERVICIOS_bu lanza 'De un servicio solo se puede modificar el estado'
UPDATE SERVICIOS SET vehiculo = 'DEF456' WHERE numero = 'OS26-00000001';


    --DETALLE_ORDENES

-- Caso 3: El valor cobrado no cambia
-- tg_1_DETALLE_ORDENES_bu lanza 'Del detalle no se puede cambiar el servicio, el item, el servicio del catalogo ni el valor cobrado'
UPDATE DETALLE_ORDENES SET valor_cobrado = 1 WHERE servicio = 'OS26-00000001' AND item = 1;

-- Caso 4: Los detalles no se eliminan
-- tg_1_DETALLE_ORDENES_bd lanza 'No se permite eliminar los detalles'
DELETE FROM DETALLE_ORDENES WHERE servicio = 'OS26-00000001' AND item = 1;


    --CONSUMOS

-- Caso 5: La fecha de uso no puede ser futura
-- tg_2_CONSUMOS_bi lanza 'La fecha de uso del repuesto no puede ser futura'
INSERT INTO CONSUMOS (cantidad, fecha_uso, repuesto, servicio, item) VALUES (1, CURRENT_DATE + 1, 'R002', 'OS26-00000001', 1);


    --GARANTIAS

-- Caso 6: De una garantia solo cambia el estado
-- tg_1_GARANTIAS_bu lanza 'De una garantia solo se puede modificar el estado'
UPDATE GARANTIAS SET fecha_fin = '2028-01-01' WHERE numero = 'G01';

-- Caso 7: Solo una garantia vigente cambia de estado (G05 ya fue reclamada)
-- tg_1_GARANTIAS_bu lanza 'Solo las garantias vigentes pueden cambiar de estado'
UPDATE GARANTIAS SET estado = 'V' WHERE numero = 'G05';

-- Caso 8: Las garantias no se eliminan
-- tg_1_GARANTIAS_bd lanza 'No se permite eliminar las garantias'
DELETE FROM GARANTIAS WHERE numero = 'G07';


    --COMPRAS

-- Caso 9: La fecha de la compra no puede ser futura
-- tg_1_COMPRAS_bi lanza 'La fecha de la compra no puede ser futura'
INSERT INTO COMPRAS (fecha, sede, proveedor) VALUES (CURRENT_DATE + 1, 'S01', '900123456');

-- Caso 10: Una compra pagada no se modifica
-- tg_1_COMPRAS_bu lanza 'La compra ya tiene pago y no se puede modificar'
UPDATE COMPRAS SET proveedor = '900654321' WHERE numero = 'C01';


    --PAGOS y COBROS

-- Caso 11: Los pagos no se modifican ni se eliminan
-- tg_1_PAGOS_bu y tg_1_PAGOS_bd lanzan 'Los pagos no se pueden modificar ni eliminar'
UPDATE PAGOS SET fecha_pago = CURRENT_DATE WHERE compra = 'C01';
DELETE FROM PAGOS WHERE compra = 'C01';

-- Caso 12: Un movimiento que ya es cobro no puede ser pago
-- tg_2_PAGOS_bi lanza 'El movimiento ya esta registrado como cobro, no puede ser tambien un pago'
INSERT INTO PAGOS (movimiento, fecha_pago, compra) VALUES ('M01', CURRENT_DATE, 'C09');

-- Caso 13: Un movimiento que ya es pago no puede ser cobro
-- tg_1_COBROS_bi lanza 'El movimiento ya esta registrado como pago, no puede ser tambien un cobro'
INSERT INTO COBROS (movimiento, medio_pago, fecha_expedido, orden) VALUES ('M02', 'E', CURRENT_DATE, 'OS26-00000018');


    --TRASLADOS

-- Caso 14: La fecha de solicitud no puede ser futura
-- tg_1_TRASLADOS_bi lanza 'La fecha de solicitud del traslado no puede ser futura'
INSERT INTO TRASLADOS (cantidad, fecha_solicitud, sede_llega, sede_sale, repuesto) VALUES (1, CURRENT_DATE + 1, 'S02', 'S01', 'R001');
