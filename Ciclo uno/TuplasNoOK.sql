-- MecaData TuplasNoOK
    --SERVICIOS
-- Caso 1: La fecha de fin no puede ser anterior a la de inicio
-- CK_SERVICIOS_FECHAS rechaza el insert
INSERT INTO SERVICIOS (fecha_inicio, fecha_fin, estado, vehiculo, sede) VALUES
    ('2026-11-05', '2026-11-01', 'F', 'ABC123', 'S01');

-- Caso 2: Una orden finalizada debe tener fecha de fin
-- CK_SERVICIOS_ESTADO_FECHA_FIN rechaza el insert
INSERT INTO SERVICIOS (fecha_inicio, fecha_fin, estado, vehiculo, sede) VALUES
    ('2026-11-05', NULL, 'F', 'ABC123', 'S01');


    --DETALLE_ORDENES
-- Caso 3: La fecha de fin de un detalle no puede ser anterior a la de inicio
-- CK_DETALLE_ORDENES_FECHAS rechaza el insert
INSERT INTO DETALLE_ORDENES (item, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas) VALUES
    (2, 'E', '2026-11-05', '2026-11-01', 'CS02', 'OS26-00000001', '5050505050', NULL);

-- Caso 4: Un detalle finalizado debe tener fecha de fin
-- CK_DETALLE_ORDENES_ESTADO_FECHA_FIN rechaza el insert
INSERT INTO DETALLE_ORDENES (item, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas) VALUES
    (2, 'F', '2026-11-05', NULL, 'CS02', 'OS26-00000001', '5050505050', 1);

-- Caso 5: Un detalle finalizado debe tener tecnico y horas trabajadas
-- CK_DETALLE_ORDENES_ESTADO_TECNICO rechaza el insert
INSERT INTO DETALLE_ORDENES (item, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas) VALUES
    (2, 'F', '2026-11-05', '2026-11-06', 'CS02', 'OS26-00000001', NULL, NULL);


    --GARANTIAS
-- Caso 6: La garantia no puede terminar antes de empezar
-- CK_GARANTIAS_FECHAS rechaza el insert
INSERT INTO GARANTIAS (fecha_inicio, fecha_fin, condiciones, servicio, item, km_inicio) VALUES
    ('2026-09-15', '2026-09-01',
     '{"descripcion": "Cubre fluidos", "cobertura": {"meses": 3, "km": 5000}, "piezas": [], "exclusiones": []}',
     'OS26-00000005', 2, 98000);


    --TRASLADOS
-- Caso 7: La sede de salida no puede ser la misma que recibe
-- CK_TRASLADOS_SEDES rechaza el insert
INSERT INTO TRASLADOS (cantidad, sede_llega, sede_sale, repuesto) VALUES (1, 'S01', 'S01', 'R001');

-- Caso 8: Un traslado recibido debe tener fecha de recibido (y solo los recibidos la tienen)
-- CK_TRASLADOS_ESTADO_FECHA_RECIBIDO rechaza el update
UPDATE TRASLADOS SET estado = 'C', fecha_recibido = '2026-11-26' WHERE numero = 'TR00000006';

-- Caso 9: La fecha de recibido no puede ser anterior a la de solicitud (TR00000006 se solicito el 2026-11-25)
-- CK_TRASLADOS_FECHAS rechaza el update
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-11-01' WHERE numero = 'TR00000006';
