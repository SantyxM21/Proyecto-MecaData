-- MecaData DisparadoresOK
-- Preparacion: una orden de S01 con un cambio de aceite que consumio un filtro
INSERT INTO SERVICIOS (numero, vehiculo, sede) VALUES ('OS25-00000002', 'ABC123', 'S01');
INSERT INTO DETALLE_ORDENES (item, estado, fecha_inicio, catalogo_servicio, servicio, tecnico) VALUES
    (1, 'E', CURRENT_DATE, 'CS01', 'OS25-00000002', '2020202020');
INSERT INTO CONSUMOS (cantidad, repuesto, servicio, item) VALUES (1, 'R001', 'OS25-00000002', 1);

    --DETALLE_ORDENES
-- Caso 1: Al finalizar un detalle se genera sola su garantia: vigente, desde hoy, con el kilometraje del vehiculo
--      y las piezas consumidas
-- tg_1_DETALLE_ORDENES_au
UPDATE DETALLE_ORDENES SET estado = 'F', fecha_fin = CURRENT_DATE, horas_trabajadas = 1.5
WHERE servicio = 'OS25-00000002' AND item = 1;
SELECT * FROM GARANTIAS WHERE servicio = 'OS25-00000002';

    --GARANTIAS
-- Caso 2: De una garantia vigente solo cambia el estado: se reclama
-- tg_1_GARANTIAS_bu
UPDATE GARANTIAS SET estado = 'R' WHERE servicio = 'OS25-00000002' AND item = 1;
SELECT numero, estado FROM GARANTIAS WHERE servicio = 'OS25-00000002';

-- La orden se cierra para que no quede abierta en las consultas de ordenes en proceso
UPDATE SERVICIOS SET estado = 'F' WHERE numero = 'OS25-00000002';

    --COMPRAS
-- Caso 3: Mientras una compra no tenga detalles ni pago se le puede cambiar el proveedor
-- tg_1_COMPRAS_bu
INSERT INTO COMPRAS (numero, sede, proveedor) VALUES ('CP2', 'S01', '900654321');
UPDATE COMPRAS SET proveedor = '900777888' WHERE numero = 'CP2';
SELECT * FROM COMPRAS WHERE numero = 'CP2';

    --PAGOS
-- Caso 4: Un movimiento que no es cobro se registra como pago de la compra
-- tg_2_PAGOS_bi
INSERT INTO DETALLE_COMPRAS (cantidad, compra, repuesto) VALUES (2, 'CP2', 'R003');
INSERT INTO MOVIMIENTOS (numero, valor, descripcion, estado) VALUES
    ('MP1', (SELECT SUM(dc.cantidad * dc.precio_unidad) FROM DETALLE_COMPRAS dc WHERE dc.compra = 'CP2'), 'Pago compra CP2', 'P');
INSERT INTO PAGOS (movimiento, fecha_pago, compra) VALUES ('MP1', CURRENT_DATE, 'CP2');
SELECT * FROM PAGOS WHERE compra = 'CP2';
