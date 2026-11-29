-- MecaData AccionesOK
    --PERSONAS
-- Caso 1: Al eliminar una persona se elimina su registro de cliente
-- FK_CLIENTES_PERSONA (ON DELETE CASCADE)
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('4040404040', 'Maria', 'Rojas', 'maria.rojas@mail.com', '3201112233');
INSERT INTO CLIENTES (fecha_registro, persona) VALUES (CURRENT_DATE, '4040404040');
DELETE FROM PERSONAS WHERE cedula = '4040404040';
SELECT * FROM CLIENTES WHERE persona = '4040404040';

-- Caso 2: Al eliminar una persona se eliminan su registro de empleado y, con el, el de tecnico
-- FK_EMPLEADOS_PERSONA, FK_TECNICOS_EMPLEADO (ON DELETE CASCADE)
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('4141414141', 'Carlos', 'Pinto', 'carlos.pinto@mail.com', '3202223344');
INSERT INTO EMPLEADOS (cargo, fecha_ingreso, salario, persona, sede) VALUES ('T', CURRENT_DATE, 2000000.00, '4141414141', 'S01');
INSERT INTO TECNICOS (especialidad, empleado) VALUES ('Frenos', '4141414141');
DELETE FROM PERSONAS WHERE cedula = '4141414141';
SELECT * FROM TECNICOS WHERE empleado = '4141414141';

    --VEHICULOS
-- Caso 3: Al eliminar un vehiculo se elimina su registro de automovil
-- FK_AUTOMOVILES_VEHICULO (ON DELETE CASCADE)
INSERT INTO VEHICULOS (placa, kilometraje, marca, modelo, cilindraje, color, cliente) VALUES
    ('XYZ999', 1000, 'Kia', 2025, 1600, 'Azul', '1010101010');
INSERT INTO AUTOMOVILES (vehiculo, numero_puertas) VALUES ('XYZ999', 4);
DELETE FROM VEHICULOS WHERE placa = 'XYZ999';
SELECT * FROM AUTOMOVILES WHERE vehiculo = 'XYZ999';

    --COMPRAS
-- Caso 4: Al eliminar una compra se eliminan sus detalles
-- FK_DETALLE_COMPRAS_COMPRA (ON DELETE CASCADE)
INSERT INTO COMPRAS (numero, sede, proveedor) VALUES ('CP1', 'S01', '900777888');
INSERT INTO DETALLE_COMPRAS (cantidad, compra, repuesto) VALUES (1, 'CP1', 'R003');
DELETE FROM COMPRAS WHERE numero = 'CP1';
SELECT * FROM DETALLE_COMPRAS WHERE compra = 'CP1';

    --CATALOGO_SERVICIOS
-- Caso 5: Al eliminar un servicio del catalogo se eliminan sus requerimientos
-- FK_REQUERIMIENTOS_CATALOGO_SERVICIO (ON DELETE CASCADE)
INSERT INTO CATALOGO_SERVICIOS (codigo, nombre, descripcion, precio_base, tiempo_medio) VALUES
    ('CS99', 'Cambio de bujias', 'Cambio de las cuatro bujias', 120000.00, 1);
INSERT INTO REQUERIMIENTOS (cantidad, catalogo_servicio, repuesto) VALUES (1, 'CS99', 'R001');
DELETE FROM CATALOGO_SERVICIOS WHERE codigo = 'CS99';
SELECT * FROM REQUERIMIENTOS WHERE catalogo_servicio = 'CS99';
