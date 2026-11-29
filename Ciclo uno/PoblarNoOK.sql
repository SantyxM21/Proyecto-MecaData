-- MecaData PoblarNoOK
    --PERSONAS
-- Nulidad: toda persona debe tener nombre
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('4040404040', NULL, 'Rojas', 'sin.nombre@mail.com', '3201112233');

-- PK: no puede haber dos personas con la misma cedula
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('1010101010', 'Maria', 'Diaz', 'maria.diaz@mail.com', '3154445566');

-- UK: no puede haber dos personas con el mismo correo
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('4040404040', 'Pedro', 'Lopez', 'ana.gomez@mail.com', '3167778899');


    --VEHICULOS
-- Tipo: kilometraje es int, no acepta texto
INSERT INTO VEHICULOS (placa, kilometraje, marca, modelo, cilindraje, color, cliente) VALUES
    ('XYZ999', 'mucho', 'Renault', 2019, 1600, 'Azul', '1010101010');

-- FK: un vehiculo solo puede pertenecer a un cliente existente
INSERT INTO VEHICULOS (placa, kilometraje, marca, modelo, cilindraje, color, cliente) VALUES
    ('XYZ999', 30000, 'Renault', 2019, 1600, 'Azul', '9999999999');


    --SERVICIOS
-- Dominio: el numero de orden debe tener formato OSAA-########
INSERT INTO SERVICIOS (numero, fecha_inicio, fecha_fin, estado, vehiculo, sede) VALUES
    ('ORDEN1', '2026-06-01', NULL, 'E', 'ABC123', 'S01');

-- Dominio: estado de orden solo acepta F, E o C
INSERT INTO SERVICIOS (numero, fecha_inicio, fecha_fin, estado, vehiculo, sede) VALUES
    ('OS26-00000099', '2026-06-01', NULL, 'Z', 'ABC123', 'S01');


    --DETALLE_ORDENES
-- FK: el tecnico de un detalle de orden debe ser un tecnico existente
INSERT INTO DETALLE_ORDENES (item, valor_cobrado, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas) VALUES
    (2, 150000.00, 'E', '2026-11-03', NULL, 'CS01', 'OS26-00000001', '9999999999', NULL);

-- Estructura JSON: el diagnostico debe traer los sintomas
INSERT INTO DETALLE_ORDENES (item, valor_cobrado, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas, diagnostico) VALUES
    (2, 150000.00, 'E', '2026-11-03', NULL, 'CS01', 'OS26-00000001', NULL, NULL, '{"hallazgos": "Fuga en el carter"}');

-- Estructura JSON: cada recomendacion debe ser un texto
INSERT INTO DETALLE_ORDENES (item, valor_cobrado, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas, diagnostico) VALUES
    (2, 150000.00, 'E', '2026-11-03', NULL, 'CS01', 'OS26-00000001', NULL, NULL,
    '{"sintomas": ["goteo"], "hallazgos": "Fuga en el carter", "recomendaciones": [{"texto": "cambiar empaque"}]}');


    --GARANTIAS
-- Nulidad: toda garantia debe tener fecha de fin
INSERT INTO GARANTIAS (numero, fecha_inicio, fecha_fin, condiciones, estado, servicio, item, km_inicio) VALUES
    ('G04', '2026-06-01', NULL, '{"descripcion": "Sin fecha de fin", "cobertura": {"meses": 1, "km": null}, "piezas": [], "exclusiones": []}', 'V', 'OS26-00000001', 1, 0);

-- Estructura JSON: las condiciones deben traer las piezas cubiertas
INSERT INTO GARANTIAS (numero, fecha_inicio, fecha_fin, condiciones, estado, servicio, item, km_inicio) VALUES
    ('G04', '2026-09-15', '2027-03-15', '{"descripcion": "Frenos", "cobertura": {"meses": 6, "km": 10000}, "exclusiones": []}', 'V', 'OS26-00000002', 1, 0);

-- Estructura JSON: los meses de cobertura deben ser un numero mayor que cero
INSERT INTO GARANTIAS (numero, fecha_inicio, fecha_fin, condiciones, estado, servicio, item, km_inicio) VALUES
    ('G04', '2026-09-15', '2027-03-15', '{"descripcion": "Frenos", "cobertura": {"meses": "seis", "km": 10000}, "piezas": ["R002"], "exclusiones": []}', 'V', 'OS26-00000002', 1, 0);


    --REPUESTOS
-- Atributo: el precio de venta de un repuesto debe ser mayor a cero
INSERT INTO REPUESTOS (serie, tipo, nombre, precio_venta) VALUES
    ('R099', 'Filtro', 'Filtro de aire', 0);


    --REQUERIMIENTOS
-- Atributo: la cantidad requerida de un repuesto debe ser mayor a cero
INSERT INTO REQUERIMIENTOS (cantidad, catalogo_servicio, repuesto) VALUES
    (0, 'CS03', 'R001');

-- PK: un servicio del catalogo requiere cada repuesto una sola vez
INSERT INTO REQUERIMIENTOS (cantidad, catalogo_servicio, repuesto) VALUES
    (2, 'CS01', 'R001');


    --TRASLADOS
-- Dominio: estado de traslado solo acepta P, R o C
INSERT INTO TRASLADOS (numero, cantidad, fecha_solicitud, estado, detalle, sede_llega, sede_sale, repuesto) VALUES
    ('TR00000099', 1, '2026-11-01', 'Z', NULL, 'S02', 'S01', 'R001');
