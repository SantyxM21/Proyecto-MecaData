-- MecaData SeguridadOK
-- Cuenta: Gerente (Sofia Martinez, S01)
SET SESSION AUTHORIZATION db3030303030;

-- Caso 1: La gerente de S01 consulta las ordenes en proceso de su sede: OS26-00000001
BEGIN;
SELECT SV_GERENTE.co_serviciosEnProcesoSede();
FETCH ALL IN "co_enProceso";
COMMIT;

-- Caso 2: Consulta el valor total de la compra C000000010 de su sede: 25 x 19000 + 5 x 60000 + 2 x 25000 = 825000
SELECT SV_GERENTE.co_valorTotalCompra('C000000010');
RESET SESSION AUTHORIZATION;


-- Cuenta: Tecnico (Camila Torres, S01)
SET SESSION AUTHORIZATION db5050505050;

-- Caso 3: Registra 2 horas y finaliza su trabajo (item 2 de OS26-00000001)
SELECT SV_TECNICO.up_detalle_servicio('OS26-00000001', 2, 'F', 2);
RESET SESSION AUTHORIZATION;

-- Cuenta: Tecnico (Jorge Ramirez, S02)
SET SESSION AUTHORIZATION db6060606060;

-- Caso 4: Consulta los repuestos por agotarse en su sede (S02)
BEGIN;
SELECT SV_TECNICO.co_repuestosPorAgotarseSede();
FETCH ALL IN "co_porAgotarse";
COMMIT;
RESET SESSION AUTHORIZATION;


-- Cuenta: Dueno
SET SESSION AUTHORIZATION dueno_red_automotriz;

-- Caso 5: Consulta los reportes: ganancias de las sedes y garantias vigentes
SELECT * FROM GANANCIAS_SEDES ORDER BY mes, sede;
SELECT garantia, orden, placa, servicio_cubierto, cubre_hoy FROM COBERTURA_GARANTIAS ORDER BY garantia;
RESET SESSION AUTHORIZATION;
