-- MecaData SeguridadNoOK
-- Cuenta: Gerente (Sofia Martinez, S01)
SET SESSION AUTHORIZATION db3030303030;

-- Caso 1: No puede usar los servicios del tecnico
-- 'permiso denegado al esquema sv_tecnico'
SELECT SV_TECNICO.up_detalle_servicio('OS26-00000001', 3, 'F', 1);

-- Caso 2: No puede saltarse los servicios y leer la tabla directamente
-- 'permiso denegado a la tabla servicios'
SELECT * FROM SERVICIOS;

-- Caso 3: No puede usar el componente directamente (y con el, decir que es otro empleado)
-- 'permiso denegado al esquema sv_compras'
SELECT SV_COMPRAS.de('8080808080', 'C000000010');
RESET SESSION AUTHORIZATION;


-- Cuenta: Tecnico (Luis Perez, S01)
SET SESSION AUTHORIZATION db2020202020;

-- Caso 4: No puede usar los servicios del gerente (el tecnico no registra compras)
-- 'permiso denegado al esquema sv_gerente'
SELECT SV_GERENTE.ad_compra('900123456');

-- Caso 5: Ya no puede actuar como otro tecnico: el servicio lo identifica por su usuario.
-- El item 2 de OS26-00000001 es de Camila
-- up_detalle lanza 'El detalle no existe o no esta asignado al tecnico'
SELECT SV_TECNICO.up_detalle_servicio('OS26-00000001', 2, 'F', 3);
RESET SESSION AUTHORIZATION;


-- Cuenta: Dueno
SET SESSION AUTHORIZATION dueno_red_automotriz;

-- Caso 6: Solo consulta los reportes: no lee las tablas ni usa los servicios
-- 'permiso denegado a la tabla movimientos', 'permiso denegado al esquema sv_gerente'
SELECT * FROM MOVIMIENTOS;
SELECT SV_GERENTE.co_valorTotalCompra('C000000010');
RESET SESSION AUTHORIZATION;
