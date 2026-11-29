-- MecaData ComponentesNoOK
    --SV_SERVICIOS
-- Caso 1: El vehiculo ZZZ999 no esta registrado
-- FK_SERVICIOS_VEHICULO rechaza el insert
SELECT SV_SERVICIOS.ad('3030303030', 'ZZZ999');

-- Caso 2: Un servicio finalizado (OS26-00000002) no se puede modificar
-- tg_1_SERVICIOS_bu lanza 'No se pueden modificar los servicios finalizados'
SELECT SV_SERVICIOS.up('3030303030', 'OS26-00000002', 'C');

-- Caso 3: Los servicios no se pueden eliminar, ni siquiera los cancelados (OS26-00000004)
-- de lanza 'No se permite eliminar los servicios' y tg_2_SERVICIOS_bd rechaza el DELETE directo
SELECT SV_SERVICIOS.de('8080808080', 'OS26-00000004');
DELETE FROM SERVICIOS WHERE numero = 'OS26-00000004';

-- Caso 4: La sede S01 no tiene habilitado el servicio CS03
-- tg_1_DETALLE_ORDENES_bi lanza 'La sede no tiene habilitado ese servicio del catalogo'
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000001', 'CS03', NULL);

-- Caso 5: No se agregan detalles a un servicio finalizado (OS26-00000002)
-- tg_1_DETALLE_ORDENES_bi lanza 'Solo se pueden agregar detalles a los servicios en proceso'
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000002', 'CS01', NULL);

-- Caso 6: El item 2 de OS26-00000001 no tiene horas trabajadas, no se puede finalizar
-- CK_DETALLE_ORDENES_ESTADO_TECNICO rechaza el update
SELECT SV_SERVICIOS.up_detalle('5050505050', 'OS26-00000001', 2, 'F', NULL);

-- Caso 7: El item 9 no existe en la orden OS26-00000001
-- up_detalle lanza 'El detalle no existe o no esta asignado al tecnico'
SELECT SV_SERVICIOS.up_detalle('5050505050', 'OS26-00000001', 9, 'F', 2);

-- Caso 8: Quien ejecuta el detalle debe ser un tecnico (3030303030 es gerente)
-- FK_DETALLE_ORDENES_TECNICO rechaza el insert
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000001', 'CS01', '3030303030');

-- Caso 9: Ana (1010101010) es cliente, no empleada: no puede abrir servicios
-- ad lanza 'La persona no es empleado de ninguna sede'
SELECT SV_SERVICIOS.ad('1010101010', 'ABC123');

-- Caso 10: La gerente de S02 no puede agregar detalles a una orden de S01 (OS26-00000001)
-- ad_detalle lanza 'El servicio no existe o no pertenece a la sede del empleado'
SELECT SV_SERVICIOS.ad_detalle('8080808080', 'OS26-00000001', 'CS01', NULL);

-- Caso 11: El item 1 de OS26-00000001 es de 2020202020 otro tecnico no lo puede modificar
-- up_detalle lanza 'El detalle no existe o no esta asignado al tecnico'
SELECT SV_SERVICIOS.up_detalle('5050505050', 'OS26-00000001', 1, 'F', 1);

-- Caso 12: La orden OS26-00000001 tiene detalles en proceso, no se puede finalizar
-- tg_1_SERVICIOS_bu lanza 'No se puede finalizar un servicio con detalles en proceso'
SELECT SV_SERVICIOS.up('3030303030', 'OS26-00000001', 'F');

-- Caso 13: El tecnico 6060606060 trabaja en S02, no se le puede asignar un detalle de una orden de S01
-- tg_1_DETALLE_ORDENES_bi lanza 'El tecnico no trabaja en la sede del servicio'
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000001', 'CS01', '6060606060');

-- Caso 14: El item 2 de OS26-00000001 no tiene diagnostico, no se le pueden agregar recomendaciones
-- ad_recomendacion lanza 'El detalle no existe, no esta asignado al tecnico o no tiene diagnostico'
SELECT SV_SERVICIOS.ad_recomendacion('5050505050', 'OS26-00000001', 2, 'cambiar pastillas');

-- Caso 15: Los sintomas deben ser textos
-- CK_DETALLE_ORDENES_DIAGNOSTICO rechaza el update
SELECT SV_SERVICIOS.up_diagnostico('5050505050', 'OS26-00000001', 2,
    '{"sintomas": [12], "hallazgos": "Pastillas gastadas"}');

-- Caso 16: El diagnostico no admite llaves distintas a sintomas, hallazgos y recomendaciones
-- CK_DETALLE_ORDENES_DIAGNOSTICO rechaza el update
SELECT SV_SERVICIOS.up_diagnostico('5050505050', 'OS26-00000001', 2,
    '{"sintomas": ["chirrido"], "hallazgos": "Pastillas gastadas", "costo": 50000}');

-- Caso 17: S01 no tiene 50 kits de empaques de motor (R003)
-- tg_2_CONSUMOS_bi lanza 'No hay unidades suficientes del repuesto en la sede'
SELECT SV_SERVICIOS.ad_consumo('5050505050', 'OS26-00000001', 2, 'R003', 50, NULL);

-- Caso 18: La tecnica no puede indicar el precio del repuesto
-- ad_consumo lanza 'Solo el gerente de la sede puede indicar el precio del repuesto'
SELECT SV_SERVICIOS.ad_consumo('5050505050', 'OS26-00000001', 2, 'R001', 1, 10000);

-- Caso 19: El tecnico 2020202020 no esta asignado al item 2 de OS26-00000001
-- ad_consumo lanza 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede'
SELECT SV_SERVICIOS.ad_consumo('2020202020', 'OS26-00000001', 2, 'R001', 1, NULL);

-- Caso 20: El item 1 de OS26-00000001 ya esta finalizado, no se le registran consumos
-- tg_1_CONSUMOS_bi lanza 'Solo se registran consumos en detalles en proceso'
SELECT SV_SERVICIOS.ad_consumo('3030303030', 'OS26-00000001', 1, 'R005', 1, NULL);

-- Caso 21: Los consumos de un detalle finalizado no se modifican ni se eliminan
-- tg_1_CONSUMOS_bu lanza 'Solo se modifican los consumos de detalles en proceso'
-- tg_1_CONSUMOS_bd lanza 'Solo se eliminan los consumos de detalles en proceso'
SELECT SV_SERVICIOS.up_consumo('3030303030', 'OS26-00000001', 1, 'R001', 2);
SELECT SV_SERVICIOS.de_consumo('2020202020', 'OS26-00000002', 1, 'R002');

-- Caso 22: El precio de un consumo no cambia
-- tg_1_CONSUMOS_bu lanza 'De un consumo solo se puede modificar la cantidad'
UPDATE CONSUMOS SET precio_unidad = 1000 WHERE servicio = 'OS26-00000001' AND item = 2 AND repuesto = 'R002';

-- Caso 23: La cantidad corregida no puede superar el inventario de la sede
-- tg_1_CONSUMOS_bu lanza 'No hay unidades suficientes del repuesto en la sede'
SELECT SV_SERVICIOS.up_consumo('5050505050', 'OS26-00000001', 2, 'R002', 100);

    --SV_COMPRAS
-- Caso 24: El tecnico 2020202020 no registra compras
-- ad lanza 'El empleado no es gerente de ninguna sede'
SELECT SV_COMPRAS.ad('2020202020', '900123456');

-- Caso 25: El proveedor 900123456 no tiene precio de referencia para las pastillas (R002) y no se indica precio
-- tg_2_DETALLE_COMPRAS_bi lanza 'Se debe indicar el precio por unidad, el proveedor no tiene precio de referencia para ese repuesto'
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R002', 1, NULL);

-- Caso 26: La compra C01 ya tiene pago
-- tg_1_DETALLE_COMPRAS_bi lanza 'La compra ya tiene pago y no se puede modificar'
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C01', 'R001', 5, NULL);

-- Caso 27: El repuesto R001 ya esta en la compra C000000010
-- PK_DETALLE_COMPRAS rechaza el insert
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R001', 5, NULL);

-- Caso 28: La cantidad comprada debe ser mayor a cero
-- CK_DETALLE_COMPRAS_CANTIDAD rechaza el update
SELECT SV_COMPRAS.up_detalle('3030303030', 'C000000010', 'R001', 0, NULL);

-- Caso 29: La compra C01 ya tiene pago, no se puede eliminar
-- de lanza 'La compra ya tiene pago y no se puede eliminar' y la FK_PAGOS_COMPRA rechaza el DELETE directo
SELECT SV_COMPRAS.de('3030303030', 'C01');

-- Caso 30: La compra C000000010 ya tiene detalles, no se le puede cambiar el proveedor
-- tg_1_COMPRAS_bu lanza 'No se puede cambiar el proveedor de una compra que ya tiene detalles'
SELECT SV_COMPRAS.up('3030303030', 'C000000010', '900654321');

-- Caso 31: Un tecnico no modifica compras, aunque sean de su sede
-- up_detalle lanza 'La compra no existe o no pertenece a la sede del gerente'
SELECT SV_COMPRAS.up_detalle('2020202020', 'C000000010', 'R001', 1, NULL);

-- Caso 32: La gerente de S02 no puede eliminar una compra de S01
-- de lanza 'La compra no existe o no pertenece a la sede del gerente'
SELECT SV_COMPRAS.de('8080808080', 'C000000010');

-- Caso 33: S02 tiene un kit de embrague (R004) libre: S01 no lo puede comprar sin justificacion
-- tg_3_DETALLE_COMPRAS_bi lanza 'Hay disponibilidad en otras sedes: S02'
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R004', 1, 500000);

-- Caso 34: Bajar de 25 a 10 los filtros (R001) de C000000010: S02 tiene mas de 10 libres y cubre la compra completa
-- tg_2_DETALLE_COMPRAS_bu lanza 'Hay disponibilidad en otras sedes: S02'
SELECT SV_COMPRAS.up_detalle('3030303030', 'C000000010', 'R001', 10, NULL);

-- Caso 35: La justificacion de una compra forzada no puede estar vacia
-- CK_DETALLE_COMPRAS_JUSTIFICACION rechaza el insert
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R004', 1, 500000, '   ');

    --SV_TRASLADOS
-- Caso 36: Un traslado recibido (TR00000001) no se cancela ni se modifica
-- tg_1_TRASLADOS_bu lanza 'Solo se modifican los traslados pendientes'
SELECT SV_TRASLADOS.up('3030303030', 'TR00000001', 'C');

-- Caso 37: El gerente de S03 (1212121212), sede que envia, no registra el recibido de TR00000009
-- up lanza 'Solo el gerente de la sede que llega registra el recibido del traslado'
SELECT SV_TRASLADOS.up('1212121212', 'TR00000009', 'R');

-- Caso 38: La fecha de recibido no puede ser futura
-- tg_1_TRASLADOS_bu lanza 'La fecha de recibido del traslado no puede ser futura'
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = CURRENT_DATE + 1 WHERE numero = 'TR00000009';

-- Caso 39: De un traslado pendiente solo cambia el estado, no la cantidad
-- tg_1_TRASLADOS_bu lanza 'De un traslado solo se puede modificar el estado'
UPDATE TRASLADOS SET cantidad = 1 WHERE numero = 'TR00000009';

-- Caso 40: S01 no tiene 100 kits de empaques de motor (R003) para trasladar
-- tg_1_TRASLADOS_bi lanza 'La sede de salida no tiene unidades libres suficientes del repuesto'
SELECT SV_TRASLADOS.ad('8080808080', 'R003', 100, 'S01', NULL);

-- Caso 41: La sede de salida no puede ser la misma que recibe (S02)
-- CK_TRASLADOS_SEDES rechaza el insert
SELECT SV_TRASLADOS.ad('8080808080', 'R001', 1, 'S02', NULL);

-- Caso 42: Los traslados no se eliminan
-- de lanza 'No se permite eliminar los traslados' y tg_1_TRASLADOS_bd rechaza el DELETE directo
SELECT SV_TRASLADOS.de('8080808080', 'TR00000007');
DELETE FROM TRASLADOS WHERE numero = 'TR00000007';

-- Caso 43: S03 tiene 5 galones de aceite (R005) pero solo 2 libres: no puede trasladar 3
-- tg_1_TRASLADOS_bi lanza 'La sede de salida no tiene unidades libres suficientes del repuesto'
SELECT SV_TRASLADOS.ad('8080808080', 'R005', 3, 'S03', NULL);
