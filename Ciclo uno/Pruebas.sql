-- MecaData Pruebas
/*
Laura Moreno, la gerente de la Sede Sur, revisa los repuestos por agotarse y ve que le quedan
pocas pastillas de freno. Decide hacerle un pedido a Frenos Ya LTDA. Mientras arma la compra
intenta incluir filtros de aceite sin decir el precio, pero no hay un precio de referencia de
Frenos Ya para ese repuesto. Luego corrige la
cantidad de pastillas y el precio que le dieron por telefono. Jorge, un tecnico de la sede,
intenta cambiar la cantidad de la compra y el sistema no lo deja, solo la gerente la modifica.
*/
BEGIN;

-- Paso 1 : Laura consulta los repuestos por agotarse de su sede y abre una compra
--      a "Frenos Ya LTDA". Queda con el numero consecutivo, la fecha de hoy y en la sede de Laura (S02).
SET SESSION AUTHORIZATION db8080808080;
SELECT SV_GERENTE.co_repuestosPorAgotarseSede();
FETCH ALL IN "co_porAgotarse";
CLOSE "co_porAgotarse";
SELECT set_config('prueba.compra', SV_GERENTE.ad_compra('900654321'), false);
RESET SESSION AUTHORIZATION;
SELECT * FROM COMPRAS WHERE numero = current_setting('prueba.compra');

-- Paso 2 : Laura agrega 12 pastillas de freno (R002) sin indicar precio
--      y se toma el precio de referencia del proveedor (45000). Luego intenta agregar filtros
--      de aceite (R001) sin precio. "Frenos Ya" no tiene precio de referencia para ese repuesto
--      y el sistema le pide indicarlo.
SET SESSION AUTHORIZATION db8080808080;
SELECT SV_GERENTE.ad_detalle_compra(current_setting('prueba.compra'), 'R002', 12, NULL);
DO $$
BEGIN
    PERFORM SV_GERENTE.ad_detalle_compra(current_setting('prueba.compra'), 'R001', 5, NULL);
    RAISE NOTICE 'FALLA LA PRUEBA: se agrego un detalle sin precio';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

RESET SESSION AUTHORIZATION;

-- Paso 3 : Laura se equivoca y deja la cantidad en cero el sistema
--      lo rechaza. Luego la corrige a 10 unidades a 44000 cada una.
SET SESSION AUTHORIZATION db8080808080;
DO $$
BEGIN
    PERFORM SV_GERENTE.up_detalle_compra(current_setting('prueba.compra'), 'R002', 0, NULL);
    RAISE NOTICE 'FALLA LA PRUEBA: se acepto una cantidad de cero';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
SELECT SV_GERENTE.up_detalle_compra(current_setting('prueba.compra'), 'R002', 10, 44000);

-- Paso 4 : Jorge, tecnico de la Sede Sur, intenta subir la cantidad de la compra
--      y el sistema lo rechaza: su rol no puede usar los servicios del gerente.
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db6060606060;
DO $$
BEGIN
    PERFORM SV_GERENTE.up_detalle_compra(current_setting('prueba.compra'), 'R002', 50, NULL);
    RAISE NOTICE 'FALLA LA PRUEBA: un tecnico modifico una compra';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 5 : Laura verifica que la compra quedo bien: un solo detalle de 10 pastillas
--      a 44000, valor total de 440000, y las pastillas disponibles en su sede aumentaron en 10.
RESET SESSION AUTHORIZATION;
SELECT  c.numero, c.fecha, c.sede, c.proveedor,
        dc.repuesto, dc.cantidad, dc.precio_unidad
FROM COMPRAS c
JOIN DETALLE_COMPRAS dc ON dc.compra = c.numero
WHERE c.numero = current_setting('prueba.compra');
SET SESSION AUTHORIZATION db8080808080;
SELECT SV_GERENTE.co_valorTotalCompra(current_setting('prueba.compra'));
SELECT SV_GERENTE.co_repuestosPorAgotarseSede();
FETCH ALL IN "co_porAgotarse";
RESET SESSION AUTHORIZATION;

ROLLBACK;


/*
Ana Gomez lleva su Chevrolet DEF-456 a la Sede Norte porque le toca el cambio de aceite.
La recibe Luis Perez, tecnico de la sede, que abre la orden de servicio y se asigna el
trabajo. Ana pregunta si de una vez le pueden hacer la alineacion, pero la Sede Norte no
tiene habilitado ese servicio. Luis tambien quiere pasarle la revision de frenos a Jorge,
pero Jorge trabaja en la Sede Sur. Camila, la otra tecnica de la sede, intenta registrar
horas en el trabajo de Luis y el sistema no la deja. Luis hace el cambio de aceite,
registra su diagnostico y sus horas, y cierra la orden para cobrarla.
*/
BEGIN;

-- Paso 1 : Luis abre la orden para el vehiculo DEF456.
--      Queda con el numero consecutivo, la fecha de hoy, en estado E y en la sede de Luis (S01).
SET SESSION AUTHORIZATION db2020202020;
SELECT set_config('prueba.orden', SV_TECNICO.ad_servicio('DEF456'), false);
RESET SESSION AUTHORIZATION;
SELECT * FROM SERVICIOS WHERE numero = current_setting('prueba.orden');

-- Paso 2 : Luis agrega el cambio de aceite (CS01) y se lo asigna a si mismo.
--      Queda como item 1, en estado E y con el precio local de S01 (160000).
--      Luego intenta agregar la alineacion (CS03), que S01 no tiene habilitada, y el sistema lo rechaza.
SET SESSION AUTHORIZATION db2020202020;
SELECT SV_TECNICO.ad_detalle_servicio(current_setting('prueba.orden'), 'CS01', '2020202020');
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_detalle_servicio(current_setting('prueba.orden'), 'CS03', '2020202020');
    RAISE NOTICE 'FALLA LA PRUEBA: se agrego un servicio que la sede no tiene habilitado';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 3 : Luis intenta agregar la revision de frenos (CS02) asignada a Jorge,
--      que trabaja en la Sede Sur, y el sistema lo rechaza.
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_detalle_servicio(current_setting('prueba.orden'), 'CS02', '6060606060');
    RAISE NOTICE 'FALLA LA PRUEBA: se asigno un trabajo a un tecnico de otra sede';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 4 : Camila intenta registrar horas en el trabajo de Luis y el sistema lo rechaza.
--      Luis intenta cerrar la orden con el cambio de aceite aun en proceso y el sistema lo rechaza.
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db5050505050;
DO $$
BEGIN
    PERFORM SV_TECNICO.up_detalle_servicio(current_setting('prueba.orden'), 1, 'F', 2);
    RAISE NOTICE 'FALLA LA PRUEBA: una tecnica registro trabajo en un detalle que no es suyo';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db2020202020;
DO $$
BEGIN
    PERFORM SV_TECNICO.up_servicio(current_setting('prueba.orden'), 'F');
    RAISE NOTICE 'FALLA LA PRUEBA: se finalizo una orden con detalles en proceso';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 5 : Luis registra el diagnostico y 1.5 horas, finaliza su trabajo y cierra la orden.
--      La fecha de fin se asigna automaticamente y el valor total a cobrar es 160000.
--      Se verifica que la orden y su detalle quedaron en F, con fecha de fin, tecnico, horas,
--      valor y diagnostico.
SELECT SV_TECNICO.up_diagnostico_servicio(current_setting('prueba.orden'), 1,
    '{"sintomas": ["testigo de cambio de aceite encendido"], "hallazgos": "Aceite degradado y filtro saturado", "recomendaciones": ["proximo cambio en 5000 km"]}');
SELECT SV_TECNICO.up_detalle_servicio(current_setting('prueba.orden'), 1, 'F', 1.5);
SELECT SV_TECNICO.up_servicio(current_setting('prueba.orden'), 'F');
SELECT SV_TECNICO.co_valorTotalServicio(current_setting('prueba.orden'));
RESET SESSION AUTHORIZATION;
SELECT  s.numero, s.estado AS estadoOrden, s.fecha_fin AS finOrden,
        d.item, d.estado AS estadoDetalle, d.fecha_fin AS finDetalle,
        d.tecnico, d.horas_trabajadas, d.valor_cobrado,
        d.diagnostico ->> 'hallazgos' AS hallazgos
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
WHERE s.numero = current_setting('prueba.orden');

ROLLBACK;


/*
Valentina Suarez, gerente de la Sede Centro, le agrega un cambio de embrague a la orden del Hyundai YZA864
y se lo asigna a Mateo Herrera. La sede no tiene kits de embrague, asi que intenta comprar uno a Motor Partes
SAS, pero el sistema lo rechaza: la Sede Sur tiene un kit libre. Valentina consulta que sedes tienen kits
libres y le pide el traslado a la Sede Sur. Mientras llega, Mateo intenta registrar el kit en su trabajo y
el sistema no lo deja porque la sede aun no lo tiene. Cuando el kit llega, Valentina lo recibe y Mateo lo
registra. Por ultimo, Valentina compra un kit de reserva: como ya ninguna sede tiene kits libres, se permite.
*/
BEGIN;
SELECT set_config('prueba.orden', (SELECT s.numero FROM SERVICIOS s WHERE s.vehiculo = 'YZA864' AND s.sede = 'S03' AND s.estado = 'E'), false);

-- Paso 1 : Valentina agrega el cambio de embrague (CS05) a la orden del YZA864 y se lo asigna a Mateo.
--      El trabajo aparta un kit de embrague (R004) en la Sede Centro (S03).
SET SESSION AUTHORIZATION db1212121212;
SELECT set_config('prueba.item', SV_GERENTE.ad_detalle_servicio(current_setting('prueba.orden'), 'CS05', '1313131313')::TEXT, false);
RESET SESSION AUTHORIZATION;
SELECT * FROM RESERVAS WHERE sede = 'S03' AND repuesto = 'R004';

-- Paso 2 : Valentina abre una compra a Motor Partes SAS e intenta comprar 1 kit de embrague.
--      El sistema lo rechaza porque la Sede Sur (S02) tiene un kit libre.
SET SESSION AUTHORIZATION db1212121212;
SELECT set_config('prueba.compra', SV_GERENTE.ad_compra('900777888'), false);
DO $$
BEGIN
    PERFORM SV_GERENTE.ad_detalle_compra(current_setting('prueba.compra'), 'R004', 1, NULL);
    RAISE NOTICE 'FALLA LA PRUEBA: se compro un repuesto que otra sede tenia libre';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 3 : Valentina consulta las sedes con kits libres y pide el traslado a S02. Queda pendiente:
--      el kit ya salio del inventario de S02 pero aun no llega a S03.
SELECT SV_GERENTE.co_disponiblesTraslado('R004');
FETCH ALL IN "co_disponibles";
CLOSE "co_disponibles";
SELECT set_config('prueba.traslado', SV_GERENTE.ad_traslado('R004', 1, 'S02', 'Kit de embrague para la orden de YZA864'), false);
RESET SESSION AUTHORIZATION;
SELECT * FROM TRASLADOS WHERE numero = current_setting('prueba.traslado');
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R004' AND sede IN ('S02', 'S03') ORDER BY sede;

-- Paso 4 : Mateo intenta registrar el kit en su trabajo y el sistema lo rechaza: S03 aun no lo tiene.
SET SESSION AUTHORIZATION db1313131313;
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), current_setting('prueba.item')::INTEGER, 'R004', 1);
    RAISE NOTICE 'FALLA LA PRUEBA: se consumio un repuesto que la sede no tiene';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;

-- Paso 5 : Valentina recibe el traslado (queda en R con la fecha de hoy) y Mateo registra el kit al precio
--      de venta. El kit ya no aparece reservado en S03.
SET SESSION AUTHORIZATION db1212121212;
SELECT SV_GERENTE.up_traslado(current_setting('prueba.traslado'), 'R');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db1313131313;
SELECT SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), current_setting('prueba.item')::INTEGER, 'R004', 1);
RESET SESSION AUTHORIZATION;
SELECT * FROM TRASLADOS WHERE numero = current_setting('prueba.traslado');
SELECT * FROM CONSUMOS WHERE servicio = current_setting('prueba.orden') AND repuesto = 'R004';
SELECT * FROM RESERVAS WHERE sede = 'S03' AND repuesto = 'R004';

-- Paso 6 : Valentina compra un kit de reserva. Ninguna sede tiene kits libres, asi que se permite sin
--      justificacion, al precio de referencia del proveedor.
SET SESSION AUTHORIZATION db1212121212;
SELECT SV_GERENTE.ad_detalle_compra(current_setting('prueba.compra'), 'R004', 1, NULL);
RESET SESSION AUTHORIZATION;
SELECT * FROM DETALLE_COMPRAS WHERE compra = current_setting('prueba.compra');

ROLLBACK;


/*
Ana Gomez lleva su Chevrolet DEF456 a la Sede Norte porque los frenos le hacen ruido.
Sofia Martinez, la gerente de la sede, abre la orden y le asigna la revision de frenos a Luis Perez.
Luis intenta cargar 999 pastillas de freno y la sede no las tiene; carga un filtro de aceite por
error y lo quita; luego carga las 2 pastillas que usa de verdad. Camila, la otra tecnica, intenta
cargar un consumo en el trabajo de Luis y el sistema no la deja. Sofia intenta cerrar la orden con
el trabajo aun en proceso y tampoco puede. Luis finaliza su trabajo y se genera sola la garantia.
Laura Moreno, gerente de la Sede Sur, intenta cerrar la orden de Ana y el sistema no la deja.
Sofia cierra la orden, que queda con un cobro pendiente, y despues registra el pago. Tiempo despues,
Ana vuelve porque los frenos siguen sonando: Sofia consulta las garantias del vehiculo,
ve que la de la revision cubre y la reclama.
*/
BEGIN;

-- Paso 1 : Sofia abre la orden para DEF456 y le agrega la revision de frenos (CS02) asignada a Luis.
--      Queda en estado E, en la sede de Sofia (S01), con el precio base del catalogo (220000)
--      porque S01 no tiene precio local para ese servicio.
SET SESSION AUTHORIZATION db3030303030;
SELECT set_config('prueba.orden', SV_GERENTE.ad_servicio('DEF456'), false);
SELECT SV_GERENTE.ad_detalle_servicio(current_setting('prueba.orden'), 'CS02', '2020202020');
RESET SESSION AUTHORIZATION;
SELECT * FROM SERVICIOS WHERE numero = current_setting('prueba.orden');

-- Paso 2 : Luis intenta cargar 999 pastillas (R002) y el sistema lo rechaza: la sede no tiene tantas.
--      Luego carga por error 1 filtro de aceite (R001), lo quita, y carga las 2 pastillas, que quedan al precio de venta (60000).
--      Al final el detalle solo tiene el consumo de las pastillas.
SET SESSION AUTHORIZATION db2020202020;
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), 1, 'R002', 999);
    RAISE NOTICE 'FALLA LA PRUEBA: se consumieron mas repuestos de los que tiene la sede';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
SELECT SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), 1, 'R001', 1);
SELECT SV_TECNICO.de_consumo_servicio(current_setting('prueba.orden'), 1, 'R001');
SELECT SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), 1, 'R002', 2);
RESET SESSION AUTHORIZATION;
SELECT servicio, item, repuesto, cantidad, precio_unidad, fecha_uso
FROM CONSUMOS WHERE servicio = current_setting('prueba.orden');

-- Paso 3 : Camila intenta cargar un consumo en el trabajo de Luis y el sistema lo rechaza.
--      Sofia intenta cerrar la orden con el trabajo aun en proceso y el sistema lo rechaza.
SET SESSION AUTHORIZATION db5050505050;
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), 1, 'R001', 1);
    RAISE NOTICE 'FALLA LA PRUEBA: una tecnica registro un consumo en un detalle que no es suyo';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db3030303030;
DO $$
BEGIN
    PERFORM SV_GERENTE.up_cierre_servicio(current_setting('prueba.orden'), 'E');
    RAISE NOTICE 'FALLA LA PRUEBA: se cerro una orden con detalles en proceso';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 4 : Luis registra 1.5 horas y finaliza su trabajo. Al finalizarlo se genera sola la garantia:
--      vigente, desde hoy, por los 6 meses de la plantilla de CS02, con el kilometraje actual del
--      vehiculo y la pieza consumida (R002).
--      Luego intenta cargar otro consumo en el trabajo ya finalizado y el sistema lo rechaza.
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db2020202020;
SELECT SV_TECNICO.up_detalle_servicio(current_setting('prueba.orden'), 1, 'F', 1.5);
RESET SESSION AUTHORIZATION;
SELECT g.numero, g.estado, g.fecha_inicio, g.fecha_fin, g.km_inicio, g.condiciones -> 'piezas' AS piezas
FROM GARANTIAS g WHERE g.servicio = current_setting('prueba.orden');
SET SESSION AUTHORIZATION db2020202020;
DO $$
BEGIN
    PERFORM SV_TECNICO.ad_consumo_servicio(current_setting('prueba.orden'), 1, 'R001', 1);
    RAISE NOTICE 'FALLA LA PRUEBA: se registro un consumo en un detalle finalizado';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 5 : Laura, gerente de la Sede Sur, intenta cerrar la orden de la Sede Norte y el sistema lo rechaza.
--      Sofia la cierra con pago en efectivo: la orden queda en F y se genera un cobro pendiente por
--      el valor total (220000 + 2 x 60000 = 340000). Sofia intenta cerrarla otra vez y el sistema lo rechaza.
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db8080808080;
DO $$
BEGIN
    PERFORM SV_GERENTE.up_cierre_servicio(current_setting('prueba.orden'), 'E');
    RAISE NOTICE 'FALLA LA PRUEBA: una gerente cerro una orden de otra sede';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION db3030303030;
SELECT SV_GERENTE.up_cierre_servicio(current_setting('prueba.orden'), 'E');
DO $$
BEGIN
    PERFORM SV_GERENTE.up_cierre_servicio(current_setting('prueba.orden'), 'E');
    RAISE NOTICE 'FALLA LA PRUEBA: se cerro dos veces la misma orden';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;
SELECT s.numero, s.estado AS estadoOrden, c.medio_pago, m.valor, m.estado AS estadoCobro
FROM SERVICIOS s
JOIN COBROS c ON c.orden = s.numero
JOIN MOVIMIENTOS m ON m.numero = c.movimiento
WHERE s.numero = current_setting('prueba.orden');

-- Paso 6 : Sofia registra el pago: el cobro pasa a P. Si intenta registrarlo otra vez, el sistema lo rechaza
--      porque ya no hay un cobro pendiente.
SET SESSION AUTHORIZATION db3030303030;
SELECT SV_GERENTE.up_cobro_servicio(current_setting('prueba.orden'));
DO $$
BEGIN
    PERFORM SV_GERENTE.up_cobro_servicio(current_setting('prueba.orden'));
    RAISE NOTICE 'FALLA LA PRUEBA: se pago dos veces el mismo cobro';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;
RESET SESSION AUTHORIZATION;
SELECT m.numero, m.valor, m.estado, m.fecha
FROM COBROS c JOIN MOVIMIENTOS m ON m.numero = c.movimiento
WHERE c.orden = current_setting('prueba.orden');

-- Paso 7 : Ana vuelve porque los frenos siguen sonando. Sofia actualiza las garantias vencidas
--      (la de esta orden sigue vigente) y consulta las garantias de DEF456: la de la revision de frenos
--      aparece cubriendo hoy, con la pieza R002 y su tope de tiempo. Sofia reclama la garantia.
--      Si intenta reclamarla de nuevo, el sistema lo rechaza: ya no esta vigente.
SELECT set_config('prueba.garantia', (SELECT g.numero FROM GARANTIAS g WHERE g.servicio = current_setting('prueba.orden')), false);
SET SESSION AUTHORIZATION db3030303030;
SELECT SV_GERENTE.up_garantiasVencidas();
SELECT SV_GERENTE.co_garantiasVehiculo('DEF456');
FETCH ALL IN "co_garantias";
CLOSE "co_garantias";
SELECT SV_GERENTE.up_garantia_servicio(current_setting('prueba.garantia'), 'R');
DO $$
BEGIN
    PERFORM SV_GERENTE.up_garantia_servicio(current_setting('prueba.garantia'), 'R');
    RAISE NOTICE 'FALLA LA PRUEBA: se reclamo dos veces la misma garantia';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado como se esperaba: %', SQLERRM;
END;
$$;

-- Paso 8 : Se verifica el resultado final: orden F, un solo detalle F con su tecnico, horas y valor,
--      el cobro pagado por 340000 y la garantia reclamada con la pieza consumida.
RESET SESSION AUTHORIZATION;
SELECT  s.numero, s.estado AS estadoOrden, d.item, d.estado AS estadoDetalle, d.tecnico, d.horas_trabajadas,
        d.valor_cobrado, m.valor AS valorCobrado, m.estado AS estadoCobro,
        g.numero AS garantia, g.estado AS estadoGarantia, g.condiciones -> 'piezas' AS piezas
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
JOIN COBROS c ON c.orden = s.numero
JOIN MOVIMIENTOS m ON m.numero = c.movimiento
JOIN GARANTIAS g ON g.servicio = d.servicio AND g.item = d.item
WHERE s.numero = current_setting('prueba.orden');

ROLLBACK;


SELECT setval('SQ_SERVICIOS_numero',
                (SELECT COALESCE(MAX(SPLIT_PART(numero, '-', 2)::INTEGER), 0) + 1 FROM SERVICIOS), false);
SELECT setval('SQ_COMPRAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM COMPRAS WHERE numero ~ '^C[0-9]+$'), false);
SELECT setval('SQ_TRASLADOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 3)::INTEGER), 0) + 1 FROM TRASLADOS WHERE numero ~ '^TR[0-9]+$'), false);
SELECT setval('SQ_GARANTIAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM GARANTIAS WHERE numero ~ '^G[0-9]+$'), false);
SELECT setval('SQ_MOVIMIENTOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM MOVIMIENTOS WHERE numero ~ '^M[0-9]+$'), false);
