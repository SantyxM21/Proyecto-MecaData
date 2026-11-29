-- MecaData TuplasOK
    --SERVICIOS
-- Caso 1: Una orden finalizada tiene fecha de fin y no es anterior a la de inicio
-- CK_SERVICIOS_FECHAS, CK_SERVICIOS_ESTADO_FECHA_FIN
INSERT INTO SERVICIOS (numero, fecha_inicio, vehiculo, sede) VALUES ('OS25-00000001', '2025-12-01', 'ABC123', 'S01');

    --DETALLE_ORDENES
-- Caso 2: Un detalle finalizado tiene fecha de fin, tecnico y horas, y la fecha de fin no es anterior a la de inicio
-- CK_DETALLE_ORDENES_FECHAS, CK_DETALLE_ORDENES_ESTADO_FECHA_FIN, CK_DETALLE_ORDENES_ESTADO_TECNICO
INSERT INTO DETALLE_ORDENES (item, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas) VALUES
    (1, 'F', '2025-12-01', '2025-12-02', 'CS02', 'OS25-00000001', '5050505050', 2);
SELECT * FROM DETALLE_ORDENES WHERE servicio = 'OS25-00000001';

UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2025-12-03' WHERE numero = 'OS25-00000001';
SELECT * FROM SERVICIOS WHERE numero = 'OS25-00000001';

    --GARANTIAS
-- Caso 3: La garantia termina despues de empezar
-- CK_GARANTIAS_FECHAS
INSERT INTO GARANTIAS (numero, fecha_inicio, fecha_fin, condiciones, servicio, item, km_inicio) VALUES
    ('GP1', '2025-12-02', '2026-06-02',
     '{"descripcion": "Cubre desgaste prematuro de pastillas", "cobertura": {"meses": 6, "km": 10000}, "piezas": [], "exclusiones": []}',
     'OS25-00000001', 1, 45000);
SELECT * FROM GARANTIAS WHERE numero = 'GP1';

    --TRASLADOS
-- Caso 4: Un traslado va entre sedes distintas; solo el recibido tiene fecha de recibido, y no es anterior a la solicitud
-- CK_TRASLADOS_SEDES, CK_TRASLADOS_ESTADO_FECHA_RECIBIDO, CK_TRASLADOS_FECHAS
INSERT INTO TRASLADOS (numero, cantidad, sede_llega, sede_sale, repuesto) VALUES ('TRP0001', 1, 'S02', 'S01', 'R001');
SELECT * FROM TRASLADOS WHERE numero = 'TRP0001';
UPDATE TRASLADOS SET estado = 'R' WHERE numero = 'TRP0001';
SELECT * FROM TRASLADOS WHERE numero = 'TRP0001';
