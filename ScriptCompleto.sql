-- Active: 1794835289835@@granate.is.escuelaing.edu.co@5432@db1000107428@public
--Dominios
CREATE DOMAIN T_PLACA AS VARCHAR(6)
    CHECK (VALUE ~ '^[A-Z]{3}[0-9]{3}$');

CREATE DOMAIN T_CORREO AS VARCHAR(50)
    CHECK (VALUE LIKE ('%@%.%'));

CREATE DOMAIN T_TELEFONO AS VARCHAR(15)
    CHECK (VALUE ~ '^[0-9]{7,15}$');

CREATE DOMAIN T_CARGO AS CHAR(1)
    CHECK (VALUE IN ('G','T'));

CREATE DOMAIN T_ESTADO_ORDEN AS CHAR(1)
    CHECK (VALUE IN ('F','E','C'));

CREATE DOMAIN T_ESTADO_GARANTIA AS CHAR(1)
    CHECK (VALUE IN ('R','X','A','V'));

CREATE DOMAIN T_ESTADO_MOVIMIENTO AS CHAR(1)
    CHECK (VALUE IN ('P', 'X'));

CREATE DOMAIN T_MEDIO_PAGO AS CHAR(1)
    CHECK (VALUE IN ('E','B','C','T'));

CREATE DOMAIN T_MONEDA AS NUMERIC(20,2)
    CHECK (VALUE >= 0);

CREATE DOMAIN T_NUMERO_ORDEN AS VARCHAR(13)
    CHECK (VALUE ~ '^OS[0-9]{2}-[0-9]{8}$');

CREATE DOMAIN T_ESTADO_TRASLADO AS CHAR(1)
    CHECK (VALUE IN ('P','R','C'));


--Tablas
CREATE TABLE AUTOMOVILES(
    vehiculo T_PLACA NOT NULL, 
    numero_puertas INTEGER NOT NULL
);

CREATE TABLE VEHICULOS(
    placa T_PLACA NOT NULL,
    kilometraje INTEGER NOT NULL,
    marca VARCHAR(30) NOT NULL,
    modelo NUMERIC(4) NOT NULL,
    cilindraje NUMERIC NOT NULL,
    color VARCHAR(20) NOT NULL,
    cliente VARCHAR(15) NOT NULL
);

CREATE TABLE CLIENTES(
    fecha_registro DATE NOT NULL,
    persona VARCHAR(15) NOT NULL
);

CREATE TABLE PERSONAS(
    cedula VARCHAR(15) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    correo T_CORREO NOT NULL, 
    telefono T_TELEFONO NOT NULL
);

CREATE TABLE EMPLEADOS(
    cargo T_CARGO NOT NULL,
    fecha_ingreso DATE NOT NULL,
    salario T_MONEDA NOT NULL,
    persona VARCHAR(15) NOT NULL,
    sede VARCHAR(5) NOT NULL
);

CREATE TABLE TECNICOS(
    especialidad VARCHAR(50) NOT NULL,
    empleado VARCHAR(15) NOT NULL
);

CREATE TABLE DETALLE_ORDENES(
    item INTEGER NOT NULL,
    valor_cobrado T_MONEDA,
    estado T_ESTADO_ORDEN NOT NULL, 
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    catalogo_servicio VARCHAR(10) NOT NULL,
    servicio T_NUMERO_ORDEN NOT NULL,
    tecnico VARCHAR(15),
    horas_trabajadas NUMERIC,
    diagnostico JSONB
);

CREATE TABLE GARANTIAS(
    numero VARCHAR(10) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    condiciones JSONB NOT NULL,
    estado T_ESTADO_GARANTIA NOT NULL, 
    servicio T_NUMERO_ORDEN NOT NULL,
    item INTEGER NOT NULL,
    km_inicio INTEGER NOT NULL
);

CREATE TABLE SERVICIOS(
    numero T_NUMERO_ORDEN NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    estado T_ESTADO_ORDEN NOT NULL, 
    vehiculo T_PLACA NOT NULL,
    sede VARCHAR(5) NOT NULL
);

CREATE TABLE CATALOGO_SERVICIOS(
    codigo VARCHAR(10) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200) NOT NULL,
    precio_base T_MONEDA NOT NULL,
    tiempo_medio NUMERIC NOT NULL,
    garantia JSONB
);

CREATE TABLE OFERTAS_SERVICIOS(
    habilitado BOOLEAN NOT NULL, 
    precio_local T_MONEDA,
    catalogo_servicio VARCHAR(10) NOT NULL,
    sede VARCHAR(5) NOT NULL
);

CREATE TABLE SEDES(
    numero VARCHAR(5) NOT NULL, 
    nombre VARCHAR(50) NOT NULL,
    direccion VARCHAR(100) NOT NULL,
    telefono T_TELEFONO NOT NULL
);

CREATE TABLE REPUESTOS(
    serie VARCHAR(20) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    precio_venta T_MONEDA NOT NULL
);

CREATE TABLE TRASLADOS(
    numero VARCHAR(10) NOT NULL,
    cantidad INTEGER NOT NULL,
    fecha_solicitud DATE NOT NULL,
    estado T_ESTADO_TRASLADO NOT NULL,
    fecha_recibido DATE,
    detalle VARCHAR(200),
    sede_llega VARCHAR(5) NOT NULL,
    sede_sale VARCHAR(5) NOT NULL,
    repuesto VARCHAR(20) NOT NULL
);

CREATE TABLE CONSUMOS(
    cantidad INTEGER NOT NULL,
    fecha_uso DATE NOT NULL,
    precio_unidad T_MONEDA NOT NULL,
    repuesto VARCHAR(20) NOT NULL, 
    servicio T_NUMERO_ORDEN NOT NULL,
    item INTEGER NOT NULL
);

CREATE TABLE SUMINISTROS(
    precio_referencia T_MONEDA NOT NULL,
    proveedor VARCHAR(15) NOT NULL,
    repuesto VARCHAR(20) NOT NULL
);

CREATE TABLE PROVEEDORES(
    nit VARCHAR(15) NOT NULL,
    correo T_CORREO NOT NULL,
    numero_contacto T_TELEFONO NOT NULL,
    representante VARCHAR(100) NOT NULL,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE COMPRAS(
    numero VARCHAR(10) NOT NULL,
    fecha DATE NOT NULL,
    sede VARCHAR(5) NOT NULL,
    proveedor VARCHAR(15) NOT NULL
);

CREATE TABLE DETALLE_COMPRAS(
    cantidad INTEGER NOT NULL,
    precio_unidad T_MONEDA NOT NULL,
    compra VARCHAR(10) NOT NULL,
    repuesto VARCHAR(20) NOT NULL,
    justificacion VARCHAR(200)
);

CREATE TABLE REQUERIMIENTOS(
    cantidad INTEGER NOT NULL,
    catalogo_servicio VARCHAR(10) NOT NULL,
    repuesto VARCHAR(20) NOT NULL
);

CREATE TABLE MOVIMIENTOS(
    numero VARCHAR(10) NOT NULL,
    fecha DATE NOT NULL,
    valor T_MONEDA NOT NULL,
    descripcion VARCHAR(200) NOT NULL,
    estado T_ESTADO_MOVIMIENTO NOT NULL
);

CREATE TABLE COBROS(
    movimiento VARCHAR(10) NOT NULL,
    medio_pago T_MEDIO_PAGO NOT NULL,
    fecha_expedido DATE NOT NULL,
    orden T_NUMERO_ORDEN NOT NULL
);

CREATE TABLE PAGOS(
    movimiento VARCHAR(10) NOT NULL,
    fecha_pago DATE NOT NULL,
    compra VARCHAR(10) NOT NULL
);

--Atributos
ALTER TABLE AUTOMOVILES ADD CONSTRAINT CK_AUTOMOVILES_NUMERO_PUERTAS
    CHECK (numero_puertas > 0);

ALTER TABLE VEHICULOS ADD CONSTRAINT CK_VEHICULOS_KILOMETRAJE
    CHECK (kilometraje >= 0);

ALTER TABLE VEHICULOS ADD CONSTRAINT CK_VEHICULOS_CILINDRAJE
    CHECK (cilindraje > 0);

ALTER TABLE EMPLEADOS ADD CONSTRAINT CK_EMPLEADOS_SALARIO
    CHECK (salario > 0);

ALTER TABLE CATALOGO_SERVICIOS ADD CONSTRAINT CK_CATALOGO_SERVICIOS_PRECIO_BASE
    CHECK (precio_base > 0);

ALTER TABLE CATALOGO_SERVICIOS ADD CONSTRAINT CK_CATALOGO_SERVICIOS_TIEMPO_MEDIO
    CHECK (tiempo_medio > 0);

--Estructura de la garantia: objeto con descripcion (texto no vacio), cobertura
--(objeto con meses [numero mayor que 0] y km [nulo o numero mayor que 0])
--y exclusiones (arreglo de textos). No se admiten otras llaves en ningun nivel.
--En un CHECK no hay subconsultas: cada elemento de un arreglo o llave se revisa con jsonpath
--(jsonb_path_exists con silent = true para que no falle si el JSON no es un objeto).
--COALESCE(..., FALSE): si una parte da NULL (llave ausente) el CHECK daria NULL y pasaria.
ALTER TABLE CATALOGO_SERVICIOS ADD CONSTRAINT CK_CATALOGO_SERVICIOS_GARANTIA
    CHECK (garantia IS NULL OR COALESCE(
        jsonb_typeof(garantia) = 'object'
        AND garantia ?& ARRAY['descripcion', 'cobertura', 'exclusiones']
        AND jsonb_path_exists(garantia,
            '$.descripcion ? (@.type() == "string" && @ != "")', '{}', true)
        AND jsonb_typeof(garantia -> 'cobertura') = 'object'
        AND (garantia -> 'cobertura') ?& ARRAY['meses', 'km']
        AND jsonb_path_exists(garantia,
            '$.cobertura.meses ? (@.type() == "number" && @ > 0)', '{}', true)
        AND jsonb_path_exists(garantia,
            '$.cobertura.km ? (@ == null || (@.type() == "number" && @ > 0))', '{}', true)
        AND jsonb_typeof(garantia -> 'exclusiones') = 'array'
        AND NOT jsonb_path_exists(garantia,
            '$.exclusiones[*] ? (@.type() != "string")', '{}', true)
        AND NOT jsonb_path_exists(garantia,
            '$.keyvalue() ? (@.key != "descripcion" && @.key != "cobertura" && @.key != "exclusiones")', '{}', true)
        AND NOT jsonb_path_exists(garantia,
            '$.cobertura.keyvalue() ? (@.key != "meses" && @.key != "km")', '{}', true)
    , FALSE));

ALTER TABLE OFERTAS_SERVICIOS ADD CONSTRAINT CK_OFERTAS_SERVICIOS_PRECIO_LOCAL
    CHECK (precio_local > 0);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_ITEM
    CHECK (item > 0);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_HORAS_TRABAJADAS
    CHECK (horas_trabajadas > 0);

--Estructura del diagnostico: objeto con sintomas (arreglo no vacio de textos), hallazgos (texto)
--y, opcionalmente recomendaciones (arreglo de textos). No se admiten otras llaves.
--En un CHECK no hay subconsultas: cada elemento de un arreglo se revisa con jsonpath
--(jsonb_path_exists con silent = true para que no falle si el JSON no es un objeto).
--COALESCE(..., FALSE): si una parte da NULL (llave ausente) el CHECK daria NULL y pasaria.
ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_DIAGNOSTICO
    CHECK (diagnostico IS NULL OR COALESCE(
        jsonb_typeof(diagnostico) = 'object'
        AND CASE WHEN jsonb_typeof(diagnostico -> 'sintomas') = 'array'
                THEN jsonb_array_length(diagnostico -> 'sintomas') > 0
                ELSE FALSE END
        AND jsonb_typeof(diagnostico -> 'hallazgos') = 'string'
        AND (NOT diagnostico ? 'recomendaciones'
            OR jsonb_typeof(diagnostico -> 'recomendaciones') = 'array')
        AND NOT jsonb_path_exists(diagnostico,
            '$.sintomas[*] ? (@.type() != "string")', '{}', true)
        AND NOT jsonb_path_exists(diagnostico,
            '$.recomendaciones[*] ? (@.type() != "string")', '{}', true)
        AND NOT jsonb_path_exists(diagnostico,
            '$.keyvalue() ? (@.key != "sintomas" && @.key != "hallazgos" && @.key != "recomendaciones")', '{}', true)
    , FALSE));

ALTER TABLE TRASLADOS ADD CONSTRAINT CK_TRASLADOS_CANTIDAD
    CHECK (cantidad > 0);

ALTER TABLE CONSUMOS ADD CONSTRAINT CK_CONSUMOS_CANTIDAD
    CHECK (cantidad > 0);

ALTER TABLE REPUESTOS ADD CONSTRAINT CK_REPUESTOS_PRECIO_VENTA
    CHECK (precio_venta > 0);

ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT CK_DETALLE_COMPRAS_CANTIDAD
    CHECK (cantidad > 0);

ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT CK_DETALLE_COMPRAS_JUSTIFICACION
    CHECK (justificacion IS NULL OR TRIM(justificacion) <> '');

ALTER TABLE REQUERIMIENTOS ADD CONSTRAINT CK_REQUERIMIENTOS_CANTIDAD
    CHECK (cantidad > 0);

ALTER TABLE GARANTIAS ADD CONSTRAINT CK_GARANTIAS_KM_INICIO 
    CHECK (km_inicio >= 0);

--Estructura de las condiciones: objeto con descripcion (texto no vacio), cobertura
--(objeto con meses [numero mayor que 0] y km [nulo o numero mayor que 0]), piezas
--(arreglo de textos) y exclusiones (arreglo de textos). No se admiten otras llaves en ningun nivel.
--En un CHECK no hay subconsultas: cada elemento de un arreglo o llave se revisa con jsonpath
--(jsonb_path_exists con silent = true para que no falle si el JSON no es un objeto).
--COALESCE(..., FALSE): si una parte da NULL (llave ausente) el CHECK daria NULL y pasaria.
ALTER TABLE GARANTIAS ADD CONSTRAINT CK_GARANTIAS_CONDICIONES
    CHECK (COALESCE(
        jsonb_typeof(condiciones) = 'object'
        AND condiciones ?& ARRAY['descripcion', 'cobertura', 'piezas', 'exclusiones']
        AND jsonb_path_exists(condiciones,
            '$.descripcion ? (@.type() == "string" && @ != "")', '{}', true)
        AND jsonb_typeof(condiciones -> 'cobertura') = 'object'
        AND (condiciones -> 'cobertura') ?& ARRAY['meses', 'km']
        AND jsonb_path_exists(condiciones,
            '$.cobertura.meses ? (@.type() == "number" && @ > 0)', '{}', true)
        AND jsonb_path_exists(condiciones,
            '$.cobertura.km ? (@ == null || (@.type() == "number" && @ > 0))', '{}', true)
        AND jsonb_typeof(condiciones -> 'piezas') = 'array'
        AND NOT jsonb_path_exists(condiciones,
            '$.piezas[*] ? (@.type() != "string")', '{}', true)
        AND jsonb_typeof(condiciones -> 'exclusiones') = 'array'
        AND NOT jsonb_path_exists(condiciones,
            '$.exclusiones[*] ? (@.type() != "string")', '{}', true)
        AND NOT jsonb_path_exists(condiciones,
            '$.keyvalue() ? (@.key != "descripcion" && @.key != "cobertura" && @.key != "piezas" && @.key != "exclusiones")', '{}', true)
        AND NOT jsonb_path_exists(condiciones,
            '$.cobertura.keyvalue() ? (@.key != "meses" && @.key != "km")', '{}', true)
    , FALSE));

--Primarias
ALTER TABLE AUTOMOVILES ADD CONSTRAINT PK_AUTOMOVILES
    PRIMARY KEY (vehiculo);

ALTER TABLE VEHICULOS ADD CONSTRAINT PK_VEHICULOS
    PRIMARY KEY (placa);

ALTER TABLE CLIENTES ADD CONSTRAINT PK_CLIENTES
    PRIMARY KEY (persona);

ALTER TABLE PERSONAS ADD CONSTRAINT PK_PERSONAS
    PRIMARY KEY (cedula);  

ALTER TABLE EMPLEADOS ADD CONSTRAINT PK_EMPLEADOS
    PRIMARY KEY (persona);

ALTER TABLE TECNICOS ADD CONSTRAINT PK_TECNICOS
    PRIMARY KEY (empleado);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT PK_DETALLE_ORDENES
    PRIMARY KEY (servicio, item);

ALTER TABLE GARANTIAS ADD CONSTRAINT PK_GARANTIAS
    PRIMARY KEY (numero);

ALTER TABLE SERVICIOS ADD CONSTRAINT PK_SERVICIOS
    PRIMARY KEY (numero);

ALTER TABLE CATALOGO_SERVICIOS ADD CONSTRAINT PK_CATALOGO_SERVICIOS
    PRIMARY KEY (codigo);

ALTER TABLE OFERTAS_SERVICIOS ADD CONSTRAINT PK_OFERTAS_SERVICIOS
    PRIMARY KEY (catalogo_servicio, sede);

ALTER TABLE SEDES ADD CONSTRAINT PK_SEDES
    PRIMARY KEY (numero);

ALTER TABLE REPUESTOS ADD CONSTRAINT PK_REPUESTOS
    PRIMARY KEY (serie);

ALTER TABLE TRASLADOS ADD CONSTRAINT PK_TRASLADOS
    PRIMARY KEY (numero);

ALTER TABLE CONSUMOS ADD CONSTRAINT PK_CONSUMOS
    PRIMARY KEY (servicio, item, repuesto);

ALTER TABLE SUMINISTROS ADD CONSTRAINT PK_SUMINISTROS
    PRIMARY KEY (proveedor, repuesto);

ALTER TABLE PROVEEDORES ADD CONSTRAINT PK_PROVEEDORES
    PRIMARY KEY (nit);

ALTER TABLE COMPRAS ADD CONSTRAINT PK_COMPRAS
    PRIMARY KEY (numero);

ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT PK_DETALLE_COMPRAS
    PRIMARY KEY (compra, repuesto);

ALTER TABLE REQUERIMIENTOS ADD CONSTRAINT PK_REQUERIMIENTOS
    PRIMARY KEY (catalogo_servicio, repuesto);

ALTER TABLE MOVIMIENTOS ADD CONSTRAINT PK_MOVIMIENTOS
    PRIMARY KEY (numero);

ALTER TABLE COBROS ADD CONSTRAINT PK_COBROS
    PRIMARY KEY (movimiento);

ALTER TABLE PAGOS ADD CONSTRAINT PK_PAGOS
    PRIMARY KEY (movimiento);


--Unicas
ALTER TABLE PERSONAS ADD CONSTRAINT UK_PERSONAS_CORREO
    UNIQUE (correo);

ALTER TABLE GARANTIAS ADD CONSTRAINT UK_GARANTIAS_DETALLE_ORDEN
    UNIQUE (servicio, item);

ALTER TABLE SEDES ADD CONSTRAINT UK_SEDES_TELEFONO
    UNIQUE (telefono);

ALTER TABLE PROVEEDORES ADD CONSTRAINT UK_PROVEEDORES_CORREO
    UNIQUE (correo);

ALTER TABLE PROVEEDORES ADD CONSTRAINT UK_PROVEEDORES_NUMERO_CONTACTO
    UNIQUE (numero_contacto);

ALTER TABLE COBROS ADD CONSTRAINT UK_COBROS_ORDEN
    UNIQUE (orden);

ALTER TABLE PAGOS ADD CONSTRAINT UK_PAGOS_COMPRA
    UNIQUE (compra);


--Foraneas

ALTER TABLE CLIENTES ADD CONSTRAINT FK_CLIENTES_PERSONA
    FOREIGN KEY (persona) REFERENCES PERSONAS(cedula);

ALTER TABLE EMPLEADOS ADD CONSTRAINT FK_EMPLEADOS_PERSONA
    FOREIGN KEY (persona) REFERENCES PERSONAS(cedula);

ALTER TABLE EMPLEADOS ADD CONSTRAINT FK_EMPLEADOS_SEDE
    FOREIGN KEY (sede) REFERENCES SEDES(numero);

ALTER TABLE TECNICOS ADD CONSTRAINT FK_TECNICOS_EMPLEADO
    FOREIGN KEY (empleado) REFERENCES EMPLEADOS(persona);

ALTER TABLE AUTOMOVILES ADD CONSTRAINT FK_AUTOMOVILES_VEHICULO
    FOREIGN KEY (vehiculo) REFERENCES VEHICULOS(placa);

ALTER TABLE VEHICULOS ADD CONSTRAINT FK_VEHICULOS_CLIENTE
    FOREIGN KEY (cliente) REFERENCES CLIENTES(persona);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT FK_DETALLE_ORDENES_CATALOGO_SERVICIO
    FOREIGN KEY (catalogo_servicio) REFERENCES CATALOGO_SERVICIOS(codigo);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT FK_DETALLE_ORDENES_SERVICIO
    FOREIGN KEY (servicio) REFERENCES SERVICIOS(numero);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT FK_DETALLE_ORDENES_TECNICO
    FOREIGN KEY (tecnico) REFERENCES TECNICOS(empleado);

ALTER TABLE GARANTIAS ADD CONSTRAINT FK_GARANTIAS_DETALLE_ORDEN
    FOREIGN KEY (servicio, item) REFERENCES DETALLE_ORDENES(servicio, item);

ALTER TABLE SERVICIOS ADD CONSTRAINT FK_SERVICIOS_VEHICULO
    FOREIGN KEY (vehiculo) REFERENCES VEHICULOS(placa);

ALTER TABLE SERVICIOS ADD CONSTRAINT FK_SERVICIOS_SEDE
    FOREIGN KEY (sede) REFERENCES SEDES(numero);

ALTER TABLE OFERTAS_SERVICIOS ADD CONSTRAINT FK_OFERTAS_SERVICIOS_CATALOGO_SERVICIO
    FOREIGN KEY (catalogo_servicio) REFERENCES CATALOGO_SERVICIOS(codigo);

ALTER TABLE OFERTAS_SERVICIOS ADD CONSTRAINT FK_OFERTAS_SERVICIOS_SEDE
    FOREIGN KEY (sede) REFERENCES SEDES(numero);

ALTER TABLE TRASLADOS ADD CONSTRAINT FK_TRASLADOS_SEDE_LLEGA
    FOREIGN KEY (sede_llega) REFERENCES SEDES(numero);

ALTER TABLE TRASLADOS ADD CONSTRAINT FK_TRASLADOS_SEDE_SALE
    FOREIGN KEY (sede_sale) REFERENCES SEDES(numero);

ALTER TABLE CONSUMOS ADD CONSTRAINT FK_CONSUMOS_REPUESTO
    FOREIGN KEY (repuesto) REFERENCES REPUESTOS(serie);

ALTER TABLE CONSUMOS ADD CONSTRAINT FK_CONSUMOS_DETALLE_ORDEN
    FOREIGN KEY (servicio, item) REFERENCES DETALLE_ORDENES(servicio, item);

ALTER TABLE SUMINISTROS ADD CONSTRAINT FK_SUMINISTROS_PROVEEDOR
    FOREIGN KEY (proveedor) REFERENCES PROVEEDORES(nit);

ALTER TABLE SUMINISTROS ADD CONSTRAINT FK_SUMINISTROS_REPUESTO
    FOREIGN KEY (repuesto) REFERENCES REPUESTOS(serie);

ALTER TABLE COMPRAS ADD CONSTRAINT FK_COMPRAS_SEDE
    FOREIGN KEY (sede) REFERENCES SEDES(numero);

ALTER TABLE COMPRAS ADD CONSTRAINT FK_COMPRAS_PROVEEDOR
    FOREIGN KEY (proveedor) REFERENCES PROVEEDORES(nit);

ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT FK_DETALLE_COMPRAS_COMPRA
    FOREIGN KEY (compra) REFERENCES COMPRAS(numero);

ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT FK_DETALLE_COMPRAS_REPUESTO
    FOREIGN KEY (repuesto) REFERENCES REPUESTOS(serie);

ALTER TABLE COBROS ADD CONSTRAINT FK_COBROS_MOVIMIENTO
    FOREIGN KEY (movimiento) REFERENCES MOVIMIENTOS(numero);

ALTER TABLE COBROS ADD CONSTRAINT FK_COBROS_ORDEN
    FOREIGN KEY (orden) REFERENCES SERVICIOS(numero);

ALTER TABLE PAGOS ADD CONSTRAINT FK_PAGOS_MOVIMIENTO
    FOREIGN KEY (movimiento) REFERENCES MOVIMIENTOS(numero);

ALTER TABLE PAGOS ADD CONSTRAINT FK_PAGOS_COMPRA
    FOREIGN KEY (compra) REFERENCES COMPRAS(numero);

ALTER TABLE TRASLADOS ADD CONSTRAINT FK_TRASLADOS_REPUESTO
    FOREIGN KEY (repuesto) REFERENCES REPUESTOS(serie);

ALTER TABLE REQUERIMIENTOS ADD CONSTRAINT FK_REQUERIMIENTOS_CATALOGO_SERVICIO
    FOREIGN KEY (catalogo_servicio) REFERENCES CATALOGO_SERVICIOS(codigo);

ALTER TABLE REQUERIMIENTOS ADD CONSTRAINT FK_REQUERIMIENTOS_REPUESTO
    FOREIGN KEY (repuesto) REFERENCES REPUESTOS(serie);





-- MecaData · Tuplas
ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_FECHAS
    CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio);

ALTER TABLE SERVICIOS ADD CONSTRAINT CK_SERVICIOS_FECHAS
    CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio);

ALTER TABLE TRASLADOS ADD CONSTRAINT CK_TRASLADOS_SEDES
    CHECK (sede_sale <> sede_llega);

ALTER TABLE TRASLADOS ADD CONSTRAINT CK_TRASLADOS_ESTADO_FECHA_RECIBIDO
    CHECK ((estado = 'R') = (fecha_recibido IS NOT NULL));

ALTER TABLE TRASLADOS ADD CONSTRAINT CK_TRASLADOS_FECHAS
    CHECK (fecha_recibido IS NULL OR fecha_recibido >= fecha_solicitud);

ALTER TABLE SERVICIOS ADD CONSTRAINT CK_SERVICIOS_ESTADO_FECHA_FIN
    CHECK (estado = 'E' OR fecha_fin IS NOT NULL);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_ESTADO_FECHA_FIN
    CHECK (estado <> 'F' OR fecha_fin IS NOT NULL);

ALTER TABLE DETALLE_ORDENES ADD CONSTRAINT CK_DETALLE_ORDENES_ESTADO_TECNICO
    CHECK (estado <> 'F' OR (tecnico IS NOT NULL AND horas_trabajadas IS NOT NULL));

ALTER TABLE GARANTIAS ADD CONSTRAINT CK_GARANTIAS_FECHAS
    CHECK (fecha_fin >= fecha_inicio);

--Acciones
ALTER TABLE CLIENTES DROP CONSTRAINT FK_CLIENTES_PERSONA;
ALTER TABLE CLIENTES ADD CONSTRAINT FK_CLIENTES_PERSONA
    FOREIGN KEY (persona) REFERENCES PERSONAS(cedula)
    ON DELETE CASCADE;

ALTER TABLE EMPLEADOS DROP CONSTRAINT FK_EMPLEADOS_PERSONA;
ALTER TABLE EMPLEADOS ADD CONSTRAINT FK_EMPLEADOS_PERSONA
    FOREIGN KEY (persona) REFERENCES PERSONAS(cedula)
    ON DELETE CASCADE;

ALTER TABLE TECNICOS DROP CONSTRAINT FK_TECNICOS_EMPLEADO;
ALTER TABLE TECNICOS ADD CONSTRAINT FK_TECNICOS_EMPLEADO
    FOREIGN KEY (empleado) REFERENCES EMPLEADOS(persona)
    ON DELETE CASCADE;

ALTER TABLE AUTOMOVILES DROP CONSTRAINT FK_AUTOMOVILES_VEHICULO;
ALTER TABLE AUTOMOVILES ADD CONSTRAINT FK_AUTOMOVILES_VEHICULO
    FOREIGN KEY (vehiculo) REFERENCES VEHICULOS(placa)
    ON DELETE CASCADE;

ALTER TABLE DETALLE_COMPRAS DROP CONSTRAINT FK_DETALLE_COMPRAS_COMPRA;
ALTER TABLE DETALLE_COMPRAS ADD CONSTRAINT FK_DETALLE_COMPRAS_COMPRA
    FOREIGN KEY (compra) REFERENCES COMPRAS(numero)
    ON DELETE CASCADE;

ALTER TABLE REQUERIMIENTOS DROP CONSTRAINT FK_REQUERIMIENTOS_CATALOGO_SERVICIO;
ALTER TABLE REQUERIMIENTOS ADD CONSTRAINT FK_REQUERIMIENTOS_CATALOGO_SERVICIO
    FOREIGN KEY (catalogo_servicio) REFERENCES CATALOGO_SERVICIOS(codigo)
    ON DELETE CASCADE;


--XTablas
/*
DROP TABLE IF EXISTS REQUERIMIENTOS;
DROP TABLE IF EXISTS PAGOS;
DROP TABLE IF EXISTS COBROS;
DROP TABLE IF EXISTS MOVIMIENTOS;
DROP TABLE IF EXISTS DETALLE_COMPRAS;
DROP TABLE IF EXISTS COMPRAS;
DROP TABLE IF EXISTS SUMINISTROS;
DROP TABLE IF EXISTS CONSUMOS;
DROP TABLE IF EXISTS TRASLADOS;
DROP TABLE IF EXISTS GARANTIAS;
DROP TABLE IF EXISTS DETALLE_ORDENES;
DROP TABLE IF EXISTS SERVICIOS;
DROP TABLE IF EXISTS AUTOMOVILES;
DROP TABLE IF EXISTS VEHICULOS;
DROP TABLE IF EXISTS CLIENTES;
DROP TABLE IF EXISTS OFERTAS_SERVICIOS;
DROP TABLE IF EXISTS TECNICOS;
DROP TABLE IF EXISTS EMPLEADOS;
DROP TABLE IF EXISTS PROVEEDORES;
DROP TABLE IF EXISTS REPUESTOS;
DROP TABLE IF EXISTS CATALOGO_SERVICIOS;
DROP TABLE IF EXISTS SEDES;
DROP TABLE IF EXISTS PERSONAS;

DROP DOMAIN IF EXISTS T_PLACA;
DROP DOMAIN IF EXISTS T_CORREO;
DROP DOMAIN IF EXISTS T_TELEFONO;
DROP DOMAIN IF EXISTS T_CARGO;
DROP DOMAIN IF EXISTS T_ESTADO_ORDEN;
DROP DOMAIN IF EXISTS T_ESTADO_GARANTIA;
DROP DOMAIN IF EXISTS T_ESTADO_MOVIMIENTO;
DROP DOMAIN IF EXISTS T_MEDIO_PAGO;
DROP DOMAIN IF EXISTS T_MONEDA;
DROP DOMAIN IF EXISTS T_NUMERO_ORDEN;
DROP DOMAIN IF EXISTS T_ESTADO_TRASLADO;
*/


--DISPARADORES

    --Valores por omision
ALTER TABLE SERVICIOS ALTER COLUMN fecha_inicio SET DEFAULT CURRENT_DATE;
ALTER TABLE SERVICIOS ALTER COLUMN estado SET DEFAULT 'E'; --E: En proceso

ALTER TABLE GARANTIAS ALTER COLUMN estado SET DEFAULT 'V'; --V: Vigente
ALTER TABLE MOVIMIENTOS ALTER COLUMN fecha SET DEFAULT CURRENT_DATE;

--Consecutivo del numero de la orden (OSAA-########) con secuencia.
CREATE SEQUENCE SQ_SERVICIOS_numero OWNED BY SERVICIOS.numero;
SELECT setval('SQ_SERVICIOS_numero',
                (SELECT COALESCE(MAX(SPLIT_PART(numero, '-', 2)::INTEGER), 0) + 1 FROM SERVICIOS), false);
ALTER TABLE SERVICIOS ALTER COLUMN numero SET DEFAULT
    'OS' || TO_CHAR(CURRENT_DATE, 'YY') || '-' || LPAD(nextval('SQ_SERVICIOS_numero')::TEXT, 8, '0');


CREATE SEQUENCE SQ_GARANTIAS_numero OWNED BY GARANTIAS.numero;
SELECT setval('SQ_GARANTIAS_numero', (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM GARANTIAS), false);
ALTER TABLE GARANTIAS ALTER COLUMN numero SET DEFAULT 'G' || LPAD(nextval('SQ_GARANTIAS_numero')::TEXT, 2, '0');


CREATE SEQUENCE SQ_MOVIMIENTOS_numero OWNED BY MOVIMIENTOS.numero;
SELECT setval('SQ_MOVIMIENTOS_numero', (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM MOVIMIENTOS), false);
ALTER TABLE MOVIMIENTOS ALTER COLUMN numero SET DEFAULT 'M' || LPAD(nextval('SQ_MOVIMIENTOS_numero')::TEXT, 2, '0');

    --Adicionar

--Al crear un servicio, su fecha de inicio no puede ser futura.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_inicio > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de inicio del servicio no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_bi
    BEFORE INSERT ON SERVICIOS 
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_bi();


    --Modificar
--De un servicio solo se modifica el estado, y solo mientras esta en proceso: se finaliza o se cancela.
--El numero, la fecha de inicio, el vehiculo y la sede no cambian. Un servicio no se finaliza si tiene detalles en proceso.
--Al finalizar o cancelar se puede indicar la fecha de fin si no se indica, es la de hoy.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF OLD.estado = 'F' THEN
        RAISE EXCEPTION 'No se pueden modificar los servicios finalizados';
    END IF;

    IF OLD.estado = 'C' THEN
        RAISE EXCEPTION 'No se pueden modificar los servicios cancelados';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero -- Verifica que solo el estado es el que cambie
        OR NEW.fecha_inicio IS DISTINCT FROM OLD.fecha_inicio
        OR NEW.vehiculo IS DISTINCT FROM OLD.vehiculo
        OR NEW.sede IS DISTINCT FROM OLD.sede
        OR (NEW.estado = 'E' AND NEW.fecha_fin IS DISTINCT FROM OLD.fecha_fin) THEN
        RAISE EXCEPTION 'De un servicio solo se puede modificar el estado';
    END IF;

    IF NEW.estado = 'F' -- Si hay detalles en proceso no permite pasar a Finalizado
        AND EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = NEW.numero AND d.estado = 'E') THEN
        RAISE EXCEPTION 'No se puede finalizar un servicio con detalles en proceso';
    END IF;

    IF NEW.estado IN ('F', 'C') THEN
        IF NEW.fecha_fin IS NULL THEN
            NEW.fecha_fin := CURRENT_DATE;
        ELSIF NEW.fecha_fin > CURRENT_DATE THEN
            RAISE EXCEPTION 'La fecha de fin del servicio no puede ser futura';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_bu
    BEFORE UPDATE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_bu();


--Al cancelar un servicio, sus detalles de orden en proceso tambien quedan cancelados.
CREATE OR REPLACE FUNCTION fc_tg_1_SERVICIOS_au() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.estado = 'C' AND OLD.estado <> 'C' THEN
        UPDATE DETALLE_ORDENES
        SET estado = 'C'
        WHERE servicio = NEW.numero AND estado = 'E';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_SERVICIOS_au
    AFTER UPDATE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_SERVICIOS_au();


    --Eliminar
--No se permite eliminar los servicios de la base de datos
CREATE OR REPLACE FUNCTION fc_tg_2_SERVICIOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los servicios';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_SERVICIOS_bd
    BEFORE DELETE ON SERVICIOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_SERVICIOS_bd();


    --DETALLE_ORDENES
--Solo se agregan detalles a servicios en proceso y de servicios del catalogo que la sede tiene habilitados.
--El tecnico del detalle debe trabajar en la sede del servicio.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bi() RETURNS TRIGGER AS
$$
DECLARE
    estado_servicio VARCHAR;
    sede_servicio VARCHAR;
BEGIN
    SELECT s.estado, s.sede INTO estado_servicio, sede_servicio FROM SERVICIOS s WHERE s.numero = NEW.servicio;

    IF estado_servicio <> 'E' THEN
        RAISE EXCEPTION 'Solo se pueden agregar detalles a los servicios en proceso';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM OFERTAS_SERVICIOS o
                    WHERE o.sede = sede_servicio
                        AND o.catalogo_servicio = NEW.catalogo_servicio
                        AND o.habilitado = TRUE) THEN
        RAISE EXCEPTION 'La sede no tiene habilitado ese servicio del catalogo';
    END IF;

    IF EXISTS (SELECT 1 FROM EMPLEADOS e WHERE e.persona = NEW.tecnico AND e.sede <> sede_servicio) THEN
        RAISE EXCEPTION 'El tecnico no trabaja en la sede del servicio';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bi
    BEFORE INSERT ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bi();


--Los detalles solo se modifican mientras el servicio esta en proceso 
--Del detalle no cambian el servicio, el item, el servicio del catalogo ni el valor cobrado.
--El tecnico del detalle debe trabajar en la sede del servicio.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bu() RETURNS TRIGGER AS
$$
DECLARE
    estado_servicio VARCHAR;
    sede_servicio VARCHAR;
BEGIN
    SELECT s.estado, s.sede INTO estado_servicio, sede_servicio FROM SERVICIOS s WHERE s.numero = NEW.servicio;

    IF NEW.servicio IS DISTINCT FROM OLD.servicio
        OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.catalogo_servicio IS DISTINCT FROM OLD.catalogo_servicio
        OR NEW.valor_cobrado IS DISTINCT FROM OLD.valor_cobrado THEN
        RAISE EXCEPTION 'Del detalle no se puede cambiar el servicio, el item, el servicio del catalogo ni el valor cobrado';
    END IF;

    IF estado_servicio <> 'E'
        AND NOT (estado_servicio = 'C' AND OLD.estado = 'E' AND NEW.estado = 'C') THEN
        RAISE EXCEPTION 'Solo se pueden modificar los detalles de los servicios en proceso';
    END IF;

    IF NEW.tecnico IS DISTINCT FROM OLD.tecnico
        AND EXISTS (SELECT 1 FROM EMPLEADOS e WHERE e.persona = NEW.tecnico AND e.sede <> sede_servicio) THEN
        RAISE EXCEPTION 'El tecnico no trabaja en la sede del servicio';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bu
    BEFORE UPDATE ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bu();


--Los detalles no se eliminan
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los detalles';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_bd
    BEFORE DELETE ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_bd();


--El valor cobrado es el precio local de la sede si no tiene, el precio base del catalogo.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_ORDENES_bi() RETURNS TRIGGER AS
$$
BEGIN
    SELECT COALESCE(o.precio_local, cs.precio_base) INTO NEW.valor_cobrado
    FROM SERVICIOS s
    JOIN OFERTAS_SERVICIOS o ON o.sede = s.sede
    JOIN CATALOGO_SERVICIOS cs ON cs.codigo = o.catalogo_servicio
    WHERE s.numero = NEW.servicio AND o.catalogo_servicio = NEW.catalogo_servicio;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_ORDENES_bi
    BEFORE INSERT ON DETALLE_ORDENES
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_ORDENES_bi();


    --CONSUMOS
    --Valores por omision
ALTER TABLE CONSUMOS ALTER COLUMN fecha_uso SET DEFAULT CURRENT_DATE;

    --Adicionar
--Solo se consumen repuestos en detalles en proceso.
--Si no se indica el precio por unidad, se toma el precio de venta del repuesto.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = NEW.servicio AND d.item = NEW.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se registran consumos en detalles en proceso';
    END IF;

    IF NEW.precio_unidad IS NULL THEN
        SELECT r.precio_venta INTO NEW.precio_unidad
        FROM REPUESTOS r
        WHERE r.serie = NEW.repuesto;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bi
    BEFORE INSERT ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bi();


--La fecha de uso no puede ser futura.
--La sede de la orden debe tener en su inventario la cantidad que se consume.
CREATE OR REPLACE FUNCTION fc_tg_2_CONSUMOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_uso > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de uso del repuesto no puede ser futura';
    END IF;

    IF COALESCE((SELECT i.cantidad
                FROM INVENTARIO i
                JOIN SERVICIOS s ON s.sede = i.sede
                WHERE s.numero = NEW.servicio AND i.repuesto = NEW.repuesto), 0) < NEW.cantidad THEN
        RAISE EXCEPTION 'No hay unidades suficientes del repuesto en la sede';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_CONSUMOS_bi
    BEFORE INSERT ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_CONSUMOS_bi();


    --Modificar
--Los consumos solo se modifican mientras el detalle esta en proceso.
--De un consumo solo cambia la cantidad si aumenta, la sede debe tener las unidades adicionales.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = OLD.servicio AND d.item = OLD.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se modifican los consumos de detalles en proceso';
    END IF;

    IF NEW.servicio IS DISTINCT FROM OLD.servicio
        OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.repuesto IS DISTINCT FROM OLD.repuesto
        OR NEW.precio_unidad IS DISTINCT FROM OLD.precio_unidad
        OR NEW.fecha_uso IS DISTINCT FROM OLD.fecha_uso THEN
        RAISE EXCEPTION 'De un consumo solo se puede modificar la cantidad';
    END IF;

    IF NEW.cantidad > OLD.cantidad
        AND COALESCE((SELECT i.cantidad
                    FROM INVENTARIO i
                    JOIN SERVICIOS s ON s.sede = i.sede
                    WHERE s.numero = NEW.servicio AND i.repuesto = NEW.repuesto), 0)
            < NEW.cantidad - OLD.cantidad THEN
        RAISE EXCEPTION 'No hay unidades suficientes del repuesto en la sede';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bu
    BEFORE UPDATE ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bu();


    --Eliminar
--Los consumos solo se eliminan mientras el detalle esta en proceso.
CREATE OR REPLACE FUNCTION fc_tg_1_CONSUMOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    IF (SELECT d.estado FROM DETALLE_ORDENES d
        WHERE d.servicio = OLD.servicio AND d.item = OLD.item) <> 'E' THEN
        RAISE EXCEPTION 'Solo se eliminan los consumos de detalles en proceso';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_CONSUMOS_bd
    BEFORE DELETE ON CONSUMOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_CONSUMOS_bd();


    --COMPRAS
    --Valores por omision
ALTER TABLE COMPRAS ALTER COLUMN fecha SET DEFAULT CURRENT_DATE;

--Consecutivo del numero de la compra (C#########) con secuencia.
CREATE SEQUENCE SQ_COMPRAS_numero OWNED BY COMPRAS.numero;
SELECT setval('SQ_COMPRAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM COMPRAS), false);
ALTER TABLE COMPRAS ALTER COLUMN numero SET DEFAULT
    'C' || LPAD(nextval('SQ_COMPRAS_numero')::TEXT, 9, '0');

    --Adicionar
--Al registrar una compra, su fecha no puede ser futura
CREATE OR REPLACE FUNCTION fc_tg_1_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de la compra no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COMPRAS_bi
    BEFORE INSERT ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COMPRAS_bi();

    --Modificar
--Una compra pagada no se modifica. De una compra solo cambia el proveedor y solo mientras no tenga detalles
--el numero, la fecha y la sede no cambian
CREATE OR REPLACE FUNCTION fc_tg_1_COMPRAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.numero) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero
        OR NEW.fecha IS DISTINCT FROM OLD.fecha
        OR NEW.sede IS DISTINCT FROM OLD.sede THEN
        RAISE EXCEPTION 'De una compra solo se puede modificar el proveedor';
    END IF;

    IF NEW.proveedor IS DISTINCT FROM OLD.proveedor
        AND EXISTS (SELECT 1 FROM DETALLE_COMPRAS dc WHERE dc.compra = OLD.numero) THEN
        RAISE EXCEPTION 'No se puede cambiar el proveedor de una compra que ya tiene detalles';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COMPRAS_bu
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COMPRAS_bu();


    --DETALLE_COMPRAS
--No se agregan detalles a una compra que ya tiene pago.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = NEW.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bi();


--No se modifican los detalles de una compra que ya tiene pago
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.compra OR pg.compra = NEW.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bu
    BEFORE UPDATE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bu();


--No se eliminan los detalles de una compra que ya tiene pago.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_COMPRAS_bd() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = OLD.compra) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede modificar';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_COMPRAS_bd
    BEFORE DELETE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_DETALLE_COMPRAS_bd();


--Si no se indica el precio por unidad se toma el precio de referencia del proveedor de la compra
--si el proveedor no tiene precio de referencia para ese repuesto, el precio se debe indicar.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.precio_unidad IS NULL THEN
        SELECT su.precio_referencia INTO NEW.precio_unidad
        FROM COMPRAS c
        JOIN SUMINISTROS su ON su.proveedor = c.proveedor
        WHERE c.numero = NEW.compra AND su.repuesto = NEW.repuesto;

        IF NEW.precio_unidad IS NULL THEN
            RAISE EXCEPTION 'Se debe indicar el precio por unidad, el proveedor no tiene precio de referencia para ese repuesto';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_COMPRAS_bi();


--No se compra un repuesto si otra sede puede trasladar toda la cantidad con sus unidades libres,
--salvo que el gerente fuerce la compra indicando una justificacion.
CREATE OR REPLACE FUNCTION fc_tg_3_DETALLE_COMPRAS_bi() RETURNS TRIGGER AS
$$
DECLARE
    sedes TEXT;
BEGIN
    IF NEW.justificacion IS NULL THEN
        SELECT string_agg(dt.sede, ', ' ORDER BY dt.sede) INTO sedes --función para unir valor a un solo texto eje: ('S02, S03')
        FROM DISPONIBLES_TRASLADO dt
        JOIN COMPRAS c ON c.numero = NEW.compra
        WHERE dt.repuesto = NEW.repuesto AND dt.sede <> c.sede AND dt.libre >= NEW.cantidad;

        IF sedes IS NOT NULL THEN
            RAISE EXCEPTION 'Hay disponibilidad en otras sedes: %', sedes;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_3_DETALLE_COMPRAS_bi
    BEFORE INSERT ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_3_DETALLE_COMPRAS_bi();


--Si cambia la cantidad de un detalle sin justificacion, otra sede no puede cubrir la nueva cantidad con sus unidades libres.
CREATE OR REPLACE FUNCTION fc_tg_2_DETALLE_COMPRAS_bu() RETURNS TRIGGER AS
$$
DECLARE
    sedes TEXT;
BEGIN
    IF NEW.cantidad IS DISTINCT FROM OLD.cantidad AND NEW.cantidad > 0 AND NEW.justificacion IS NULL THEN
        SELECT string_agg(dt.sede, ', ' ORDER BY dt.sede) INTO sedes --función para unir valor a un solo texto eje: ('S02, S03')
        FROM DISPONIBLES_TRASLADO dt
        JOIN COMPRAS c ON c.numero = NEW.compra
        WHERE dt.repuesto = NEW.repuesto AND dt.sede <> c.sede AND dt.libre >= NEW.cantidad;

        IF sedes IS NOT NULL THEN
            RAISE EXCEPTION 'Hay disponibilidad en otras sedes: %', sedes;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_DETALLE_COMPRAS_bu
    BEFORE UPDATE ON DETALLE_COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_DETALLE_COMPRAS_bu();


    --PAGOS
--Los pagos de las compras no se modifican ni se eliminan
CREATE OR REPLACE FUNCTION fc_tg_1_PAGOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'Los pagos no se pueden modificar ni eliminar';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_PAGOS_bu
    BEFORE UPDATE ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_PAGOS_bu();


CREATE OR REPLACE FUNCTION fc_tg_1_PAGOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'Los pagos no se pueden modificar ni eliminar';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_PAGOS_bd
    BEFORE DELETE ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_PAGOS_bd();


    --MOVIMIENTOS
--Un movimiento de caja es un cobro o un pago, nunca los dos a la vez.
CREATE OR REPLACE FUNCTION fc_tg_2_PAGOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM COBROS co WHERE co.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como cobro, no puede ser tambien un pago';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_2_PAGOS_bi
    BEFORE INSERT ON PAGOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_2_PAGOS_bi();


CREATE OR REPLACE FUNCTION fc_tg_1_COBROS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como pago, no puede ser tambien un cobro';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COBROS_bi
    BEFORE INSERT ON COBROS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COBROS_bi();


CREATE OR REPLACE FUNCTION fc_tg_1_COBROS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.movimiento = NEW.movimiento) THEN
        RAISE EXCEPTION 'El movimiento ya esta registrado como pago, no puede ser tambien un cobro';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_COBROS_bu
    BEFORE UPDATE OF movimiento ON COBROS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_COBROS_bu();

-- GARANTIAS: se genera sola al finalizar un detalle.
-- Empieza el dia que termina el detalle, con el kilometraje actual del vehiculo y las piezas consumidas.
CREATE OR REPLACE FUNCTION fc_tg_1_DETALLE_ORDENES_au() RETURNS TRIGGER AS
$$
DECLARE
    plantilla JSONB;
    piezas JSONB;
    km_vehiculo INTEGER;
    meses INTEGER;
BEGIN
    SELECT cs.garantia INTO plantilla
    FROM CATALOGO_SERVICIOS cs
    WHERE cs.codigo = NEW.catalogo_servicio;

    IF plantilla IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT v.kilometraje INTO km_vehiculo
    FROM SERVICIOS s
    JOIN VEHICULOS v ON v.placa = s.vehiculo
    WHERE s.numero = NEW.servicio;

    SELECT COALESCE(jsonb_agg(c.repuesto), '[]'::jsonb) INTO piezas
    FROM CONSUMOS c
    WHERE c.servicio = NEW.servicio AND c.item = NEW.item;

    meses := (plantilla -> 'cobertura' ->> 'meses')::INTEGER;

    INSERT INTO GARANTIAS (fecha_inicio, fecha_fin, condiciones, servicio, item, km_inicio)
    VALUES (NEW.fecha_fin,
            NEW.fecha_fin + meses * INTERVAL '1 month',
            jsonb_set(plantilla, '{piezas}', piezas),
            NEW.servicio, NEW.item, km_vehiculo);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_DETALLE_ORDENES_au
    AFTER UPDATE OF estado ON DETALLE_ORDENES
    FOR EACH ROW
    WHEN (OLD.estado = 'E' AND NEW.estado = 'F')
    EXECUTE FUNCTION fc_tg_1_DETALLE_ORDENES_au();

-- GARANTIAS: solo cambia el estado, y solo una garantia vigente puede reclamarse o anularse.
CREATE OR REPLACE FUNCTION fc_tg_1_GARANTIAS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.numero IS DISTINCT FROM OLD.numero OR NEW.fecha_inicio IS DISTINCT FROM OLD.fecha_inicio
        OR NEW.fecha_fin IS DISTINCT FROM OLD.fecha_fin OR NEW.condiciones IS DISTINCT FROM OLD.condiciones
        OR NEW.servicio IS DISTINCT FROM OLD.servicio OR NEW.item IS DISTINCT FROM OLD.item
        OR NEW.km_inicio IS DISTINCT FROM OLD.km_inicio THEN
        RAISE EXCEPTION 'De una garantia solo se puede modificar el estado';
    END IF;

    IF NEW.estado IS DISTINCT FROM OLD.estado AND OLD.estado <> 'V' THEN
        RAISE EXCEPTION 'Solo las garantias vigentes pueden cambiar de estado';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_GARANTIAS_bu
    BEFORE UPDATE ON GARANTIAS
    FOR EACH ROW EXECUTE FUNCTION fc_tg_1_GARANTIAS_bu();

CREATE OR REPLACE FUNCTION fc_tg_1_GARANTIAS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar las garantias';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_GARANTIAS_bd
    BEFORE DELETE ON GARANTIAS
    FOR EACH ROW EXECUTE FUNCTION fc_tg_1_GARANTIAS_bd();


    --TRASLADOS
    --Valores por omision
ALTER TABLE TRASLADOS ALTER COLUMN fecha_solicitud SET DEFAULT CURRENT_DATE;
ALTER TABLE TRASLADOS ALTER COLUMN estado SET DEFAULT 'P'; --P: Pendiente

--Consecutivo del numero del traslado (TR########) con secuencia.
CREATE SEQUENCE SQ_TRASLADOS_numero OWNED BY TRASLADOS.numero;
SELECT setval('SQ_TRASLADOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 3)::INTEGER), 0) + 1 FROM TRASLADOS), false);
ALTER TABLE TRASLADOS ALTER COLUMN numero SET DEFAULT
    'TR' || LPAD(nextval('SQ_TRASLADOS_numero')::TEXT, 8, '0');

    --Adicionar
--La fecha de solicitud no puede ser futura.
--La sede de la que sale el repuesto debe tener libre la cantidad que se traslada.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bi() RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.fecha_solicitud > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de solicitud del traslado no puede ser futura';
    END IF;

    IF COALESCE((SELECT dt.libre
                FROM DISPONIBLES_TRASLADO dt
                WHERE dt.sede = NEW.sede_sale AND dt.repuesto = NEW.repuesto), 0) < NEW.cantidad THEN
        RAISE EXCEPTION 'La sede de salida no tiene unidades libres suficientes del repuesto';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bi
    BEFORE INSERT ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bi();


    --Modificar
--Solo se modifican los traslados pendientes, y de ellos solo cambia el estado (se recibe o se cancela).
--Al recibirlo, si no se indica la fecha de recibido es la de hoy.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bu() RETURNS TRIGGER AS
$$
BEGIN
    IF OLD.estado <> 'P' THEN
        RAISE EXCEPTION 'Solo se modifican los traslados pendientes';
    END IF;

    IF NEW.numero IS DISTINCT FROM OLD.numero
        OR NEW.cantidad IS DISTINCT FROM OLD.cantidad
        OR NEW.fecha_solicitud IS DISTINCT FROM OLD.fecha_solicitud
        OR NEW.detalle IS DISTINCT FROM OLD.detalle
        OR NEW.sede_llega IS DISTINCT FROM OLD.sede_llega
        OR NEW.sede_sale IS DISTINCT FROM OLD.sede_sale
        OR NEW.repuesto IS DISTINCT FROM OLD.repuesto THEN
        RAISE EXCEPTION 'De un traslado solo se puede modificar el estado';
    END IF;

    IF NEW.estado = 'R' AND NEW.fecha_recibido IS NULL THEN
        NEW.fecha_recibido := CURRENT_DATE;
    ELSIF NEW.fecha_recibido > CURRENT_DATE THEN
        RAISE EXCEPTION 'La fecha de recibido del traslado no puede ser futura';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bu
    BEFORE UPDATE ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bu();


    --Eliminar
--Los traslados no se eliminan.
CREATE OR REPLACE FUNCTION fc_tg_1_TRASLADOS_bd() RETURNS TRIGGER AS
$$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los traslados';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_1_TRASLADOS_bd
    BEFORE DELETE ON TRASLADOS
    FOR EACH ROW
    EXECUTE FUNCTION fc_tg_1_TRASLADOS_bd();

    --XDisparadores

    --SERVICIOS
-- ALTER TABLE SERVICIOS ALTER COLUMN fecha_inicio DROP DEFAULT;
-- ALTER TABLE SERVICIOS ALTER COLUMN estado DROP DEFAULT;
-- ALTER TABLE SERVICIOS ALTER COLUMN numero DROP DEFAULT;
-- DROP SEQUENCE IF EXISTS SQ_SERVICIOS_numero;

-- DROP TRIGGER IF EXISTS tg_1_SERVICIOS_bi ON SERVICIOS;
-- DROP TRIGGER IF EXISTS tg_1_SERVICIOS_bu ON SERVICIOS;
-- DROP TRIGGER IF EXISTS tg_1_SERVICIOS_au ON SERVICIOS;
-- DROP TRIGGER IF EXISTS tg_2_SERVICIOS_bd ON SERVICIOS;
-- DROP FUNCTION IF EXISTS fc_tg_1_SERVICIOS_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_SERVICIOS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_1_SERVICIOS_au();
-- DROP FUNCTION IF EXISTS fc_tg_2_SERVICIOS_bd();

    --DETALLE_ORDENES
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_ORDENES_au ON DETALLE_ORDENES;
-- DROP TRIGGER IF EXISTS tg_2_DETALLE_ORDENES_bi ON DETALLE_ORDENES;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_ORDENES_bd ON DETALLE_ORDENES;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_ORDENES_bu ON DETALLE_ORDENES;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_ORDENES_bi ON DETALLE_ORDENES;
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_ORDENES_au();
-- DROP FUNCTION IF EXISTS fc_tg_2_DETALLE_ORDENES_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_ORDENES_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_ORDENES_bu();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_ORDENES_bi();

    --CONSUMOS
-- ALTER TABLE CONSUMOS ALTER COLUMN fecha_uso DROP DEFAULT;

-- DROP TRIGGER IF EXISTS tg_1_CONSUMOS_bd ON CONSUMOS;
-- DROP TRIGGER IF EXISTS tg_1_CONSUMOS_bu ON CONSUMOS;
-- DROP TRIGGER IF EXISTS tg_2_CONSUMOS_bi ON CONSUMOS;
-- DROP TRIGGER IF EXISTS tg_1_CONSUMOS_bi ON CONSUMOS;
-- DROP FUNCTION IF EXISTS fc_tg_1_CONSUMOS_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_CONSUMOS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_2_CONSUMOS_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_CONSUMOS_bi();

    --GARANTIAS
-- ALTER TABLE GARANTIAS ALTER COLUMN estado DROP DEFAULT;
-- ALTER TABLE GARANTIAS ALTER COLUMN numero DROP DEFAULT;
-- DROP SEQUENCE IF EXISTS SQ_GARANTIAS_numero;

-- DROP TRIGGER IF EXISTS tg_1_GARANTIAS_bd ON GARANTIAS;
-- DROP TRIGGER IF EXISTS tg_1_GARANTIAS_bu ON GARANTIAS;
-- DROP FUNCTION IF EXISTS fc_tg_1_GARANTIAS_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_GARANTIAS_bu();

    --COMPRAS
-- ALTER TABLE COMPRAS ALTER COLUMN fecha DROP DEFAULT;
-- ALTER TABLE COMPRAS ALTER COLUMN numero DROP DEFAULT;
-- DROP SEQUENCE IF EXISTS SQ_COMPRAS_numero;

-- DROP TRIGGER IF EXISTS tg_1_COMPRAS_bi ON COMPRAS;
-- DROP TRIGGER IF EXISTS tg_1_COMPRAS_bu ON COMPRAS;
-- DROP FUNCTION IF EXISTS fc_tg_1_COMPRAS_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_COMPRAS_bu();

    --DETALLE_COMPRAS
-- DROP TRIGGER IF EXISTS tg_2_DETALLE_COMPRAS_bu ON DETALLE_COMPRAS;
-- DROP TRIGGER IF EXISTS tg_3_DETALLE_COMPRAS_bi ON DETALLE_COMPRAS;
-- DROP FUNCTION IF EXISTS fc_tg_2_DETALLE_COMPRAS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_3_DETALLE_COMPRAS_bi();
-- DROP TRIGGER IF EXISTS tg_2_DETALLE_COMPRAS_bi ON DETALLE_COMPRAS;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_COMPRAS_bd ON DETALLE_COMPRAS;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_COMPRAS_bu ON DETALLE_COMPRAS;
-- DROP TRIGGER IF EXISTS tg_1_DETALLE_COMPRAS_bi ON DETALLE_COMPRAS;
-- DROP FUNCTION IF EXISTS fc_tg_2_DETALLE_COMPRAS_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_COMPRAS_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_COMPRAS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_1_DETALLE_COMPRAS_bi();

    --PAGOS
-- DROP TRIGGER IF EXISTS tg_2_PAGOS_bi ON PAGOS;
-- DROP TRIGGER IF EXISTS tg_1_PAGOS_bd ON PAGOS;
-- DROP TRIGGER IF EXISTS tg_1_PAGOS_bu ON PAGOS;
-- DROP FUNCTION IF EXISTS fc_tg_2_PAGOS_bi();
-- DROP FUNCTION IF EXISTS fc_tg_1_PAGOS_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_PAGOS_bu();

    --COBROS
-- DROP TRIGGER IF EXISTS tg_1_COBROS_bu ON COBROS;
-- DROP TRIGGER IF EXISTS tg_1_COBROS_bi ON COBROS;
-- DROP FUNCTION IF EXISTS fc_tg_1_COBROS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_1_COBROS_bi();

    --MOVIMIENTOS
-- ALTER TABLE MOVIMIENTOS ALTER COLUMN fecha DROP DEFAULT;
-- ALTER TABLE MOVIMIENTOS ALTER COLUMN numero DROP DEFAULT;
-- DROP SEQUENCE IF EXISTS SQ_MOVIMIENTOS_numero;

    --TRASLADOS
-- DROP TRIGGER IF EXISTS tg_1_TRASLADOS_bd ON TRASLADOS;
-- DROP TRIGGER IF EXISTS tg_1_TRASLADOS_bu ON TRASLADOS;
-- DROP TRIGGER IF EXISTS tg_1_TRASLADOS_bi ON TRASLADOS;
-- DROP FUNCTION IF EXISTS fc_tg_1_TRASLADOS_bd();
-- DROP FUNCTION IF EXISTS fc_tg_1_TRASLADOS_bu();
-- DROP FUNCTION IF EXISTS fc_tg_1_TRASLADOS_bi();
-- ALTER TABLE TRASLADOS ALTER COLUMN fecha_solicitud DROP DEFAULT;
-- ALTER TABLE TRASLADOS ALTER COLUMN estado DROP DEFAULT;
-- ALTER TABLE TRASLADOS ALTER COLUMN numero DROP DEFAULT;
-- DROP SEQUENCE IF EXISTS SQ_TRASLADOS_numero;

--Indices
--CRUD de Servicios: las ordenes se buscan por sede y estado 
CREATE INDEX IX_SERVICIOS_SEDE_ESTADO ON SERVICIOS(sede, estado);

--CRUD de Compras: los detalles de compra se buscan por repuesto
CREATE INDEX IX_DETALLE_COMPRAS_REPUESTO ON DETALLE_COMPRAS(repuesto);

    --XIndices
-- DROP INDEX IF EXISTS IX_SERVICIOS_SEDE_ESTADO;
-- DROP INDEX IF EXISTS IX_DETALLE_COMPRAS_REPUESTO;

--Vistas
--Inventario: unidades disponibles de cada repuesto en cada sede.
--se calcula como = cantidad = compras + traslados recibidos que llegan - traslados que salen - consumos
--Los traslados pendientes ya restan en la sede que sale los cancelados no cuentan.
CREATE VIEW INVENTARIO AS
SELECT  m.sede,
        m.repuesto,
        SUM(m.cantidad) AS cantidad
FROM ( -- Devuelve una tabla con la estrcutura -> sede / repuesto / cantidad (- o + dependiendo)
    SELECT c.sede, dc.repuesto, dc.cantidad
    FROM DETALLE_COMPRAS dc                     -- La cantidad que se compra de un repuesto
    JOIN COMPRAS c ON c.numero = dc.compra
    UNION ALL
    SELECT t.sede_llega, t.repuesto, t.cantidad
    FROM TRASLADOS t                            -- Cuando el traslado llego a la sede
    WHERE t.estado = 'R'
    UNION ALL
    SELECT t.sede_sale, t.repuesto, -t.cantidad
    FROM TRASLADOS t                            -- Cuando el traslado sale de la sede (pendiente o recibido)
    WHERE t.estado IN ('P', 'R')
    UNION ALL
    SELECT s.sede, co.repuesto, -co.cantidad
    FROM CONSUMOS co                            -- La cantidad de respuestos usados en reparaciones 
    JOIN SERVICIOS s ON s.numero = co.servicio
) m
GROUP BY m.sede, m.repuesto;

--Ganancia de cada sede en cada mes (AAAA-MM) en el que hubo movimientos de caja pagados.
--ganancia = total cobrado - total de compras pagadas - salarios mensuales de los empleados de la sede
CREATE VIEW GANANCIAS_SEDES AS
SELECT  t.sede,
        t.nombre,
        t.mes,
        t.totalCobrado,
        t.totalCompras,
        t.totalSalarios,
        t.totalCobrado - t.totalCompras - t.totalSalarios AS ganancia
FROM (
    SELECT  se.numero AS sede,
            se.nombre,
            me.mes,
            COALESCE((SELECT SUM(m.valor)   -- suma de todos los cobros de servicios
                        FROM COBROS c
                        JOIN MOVIMIENTOS m ON m.numero = c.movimiento
                        JOIN SERVICIOS s ON s.numero = c.orden
                        WHERE s.sede = se.numero AND m.estado = 'P'
                        AND TO_CHAR(m.fecha, 'YYYY-MM') = me.mes), 0) AS totalCobrado,
            COALESCE((SELECT SUM(m.valor)   -- suma de todos los pagos hechos a proveedores (resta)
                        FROM PAGOS pg
                        JOIN MOVIMIENTOS m ON m.numero = pg.movimiento
                        JOIN COMPRAS co ON co.numero = pg.compra
                        WHERE co.sede = se.numero AND m.estado = 'P'
                        AND TO_CHAR(m.fecha, 'YYYY-MM') = me.mes), 0) AS totalCompras,
            COALESCE((SELECT SUM(e.salario) -- la suma de los salarios de los empleados que ya trabajaban ese mes
                        FROM EMPLEADOS e
                        WHERE e.sede = se.numero
                        AND TO_CHAR(e.fecha_ingreso, 'YYYY-MM') <= me.mes), 0) AS totalSalarios
    FROM SEDES se
    -- arma la tabla de combinaciones sede × mes
    CROSS JOIN (SELECT DISTINCT TO_CHAR(m.fecha, 'YYYY-MM') AS mes
                FROM MOVIMIENTOS m
                WHERE m.estado = 'P') me
) t;

--Valor generado por cada tecnico en cada mes (AAAA-MM), con sus detalles de orden finalizados.
CREATE VIEW VALORES_TECNICOS AS
SELECT  p.cedula,
        p.nombre,
        p.apellido,
        e.sede,
        TO_CHAR(d.fecha_fin, 'YYYY-MM') AS mes,
        COUNT(*) AS trabajosFinalizados,
        SUM(d.valor_cobrado) AS valorGenerado,          -- este número no refleja la utilidad
        SUM(d.horas_trabajadas) AS horasTrabajadas,
        SUM(cs.tiempo_medio) AS horasEstimadas,
        SUM(d.horas_trabajadas) - SUM(cs.tiempo_medio) AS diferencia
FROM DETALLE_ORDENES d
JOIN EMPLEADOS e ON e.persona = d.tecnico
JOIN PERSONAS p ON p.cedula = e.persona
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE d.estado = 'F'
GROUP BY p.cedula, p.nombre, p.apellido, e.sede, TO_CHAR(d.fecha_fin, 'YYYY-MM');

--Cobros pagados de cada cliente: una fila por orden cobrada, con el vehiculo y la fecha del cobro.
CREATE VIEW COBROS_CLIENTES AS
SELECT  p.cedula,
        p.nombre,
        p.apellido,
        v.placa,
        s.numero AS orden,
        m.fecha,
        m.valor
FROM COBROS c
JOIN MOVIMIENTOS m ON m.numero = c.movimiento
JOIN SERVICIOS s ON s.numero = c.orden
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN PERSONAS p ON p.cedula = v.cliente
WHERE m.estado = 'P';

--Existencias y consumo de cada repuesto en cada sede, para saber cuales estan por agotarse.
CREATE VIEW REPUESTOS_POR_AGOTARSE AS
SELECT  i.sede,
        r.serie,
        r.nombre,
        i.cantidad AS cantidadDisponible,
        COALESCE(u.cantidadUsada, 0) AS cantidadUsada,
        COALESCE(ROUND(u.cantidadUsada / u.meses, 2), 0) AS consumoMensualPromedio
FROM INVENTARIO i       -- inventario trae los respuesto disponibles 
JOIN REPUESTOS r ON r.serie = i.repuesto
LEFT JOIN (             -- este left join trae los consumos
    SELECT  s.sede,
            co.repuesto,
            SUM(co.cantidad) AS cantidadUsada,
            COUNT(DISTINCT TO_CHAR(co.fecha_uso, 'YYYY-MM')) AS meses
    FROM CONSUMOS co
    JOIN SERVICIOS s ON s.numero = co.servicio
    GROUP BY s.sede, co.repuesto
) u ON u.sede = i.sede AND u.repuesto = i.repuesto;


CREATE VIEW COBERTURA_GARANTIAS AS
SELECT  g.numero AS garantia, s.numero AS orden, s.sede AS sede, v.placa AS placa, v.cliente AS cliente,
        cs.nombre AS servicio_cubierto, g.condiciones->>'descripcion' AS descripcion,
        g.fecha_inicio AS desde, g.fecha_fin AS hasta, (g.fecha_fin - CURRENT_DATE) AS dias_restantes,
        (g.condiciones->'cobertura'->>'meses')::INTEGER AS cobertura_meses,
        (g.condiciones->'cobertura'->>'km')::INTEGER AS cobertura_km,
        v.kilometraje AS km_actual,

        (SELECT string_agg(r.nombre, ', ' ORDER BY r.nombre)
         FROM jsonb_array_elements_text(g.condiciones->'piezas') p(serie)
         JOIN REPUESTOS r ON r.serie = p.serie) AS piezas_cubiertas,

        (SELECT string_agg(e, ', ')
         FROM jsonb_array_elements_text(g.condiciones->'exclusiones') e) AS exclusiones,

        (CURRENT_DATE BETWEEN g.fecha_inicio AND g.fecha_fin
            AND (g.condiciones->'cobertura'->>'km' IS NULL
                OR v.kilometraje <= g.km_inicio + (g.condiciones->'cobertura'->>'km')::INTEGER)) AS cubre_hoy,

        g.km_inicio + (g.condiciones->'cobertura'->>'km')::INTEGER AS mk_maximo
FROM GARANTIAS g
JOIN DETALLE_ORDENES d ON d.servicio = g.servicio AND d.item = g.item
JOIN SERVICIOS s ON s.numero = g.servicio
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE g.estado = 'V' AND s.estado = 'F' AND d.estado = 'F';

--Reservas: lo que aun necesitan los detalles en proceso de cada sede (requerido - consumido).
CREATE VIEW RESERVAS AS
SELECT  s.sede,
        rq.repuesto,
        SUM(GREATEST(rq.cantidad - COALESCE(co.cantidad, 0), 0)) AS cantidad
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
JOIN REQUERIMIENTOS rq ON rq.catalogo_servicio = d.catalogo_servicio
LEFT JOIN CONSUMOS co ON co.servicio = d.servicio AND co.item = d.item AND co.repuesto = rq.repuesto
WHERE s.estado = 'E' AND d.estado = 'E'
GROUP BY s.sede, rq.repuesto
HAVING SUM(GREATEST(rq.cantidad - COALESCE(co.cantidad, 0), 0)) > 0;

--Disponibles para traslado: libre = disponible - reservado - margen (consumo de los ultimos 3 meses / 3).
CREATE VIEW DISPONIBLES_TRASLADO AS
SELECT  i.sede,
        se.nombre AS nombreSede,
        i.repuesto,
        r.nombre,
        i.cantidad AS disponible,
        COALESCE(rs.cantidad, 0) AS reservado,
        COALESCE(m.margen, 0) AS margen,
        i.cantidad - COALESCE(rs.cantidad, 0) - COALESCE(m.margen, 0) AS libre
FROM INVENTARIO i
JOIN SEDES se ON se.numero = i.sede
JOIN REPUESTOS r ON r.serie = i.repuesto
LEFT JOIN RESERVAS rs ON rs.sede = i.sede AND rs.repuesto = i.repuesto
LEFT JOIN (             -- margen de seguridad
    SELECT  s.sede,
            co.repuesto,
            CEIL(SUM(co.cantidad) / 3.0)::INTEGER AS margen
    FROM CONSUMOS co
    JOIN SERVICIOS s ON s.numero = co.servicio
    JOIN DETALLE_ORDENES d ON d.servicio = co.servicio AND d.item = co.item
    WHERE d.estado <> 'C' AND co.fecha_uso > CURRENT_DATE - INTERVAL '3 months'
    GROUP BY s.sede, co.repuesto
) m ON m.sede = i.sede AND m.repuesto = i.repuesto;

    --XVistas
-- DROP VIEW IF EXISTS DISPONIBLES_TRASLADO;
-- DROP VIEW IF EXISTS RESERVAS;
-- DROP VIEW IF EXISTS COBERTURA_GARANTIAS;
-- DROP VIEW IF EXISTS REPUESTOS_POR_AGOTARSE;
-- DROP VIEW IF EXISTS COBROS_CLIENTES;
-- DROP VIEW IF EXISTS VALORES_TECNICOS;
-- DROP VIEW IF EXISTS GANANCIAS_SEDES;
-- DROP VIEW IF EXISTS INVENTARIO;

-- MecaData PoblarOK
INSERT INTO PERSONAS (cedula, nombre, apellido, correo, telefono) VALUES
    ('1010101010', 'Ana', 'Gomez', 'ana.gomez@mail.com', '3001234567'),
    ('2020202020', 'Luis', 'Perez', 'luis.perez@mail.com', '3109876543'),
    ('3030303030', 'Sofia', 'Martinez', 'sofia.martinez@mail.com', '3112223344'),
    ('5050505050', 'Camila', 'Torres', 'camila.torres@mail.com', '3125556677'),
    ('6060606060', 'Jorge', 'Ramirez', 'jorge.ramirez@mail.com', '3138889900'),
    ('7070707070', 'Pedro', 'Castro', 'pedro.castro@mail.com', '3141112233'),
    ('8080808080', 'Laura', 'Moreno', 'laura.moreno@mail.com', '3154443322'),
    ('1111111111', 'Andres', 'Lopez', 'andres.lopez@mail.com', '3160001122'),
    ('1212121212', 'Valentina', 'Suarez', 'valentina.suarez@mail.com', '3171112233'),
    ('1313131313', 'Mateo', 'Herrera', 'mateo.herrera@mail.com', '3182223344'),
    ('1414141414', 'Sara', 'Jimenez', 'sara.jimenez@mail.com', '3193334455'),
    ('1515151515', 'Daniela', 'Vargas', 'daniela.vargas@mail.com', '3004445566'),
    ('1616161616', 'Felipe', 'Cardenas', 'felipe.cardenas@mail.com', '3015556677'),
    ('1717171717', 'Natalia', 'Rios', 'natalia.rios@mail.com', '3026667788'),
    ('1818181818', 'Juan', 'Mendez', 'juan.mendez@mail.com', '3037778899'),
    ('1919191919', 'Paula', 'Ortiz', 'paula.ortiz@mail.com', '3048889900'),
    ('2121212121', 'Diego', 'Salazar', 'diego.salazar@mail.com', '3059990011');

INSERT INTO CLIENTES (fecha_registro, persona) VALUES
    ('2024-01-15', '1010101010'),
    ('2025-06-10', '7070707070'),
    ('2026-01-20', '5050505050'),
    ('2025-11-03', '1515151515'),
    ('2026-02-14', '1616161616'),
    ('2026-03-09', '1717171717'),
    ('2026-04-22', '1818181818'),
    ('2026-05-30', '1919191919'),
    ('2026-07-11', '2121212121');

INSERT INTO VEHICULOS (placa, kilometraje, marca, modelo, cilindraje, color, cliente) VALUES
    ('ABC123', 45000, 'Mazda', 2020, 2000, 'Rojo', '1010101010'),
    ('DEF456', 82000, 'Chevrolet', 2017, 1400, 'Gris', '1010101010'),
    ('GHI789', 15000, 'Renault', 2023, 1600, 'Blanco', '7070707070'),
    ('JKL321', 98000, 'Toyota', 2019, 1800, 'Negro', '1515151515'),
    ('MNO654', 37000, 'Kia', 2021, 1600, 'Azul', '1616161616'),
    ('BCD579', 121000, 'Mazda', 2015, 1600, 'Verde', '1616161616'),
    ('PQR987', 143000, 'Ford', 2016, 2500, 'Plata', '1717171717'),
    ('STU246', 22000, 'Nissan', 2022, 1600, 'Blanco', '1818181818'),
    ('VWX135', 76000, 'Volkswagen', 2018, 1400, 'Rojo', '1919191919'),
    ('YZA864', 54000, 'Hyundai', 2020, 2000, 'Gris', '2121212121'),
    ('EFG102', 8000, 'Renault', 2024, 1300, 'Negro', '5050505050');

INSERT INTO AUTOMOVILES (vehiculo, numero_puertas) VALUES
    ('ABC123', 4),
    ('DEF456', 5),
    ('GHI789', 4),
    ('JKL321', 4),
    ('MNO654', 5),
    ('BCD579', 4),
    ('PQR987', 4),
    ('STU246', 5),
    ('VWX135', 3),
    ('YZA864', 4),
    ('EFG102', 5);

INSERT INTO SEDES (numero, nombre, direccion, telefono) VALUES
    ('S01', 'Sede Norte', 'Av 19 # 100-10', '6011234567'),
    ('S02', 'Sede Sur', 'Cra 30 # 1-50', '6017654321'),
    ('S03', 'Sede Centro', 'Calle 26 # 13-40', '6013339988');

INSERT INTO EMPLEADOS (cargo, fecha_ingreso, salario, persona, sede) VALUES
    ('T', '2023-03-01', 2100000.00, '2020202020', 'S01'),
    ('G', '2021-01-10', 4500000.00, '3030303030', 'S01'),
    ('T', '2022-05-16', 2400000.00, '5050505050', 'S01'),
    ('T', '2024-02-01', 1900000.00, '6060606060', 'S02'),
    ('G', '2020-08-03', 4300000.00, '8080808080', 'S02'),
    ('T', '2025-09-15', 2000000.00, '1111111111', 'S02'),
    ('G', '2026-08-01', 4200000.00, '1212121212', 'S03'),
    ('T', '2026-08-01', 2200000.00, '1313131313', 'S03'),
    ('T', '2026-08-01', 1800000.00, '1414141414', 'S03');

INSERT INTO TECNICOS (especialidad, empleado) VALUES
    ('Motor', '2020202020'),
    ('Alineacion', '5050505050'),
    ('Frenos', '6060606060'),
    ('Motor', '1111111111'),
    ('Transmision', '1313131313'),
    ('Frenos', '1414141414');

INSERT INTO CATALOGO_SERVICIOS (codigo, nombre, descripcion, precio_base, tiempo_medio) VALUES
    ('CS01', 'Cambio de aceite', 'Cambio de aceite y filtro', 150000.00, 1.50),
    ('CS02', 'Revision de frenos', 'Revision y cambio de pastillas de freno', 220000.00, 2),
    ('CS03', 'Alineacion y balanceo', 'Alineacion de direccion y balanceo de llantas', 90000.00, 1),
    ('CS04', 'Reparacion de motor', 'Ajuste de motor y cambio de empaques', 3800000.00, 16),
    ('CS05', 'Cambio de embrague', 'Cambio del kit de embrague', 1900000.00, 6),
    ('CS06', 'Mantenimiento general', 'Revision de 40 puntos y cambio de fluidos', 750000.00, 4);

UPDATE CATALOGO_SERVICIOS SET garantia = '{"descripcion": "Cubre fugas del filtro de aceite", "cobertura": {"meses": 1, "km": 1000}, "exclusiones": ["aceite distinto al recomendado"]}' WHERE codigo = 'CS01';
UPDATE CATALOGO_SERVICIOS SET garantia = '{"descripcion": "Cubre desgaste prematuro de pastillas", "cobertura": {"meses": 6, "km": 10000}, "exclusiones": ["discos rayados", "uso en competencia"]}' WHERE codigo = 'CS02';
UPDATE CATALOGO_SERVICIOS SET garantia = '{"descripcion": "Cubre fallas del ajuste de motor", "cobertura": {"meses": 12, "km": 20000}, "exclusiones": ["sobrecalentamiento por falta de refrigerante", "combustible adulterado"]}' WHERE codigo = 'CS04';
UPDATE CATALOGO_SERVICIOS SET garantia = '{"descripcion": "Cubre el kit de embrague instalado", "cobertura": {"meses": 6, "km": null}, "exclusiones": ["mal uso del embrague"]}' WHERE codigo = 'CS05';
UPDATE CATALOGO_SERVICIOS SET garantia = '{"descripcion": "Cubre los fluidos y filtros cambiados", "cobertura": {"meses": 3, "km": 5000}, "exclusiones": ["fugas por golpes"]}' WHERE codigo = 'CS06';

INSERT INTO OFERTAS_SERVICIOS (habilitado, precio_local, catalogo_servicio, sede) VALUES
    (TRUE, 160000.00, 'CS01', 'S01'),
    (TRUE, NULL, 'CS02', 'S01'),
    (FALSE, 95000.00, 'CS03', 'S01'),
    (TRUE, NULL, 'CS04', 'S01'),
    (TRUE, 1950000.00, 'CS05', 'S01'),
    (TRUE, NULL, 'CS06', 'S01'),
    (TRUE, 155000.00, 'CS01', 'S02'),
    (TRUE, 230000.00, 'CS02', 'S02'),
    (TRUE, 3600000.00, 'CS04', 'S02'),
    (TRUE, 720000.00, 'CS06', 'S02'),
    (TRUE, NULL, 'CS01', 'S03'),
    (TRUE, NULL, 'CS02', 'S03'),
    (TRUE, 85000.00, 'CS03', 'S03'),
    (TRUE, NULL, 'CS05', 'S03'),
    (TRUE, NULL, 'CS06', 'S03');

INSERT INTO REPUESTOS (serie, tipo, nombre, precio_venta) VALUES
    ('R001', 'Filtro', 'Filtro de aceite', 25000.00),
    ('R002', 'Freno', 'Pastillas de freno', 60000.00),
    ('R003', 'Motor', 'Kit de empaques de motor', 780000.00),
    ('R004', 'Transmision', 'Kit de embrague', 640000.00),
    ('R005', 'Lubricante', 'Aceite 5W30 (galon)', 75000.00),
    ('R006', 'Freno', 'Liquido de frenos', 32000.00);

INSERT INTO SERVICIOS (numero, fecha_inicio, fecha_fin, estado, vehiculo, sede) VALUES
    ('OS26-00000001', '2026-11-03', NULL, 'E', 'ABC123', 'S01'),
    ('OS26-00000002', '2026-09-14', NULL, 'E', 'DEF456', 'S01'),
    ('OS26-00000003', '2026-10-05', NULL, 'E', 'GHI789', 'S02'),
    ('OS26-00000004', '2026-10-20', '2026-10-21', 'C', 'GHI789', 'S02'),
    ('OS26-00000005', '2026-09-03', NULL, 'E', 'JKL321', 'S01'),
    ('OS26-00000006', '2026-09-22', NULL, 'E', 'MNO654', 'S01'),
    ('OS26-00000007', '2026-10-02', NULL, 'E', 'PQR987', 'S01'),
    ('OS26-00000008', '2026-10-14', NULL, 'E', 'BCD579', 'S01'),
    ('OS26-00000009', '2026-10-20', NULL, 'E', 'STU246', 'S01'),
    ('OS26-00000010', '2026-10-27', NULL, 'E', 'EFG102', 'S01'),
    ('OS26-00000011', '2026-11-05', NULL, 'E', 'VWX135', 'S01'),
    ('OS26-00000012', '2026-11-10', NULL, 'E', 'YZA864', 'S01'),
    ('OS26-00000013', '2026-09-08', NULL, 'E', 'GHI789', 'S02'),
    ('OS26-00000014', '2026-09-25', NULL, 'E', 'YZA864', 'S02'),
    ('OS26-00000015', '2026-10-09', NULL, 'E', 'JKL321', 'S02'),
    ('OS26-00000016', '2026-10-22', NULL, 'E', 'STU246', 'S02'),
    ('OS26-00000017', '2026-10-28', NULL, 'E', 'MNO654', 'S02'),
    ('OS26-00000018', '2026-11-11', NULL, 'E', 'PQR987', 'S02'),
    ('OS26-00000019', '2026-09-15', NULL, 'E', 'VWX135', 'S03'),
    ('OS26-00000020', '2026-10-06', NULL, 'E', 'BCD579', 'S03'),
    ('OS26-00000021', '2026-10-19', NULL, 'E', 'EFG102', 'S03'),
    ('OS26-00000022', '2026-11-04', NULL, 'E', 'YZA864', 'S03');

SELECT setval('SQ_SERVICIOS_numero',
                (SELECT COALESCE(MAX(SPLIT_PART(numero, '-', 2)::INTEGER), 0) + 1 FROM SERVICIOS), false);

INSERT INTO DETALLE_ORDENES (item, valor_cobrado, estado, fecha_inicio, fecha_fin, catalogo_servicio, servicio, tecnico, horas_trabajadas, diagnostico) VALUES
    (1, 160000.00, 'E', '2026-11-03', NULL, 'CS01', 'OS26-00000001', '2020202020', 1.50, NULL),
    (1, 220000.00, 'E', '2026-09-14', '2026-09-15', 'CS02', 'OS26-00000002', '2020202020', 2, '{"sintomas": ["ruido al frenar", "pedal esponjoso"], "hallazgos": "Pastillas delanteras al 10% de vida util", "recomendaciones": ["cambiar discos en 5000 km"]}'),
    (1, 230000.00, 'E', '2026-10-05', '2026-10-06', 'CS02', 'OS26-00000003', '6060606060', 2.50, '{"sintomas": ["vibracion al frenar"], "hallazgos": "Pastillas cristalizadas"}'),
    (1, 3800000.00, 'E', '2026-09-03', '2026-09-08', 'CS04', 'OS26-00000005', '2020202020', 18, '{"sintomas": ["perdida de potencia", "humo azul en el escape"], "hallazgos": "Empaque de culata y anillos desgastados", "recomendaciones": ["cambio de aceite a los 1000 km"]}'),
    (2, 750000.00, 'E', '2026-09-03', '2026-09-04', 'CS06', 'OS26-00000005', '5050505050', 4.50, NULL),
    (1, 1950000.00, 'E', '2026-09-22', '2026-09-24', 'CS05', 'OS26-00000006', '2020202020', 6.50, '{"sintomas": ["el embrague patina"], "hallazgos": "Disco de embrague al limite de desgaste"}'),
    (2, 160000.00, 'E', '2026-09-22', '2026-09-22', 'CS01', 'OS26-00000006', '5050505050', 1, NULL),
    (1, 3800000.00, 'E', '2026-10-02', '2026-10-07', 'CS04', 'OS26-00000007', '2020202020', 15, NULL),
    (2, 220000.00, 'E', '2026-10-02', '2026-10-03', 'CS02', 'OS26-00000007', '5050505050', 2, NULL),
    (1, 750000.00, 'E', '2026-10-14', '2026-10-14', 'CS06', 'OS26-00000008', '5050505050', 3.50, NULL),
    (2, 160000.00, 'E', '2026-10-14', '2026-10-14', 'CS01', 'OS26-00000008', '5050505050', 1.50, NULL),
    (1, 3800000.00, 'E', '2026-10-20', '2026-10-24', 'CS04', 'OS26-00000009', '2020202020', 17, '{"sintomas": ["perdida de potencia", "humo azul en el escape"], "hallazgos": "Empaque de culata y anillos desgastados", "recomendaciones": ["cambio de aceite a los 1000 km"]}'),
    (1, 1950000.00, 'E', '2026-10-27', '2026-10-29', 'CS05', 'OS26-00000010', '2020202020', 7, NULL),
    (1, 220000.00, 'E', '2026-11-05', '2026-11-05', 'CS02', 'OS26-00000011', '5050505050', 2.50, NULL),
    (2, 750000.00, 'E', '2026-11-05', '2026-11-06', 'CS06', 'OS26-00000011', '5050505050', 4, NULL),
    (1, 160000.00, 'E', '2026-11-10', NULL, 'CS01', 'OS26-00000012', '5050505050', NULL, NULL),
    (1, 3600000.00, 'E', '2026-09-08', '2026-09-12', 'CS04', 'OS26-00000013', '1111111111', 17, '{"sintomas": ["perdida de potencia", "humo azul en el escape"], "hallazgos": "Empaque de culata y anillos desgastados", "recomendaciones": ["cambio de aceite a los 1000 km"]}'),
    (2, 230000.00, 'E', '2026-09-08', '2026-09-09', 'CS02', 'OS26-00000013', '6060606060', 2, NULL),
    (1, 720000.00, 'E', '2026-09-25', '2026-09-25', 'CS06', 'OS26-00000014', '1111111111', 4, NULL),
    (2, 155000.00, 'E', '2026-09-25', '2026-09-25', 'CS01', 'OS26-00000014', '6060606060', 1, NULL),
    (1, 3600000.00, 'E', '2026-10-09', '2026-10-15', 'CS04', 'OS26-00000015', '1111111111', 14, NULL),
    (1, 230000.00, 'E', '2026-10-22', '2026-10-22', 'CS02', 'OS26-00000016', '6060606060', 3, NULL),
    (2, 720000.00, 'E', '2026-10-22', '2026-10-23', 'CS06', 'OS26-00000016', '1111111111', 4.50, NULL),
    (1, 3600000.00, 'E', '2026-10-28', '2026-10-31', 'CS04', 'OS26-00000017', '1111111111', 16, NULL),
    (1, 230000.00, 'E', '2026-11-11', NULL, 'CS02', 'OS26-00000018', '6060606060', NULL, NULL),
    (1, 1900000.00, 'E', '2026-09-15', '2026-09-17', 'CS05', 'OS26-00000019', '1313131313', 5.50, '{"sintomas": ["el embrague patina"], "hallazgos": "Disco de embrague al limite de desgaste"}'),
    (2, 85000.00, 'E', '2026-09-15', '2026-09-15', 'CS03', 'OS26-00000019', '1414141414', 1, NULL),
    (1, 750000.00, 'E', '2026-10-06', '2026-10-07', 'CS06', 'OS26-00000020', '1414141414', 4, NULL),
    (2, 220000.00, 'E', '2026-10-06', '2026-10-07', 'CS02', 'OS26-00000020', '1414141414', 2, NULL),
    (3, 150000.00, 'E', '2026-10-06', '2026-10-06', 'CS01', 'OS26-00000020', '1313131313', 1.50, NULL),
    (1, 1900000.00, 'E', '2026-10-19', '2026-10-21', 'CS05', 'OS26-00000021', '1313131313', 6, NULL),
    (1, 750000.00, 'E', '2026-11-04', NULL, 'CS06', 'OS26-00000022', '1414141414', NULL, NULL);


INSERT INTO PROVEEDORES (nit, correo, numero_contacto, representante, nombre) VALUES
    ('900123456', 'ventas@repuestos.com', '6015550000', 'Carlos Ruiz', 'Repuestos SAS'),
    ('900654321', 'contacto@frenosya.com', '6015551111', 'Marta Diaz', 'Frenos Ya LTDA'),
    ('900777888', 'ventas@motorpartes.com', '6015552222', 'Jose Ortiz', 'Motor Partes SAS');

INSERT INTO SUMINISTROS (precio_referencia, proveedor, repuesto) VALUES
    (20000.00, '900123456', 'R001'),
    (60000.00, '900123456', 'R005'),
    (25000.00, '900123456', 'R006'),
    (45000.00, '900654321', 'R002'),
    (23000.00, '900654321', 'R006'),
    (650000.00, '900777888', 'R003'),
    (520000.00, '900777888', 'R004'),
    (58000.00, '900777888', 'R005');

INSERT INTO COMPRAS (numero, fecha, sede, proveedor) VALUES
    ('C01', '2026-08-25', 'S01', '900123456'),
    ('C02', '2026-08-26', 'S02', '900654321'),
    ('C03', '2026-08-27', 'S01', '900654321'),
    ('C04', '2026-08-28', 'S01', '900777888'),
    ('C05', '2026-08-29', 'S02', '900777888'),
    ('C06', '2026-09-01', 'S03', '900777888'),
    ('C07', '2026-09-02', 'S03', '900654321'),
    ('C08', '2026-10-01', 'S01', '900123456'),
    ('C09', '2026-10-15', 'S02', '900123456');

SELECT setval('SQ_COMPRAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM COMPRAS), false);

-- Las compras historicas se cargan sin la regla de disponibilidad en otras sedes
ALTER TABLE DETALLE_COMPRAS DISABLE TRIGGER tg_3_DETALLE_COMPRAS_bi;
INSERT INTO DETALLE_COMPRAS (cantidad, precio_unidad, compra, repuesto) VALUES
    (30, 20000.00, 'C01', 'R001'),
    (10, 45000.00, 'C02', 'R002'),
    (10, 45000.00, 'C03', 'R002'),
    (3, 650000.00, 'C04', 'R003'),
    (3, 520000.00, 'C04', 'R004'),
    (10, 58000.00, 'C04', 'R005'),
    (3, 650000.00, 'C05', 'R003'),
    (8, 58000.00, 'C05', 'R005'),
    (3, 520000.00, 'C06', 'R004'),
    (6, 58000.00, 'C06', 'R005'),
    (6, 45000.00, 'C07', 'R002'),
    (4, 23000.00, 'C07', 'R006'),
    (10, 60000.00, 'C08', 'R005'),
    (5, 25000.00, 'C08', 'R006'),
    (4, 25000.00, 'C09', 'R006'),
    (10, 20000.00, 'C09', 'R001');
ALTER TABLE DETALLE_COMPRAS ENABLE TRIGGER tg_3_DETALLE_COMPRAS_bi;

-- Los traslados entran pendientes (valor por omision de estado) y luego se reciben con su fecha de recibido
INSERT INTO TRASLADOS (numero, cantidad, fecha_solicitud, detalle, sede_llega, sede_sale, repuesto) VALUES
    ('TR00000001', 5, '2026-09-03', 'Reposicion de filtros', 'S02', 'S01', 'R001'),
    ('TR00000002', 2, '2026-10-25', 'Pastillas para la Sede Norte', 'S01', 'S02', 'R002'),
    ('TR00000003', 3, '2026-10-01', 'Filtros para la nueva sede', 'S03', 'S01', 'R001'),
    ('TR00000004', 3, '2026-10-10', 'Aceite para la nueva sede', 'S03', 'S01', 'R005'),
    ('TR00000005', 1, '2026-10-25', NULL, 'S02', 'S03', 'R004');

UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-09-04' WHERE numero = 'TR00000001';
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-10-27' WHERE numero = 'TR00000002';
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-10-02' WHERE numero = 'TR00000003';
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-10-11' WHERE numero = 'TR00000004';
UPDATE TRASLADOS SET estado = 'R', fecha_recibido = '2026-10-26' WHERE numero = 'TR00000005';

-- Los consumos van despues de las compras y los traslados, con los detalles aun en proceso (NULL: precio de venta)
INSERT INTO CONSUMOS (cantidad, fecha_uso, precio_unidad, repuesto, servicio, item) VALUES
    (1, '2026-11-03', NULL, 'R001', 'OS26-00000001', 1),
    (2, '2026-09-14', NULL, 'R002', 'OS26-00000002', 1),
    (2, '2026-10-05', 62000.00, 'R002', 'OS26-00000003', 1),
    (1, '2026-09-04', NULL, 'R003', 'OS26-00000005', 1),
    (2, '2026-09-04', NULL, 'R005', 'OS26-00000005', 2),
    (1, '2026-09-23', NULL, 'R004', 'OS26-00000006', 1),
    (1, '2026-09-22', NULL, 'R001', 'OS26-00000006', 2),
    (1, '2026-09-22', NULL, 'R005', 'OS26-00000006', 2),
    (1, '2026-10-03', NULL, 'R003', 'OS26-00000007', 1),
    (2, '2026-10-03', NULL, 'R002', 'OS26-00000007', 2),
    (1, '2026-10-03', NULL, 'R006', 'OS26-00000007', 2),
    (2, '2026-10-14', NULL, 'R005', 'OS26-00000008', 1),
    (1, '2026-10-14', NULL, 'R001', 'OS26-00000008', 2),
    (1, '2026-10-21', NULL, 'R003', 'OS26-00000009', 1),
    (1, '2026-10-28', NULL, 'R004', 'OS26-00000010', 1),
    (2, '2026-11-05', NULL, 'R002', 'OS26-00000011', 1),
    (2, '2026-11-06', NULL, 'R005', 'OS26-00000011', 2),
    (1, '2026-09-09', 790000.00, 'R003', 'OS26-00000013', 1),
    (2, '2026-09-08', 62000.00, 'R002', 'OS26-00000013', 2),
    (2, '2026-09-25', 76000.00, 'R005', 'OS26-00000014', 1),
    (1, '2026-09-25', 26000.00, 'R001', 'OS26-00000014', 2),
    (1, '2026-10-10', 790000.00, 'R003', 'OS26-00000015', 1),
    (2, '2026-10-10', 76000.00, 'R005', 'OS26-00000015', 1),
    (2, '2026-10-22', 62000.00, 'R002', 'OS26-00000016', 1),
    (1, '2026-10-22', 33000.00, 'R006', 'OS26-00000016', 1),
    (1, '2026-10-29', 790000.00, 'R003', 'OS26-00000017', 1),
    (1, '2026-09-16', 630000.00, 'R004', 'OS26-00000019', 1),
    (2, '2026-10-06', 74000.00, 'R005', 'OS26-00000020', 1),
    (2, '2026-10-07', 61000.00, 'R002', 'OS26-00000020', 2),
    (1, '2026-10-06', 24000.00, 'R001', 'OS26-00000020', 3),
    (1, '2026-10-20', 630000.00, 'R004', 'OS26-00000021', 1);

-- Los detalles se finalizan despues de sus consumos sus garantias se cargan abajo
ALTER TABLE DETALLE_ORDENES DISABLE TRIGGER tg_1_DETALLE_ORDENES_au;
UPDATE DETALLE_ORDENES SET estado = 'F' WHERE fecha_fin IS NOT NULL;
ALTER TABLE DETALLE_ORDENES ENABLE TRIGGER tg_1_DETALLE_ORDENES_au;

-- Las ordenes se cierran despues de tener sus detalles (para saltar las restricciones)
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-15' WHERE numero = 'OS26-00000002';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-06' WHERE numero = 'OS26-00000003';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-08' WHERE numero = 'OS26-00000005';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-24' WHERE numero = 'OS26-00000006';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-07' WHERE numero = 'OS26-00000007';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-14' WHERE numero = 'OS26-00000008';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-24' WHERE numero = 'OS26-00000009';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-29' WHERE numero = 'OS26-00000010';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-11-06' WHERE numero = 'OS26-00000011';
UPDATE SERVICIOS SET estado = 'C', fecha_fin = '2026-11-10' WHERE numero = 'OS26-00000012';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-12' WHERE numero = 'OS26-00000013';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-25' WHERE numero = 'OS26-00000014';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-15' WHERE numero = 'OS26-00000015';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-23' WHERE numero = 'OS26-00000016';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-31' WHERE numero = 'OS26-00000017';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-09-17' WHERE numero = 'OS26-00000019';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-07' WHERE numero = 'OS26-00000020';
UPDATE SERVICIOS SET estado = 'F', fecha_fin = '2026-10-21' WHERE numero = 'OS26-00000021';

-- Repuestos que requiere cada servicio del catalogo (despues de cerrar las ordenes historicas)
INSERT INTO REQUERIMIENTOS (cantidad, catalogo_servicio, repuesto) VALUES
    (1, 'CS01', 'R001'),
    (1, 'CS01', 'R005'),
    (1, 'CS02', 'R002'),
    (1, 'CS02', 'R006'),
    (1, 'CS04', 'R003'),
    (2, 'CS04', 'R005'),
    (1, 'CS05', 'R004'),
    (1, 'CS06', 'R001'),
    (2, 'CS06', 'R005'),
    (1, 'CS06', 'R006');

INSERT INTO GARANTIAS (numero, fecha_inicio, fecha_fin, condiciones, estado, servicio, item, km_inicio) VALUES
    ('G01', '2026-09-15', '2027-03-15', '{"descripcion": "Cubre desgaste prematuro de pastillas durante 6 meses", "cobertura": {"meses": 6, "km": null}, "piezas": ["R002"], "exclusiones": ["discos rayados", "uso en competencia"]}', 'V', 'OS26-00000002', 1, 82000),
    ('G02', '2026-10-06', '2027-01-06', '{"descripcion": "Cubre ruidos en el sistema de frenos durante 3 meses", "cobertura": {"meses": 3, "km": null}, "piezas": ["R002"], "exclusiones": ["discos rayados", "uso en competencia"]}', 'V', 'OS26-00000003', 1, 15000),
    ('G03', '2026-09-08', '2027-09-08', '{"descripcion": "Cubre fallas del ajuste de motor durante 12 meses o 20000 km", "cobertura": {"meses": 12, "km": 20000}, "piezas": ["R003"], "exclusiones": ["sobrecalentamiento por falta de refrigerante", "combustible adulterado"]}', 'V', 'OS26-00000005', 1, 98000),
    ('G05', '2026-09-24', '2027-03-24', '{"descripcion": "Cubre el kit de embrague instalado durante 6 meses", "cobertura": {"meses": 6, "km": null}, "piezas": ["R004"], "exclusiones": ["mal uso del embrague"]}', 'R', 'OS26-00000006', 1, 37000),
    ('G06', '2026-09-12', '2027-09-12', '{"descripcion": "Cubre fallas del ajuste de motor durante 12 meses", "cobertura": {"meses": 12, "km": null}, "piezas": ["R003"], "exclusiones": ["sobrecalentamiento por falta de refrigerante", "combustible adulterado"]}', 'V', 'OS26-00000013', 1, 15000),
    ('G07', '2026-09-25', '2026-10-25', '{"descripcion": "Cubre fugas del filtro de aceite durante 1 mes", "cobertura": {"meses": 1, "km": null}, "piezas": ["R001"], "exclusiones": ["aceite distinto al recomendado"]}', 'X', 'OS26-00000014', 2, 54000),
    ('G08', '2026-09-17', '2027-03-17', '{"descripcion": "Cubre el kit de embrague instalado durante 6 meses", "cobertura": {"meses": 6, "km": null}, "piezas": ["R004"], "exclusiones": ["mal uso del embrague"]}', 'A', 'OS26-00000019', 1, 76000);
SELECT setval('SQ_GARANTIAS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM GARANTIAS), false);

-- Un traslado que sigue pendiente y uno que se cancelo
INSERT INTO TRASLADOS (numero, cantidad, fecha_solicitud, detalle, sede_llega, sede_sale, repuesto) VALUES
    ('TR00000006', 4, '2026-11-25', 'Filtros para ordenes de la Sede Sur', 'S02', 'S01', 'R001'),
    ('TR00000007', 2, '2026-11-15', 'Aceite para la Sede Centro', 'S03', 'S02', 'R005');

UPDATE TRASLADOS SET estado = 'C' WHERE numero = 'TR00000007';

SELECT setval('SQ_TRASLADOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 3)::INTEGER), 0) + 1 FROM TRASLADOS), false);

INSERT INTO MOVIMIENTOS (numero, fecha, valor, descripcion, estado) VALUES
    ('M01', '2026-09-15', 340000.00, 'Cobro orden de servicio DEF456', 'P'),
    ('M02', '2026-09-01', 600000.00, 'Pago compra C01', 'P'),
    ('M03', '2026-10-06', 354000.00, 'Cobro orden de servicio GHI789', 'P'),
    ('M04', '2026-09-02', 450000.00, 'Pago compra C02', 'P'),
    ('M05', '2026-09-02', 450000.00, 'Pago compra C03', 'P'),
    ('M06', '2026-09-05', 4090000.00, 'Pago compra C04', 'P'),
    ('M07', '2026-09-06', 2414000.00, 'Pago compra C05', 'P'),
    ('M08', '2026-09-07', 1908000.00, 'Pago compra C06', 'P'),
    ('M09', '2026-09-08', 5480000.00, 'Cobro orden de servicio JKL321', 'P'),
    ('M10', '2026-09-08', 362000.00, 'Pago compra C07', 'P'),
    ('M11', '2026-09-12', 4744000.00, 'Cobro orden de servicio GHI789', 'P'),
    ('M12', '2026-09-17', 2615000.00, 'Cobro orden de servicio VWX135', 'P'),
    ('M13', '2026-09-24', 2850000.00, 'Cobro orden de servicio MNO654', 'P'),
    ('M14', '2026-09-25', 1053000.00, 'Cobro orden de servicio YZA864', 'P'),
    ('M15', '2026-10-03', 725000.00, 'Pago compra C08', 'P'),
    ('M16', '2026-10-07', 4952000.00, 'Cobro orden de servicio PQR987', 'P'),
    ('M17', '2026-10-07', 1414000.00, 'Cobro orden de servicio BCD579', 'P'),
    ('M18', '2026-10-14', 1085000.00, 'Cobro orden de servicio BCD579', 'P'),
    ('M19', '2026-10-15', 4542000.00, 'Cobro orden de servicio JKL321', 'P'),
    ('M20', '2026-10-21', 2530000.00, 'Cobro orden de servicio EFG102', 'X'),
    ('M21', '2026-10-23', 1107000.00, 'Cobro orden de servicio STU246', 'P'),
    ('M22', '2026-10-24', 4580000.00, 'Cobro orden de servicio STU246', 'P'),
    ('M23', '2026-10-29', 2590000.00, 'Cobro orden de servicio EFG102', 'P'),
    ('M24', '2026-10-31', 4390000.00, 'Cobro orden de servicio MNO654', 'P'),
    ('M25', '2026-11-06', 1240000.00, 'Cobro orden de servicio VWX135', 'P');

SELECT setval('SQ_MOVIMIENTOS_numero',
                (SELECT COALESCE(MAX(SUBSTRING(numero FROM 2)::INTEGER), 0) + 1 FROM MOVIMIENTOS), false);
INSERT INTO COBROS (movimiento, medio_pago, fecha_expedido, orden) VALUES
    ('M01', 'T', '2026-09-15', 'OS26-00000002'),
    ('M03', 'E', '2026-10-06', 'OS26-00000003'),
    ('M09', 'T', '2026-09-08', 'OS26-00000005'),
    ('M11', 'E', '2026-09-12', 'OS26-00000013'),
    ('M12', 'B', '2026-09-17', 'OS26-00000019'),
    ('M13', 'T', '2026-09-24', 'OS26-00000006'),
    ('M14', 'C', '2026-09-25', 'OS26-00000014'),
    ('M16', 'E', '2026-10-07', 'OS26-00000007'),
    ('M17', 'B', '2026-10-07', 'OS26-00000020'),
    ('M18', 'T', '2026-10-14', 'OS26-00000008'),
    ('M19', 'T', '2026-10-15', 'OS26-00000015'),
    ('M20', 'E', '2026-10-21', 'OS26-00000021'),
    ('M21', 'B', '2026-10-23', 'OS26-00000016'),
    ('M22', 'T', '2026-10-24', 'OS26-00000009'),
    ('M23', 'C', '2026-10-29', 'OS26-00000010'),
    ('M24', 'E', '2026-10-31', 'OS26-00000017'),
    ('M25', 'B', '2026-11-06', 'OS26-00000011');

INSERT INTO PAGOS (movimiento, fecha_pago, compra) VALUES
    ('M02', '2026-09-01', 'C01'),
    ('M04', '2026-09-02', 'C02'),
    ('M05', '2026-09-02', 'C03'),
    ('M06', '2026-09-05', 'C04'),
    ('M07', '2026-09-06', 'C05'),
    ('M08', '2026-09-07', 'C06'),
    ('M10', '2026-09-08', 'C07'),
    ('M15', '2026-10-03', 'C08');


--PoblarNoOK
/*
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
*/

--XPoblar
/*
TRUNCATE TABLE REQUERIMIENTOS, PAGOS, COBROS, MOVIMIENTOS, DETALLE_COMPRAS, COMPRAS, SUMINISTROS, PROVEEDORES,
                CONSUMOS, TRASLADOS, REPUESTOS, GARANTIAS, DETALLE_ORDENES, SERVICIOS,
                OFERTAS_SERVICIOS, CATALOGO_SERVICIOS, TECNICOS, EMPLEADOS, SEDES,
                AUTOMOVILES, VEHICULOS, CLIENTES, PERSONAS
    RESTART IDENTITY;
*/


--TuplasOK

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


--TuplasNoOK
/*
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
*/


--AccionesOK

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


--DisparadoresOK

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


--DisparadoresNoOK
/*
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
*/

-- Consultas

-- Consultas gerenciales
    -- Ganancia por sede en un mes
SELECT  g.sede,
        g.nombre,
        g.totalCobrado,
        g.totalCompras,
        g.totalSalarios,
        g.ganancia
FROM GANANCIAS_SEDES g
WHERE g.mes = '2026-09'
ORDER BY g.ganancia DESC;

    -- Valor generado por los tecnicos de una sede en un mes
SELECT  vt.nombre,
        vt.apellido,
        vt.sede,
        vt.trabajosFinalizados,
        vt.valorGenerado,
        vt.horasTrabajadas,
        vt.horasEstimadas,
        vt.diferencia
FROM VALORES_TECNICOS vt
WHERE vt.sede = 'S01' AND vt.mes = '2026-09'
ORDER BY vt.valorGenerado DESC;

    -- Clientes que mas han gastado en el negocio
SELECT  cc.cedula,
        cc.nombre,
        cc.apellido,
        COUNT(DISTINCT cc.placa) AS numeroVehiculos,
        COUNT(DISTINCT cc.orden) AS numeroOrdenes,
        SUM(cc.valor) AS totalCobrado
FROM COBROS_CLIENTES cc
WHERE cc.fecha BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY cc.cedula, cc.nombre, cc.apellido
ORDER BY totalCobrado DESC;

    -- Repuestos por agotarse en una sede
SELECT  ra.serie,
        ra.nombre,
        ra.cantidadDisponible,
        ra.cantidadUsada,
        ra.consumoMensualPromedio
FROM REPUESTOS_POR_AGOTARSE ra
JOIN EMPLEADOS e ON e.sede = ra.sede
WHERE e.persona = '3030303030' AND e.cargo = 'G'
ORDER BY ra.cantidadDisponible ASC;

    -- Sintomas mas reportados por servicio del catalogo (dentro del JSON del diagnostico)
    -- jsonb_array_elements_text abre el arreglo: una fila por cada sintoma
SELECT  cs.nombre AS servicio,
        s.sintoma,
        COUNT(*) AS vecesReportado
FROM DETALLE_ORDENES d
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
CROSS JOIN LATERAL jsonb_array_elements_text(d.diagnostico -> 'sintomas') AS s(sintoma)
WHERE d.diagnostico IS NOT NULL
GROUP BY cs.nombre, s.sintoma
ORDER BY cs.nombre ASC, vecesReportado DESC;

    -- Diagnosticos de cada tecnico por mes
    -- Aqui NO se abre el arreglo (repetiria filas y dañaria los promedios): se cuenta con jsonb_array_length
SELECT  TO_CHAR(d.fecha_fin, 'YYYY-MM') AS mes,
        p.nombre,
        p.apellido,
        COUNT(*) AS diagnosticos,
        ROUND(AVG(jsonb_array_length(d.diagnostico -> 'sintomas')), 2) AS sintomasPromedio,
        SUM(COALESCE(jsonb_array_length(d.diagnostico -> 'recomendaciones'), 0)) AS recomendaciones,
        ROUND(AVG(d.fecha_fin - d.fecha_inicio), 2) AS diasPromedio
FROM DETALLE_ORDENES d
JOIN PERSONAS p ON p.cedula = d.tecnico
WHERE d.diagnostico IS NOT NULL AND d.estado = 'F'
GROUP BY TO_CHAR(d.fecha_fin, 'YYYY-MM'), p.nombre, p.apellido
ORDER BY mes ASC, diagnosticos DESC;



-- Consultas operativas
    -- Servicios en proceso
SELECT  s.numero,
        s.vehiculo AS placa,
        p.nombre,
        p.apellido,
        s.fecha_inicio
FROM SERVICIOS s
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN PERSONAS p ON p.cedula = v.cliente
JOIN EMPLEADOS e ON e.sede = s.sede
WHERE s.estado = 'E' AND e.cargo = 'G' AND e.persona = '3030303030'
ORDER BY s.fecha_inicio ASC;

    -- Saber que servivios presta una sede
SELECT  cs.codigo,
        cs.nombre,
        COALESCE(p.precio_local, cs.precio_base) AS precio,
        cs.tiempo_medio
FROM EMPLEADOS e
JOIN OFERTAS_SERVICIOS p ON p.sede = e.sede
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = p.catalogo_servicio
WHERE e.persona = '3030303030' AND e.cargo = 'G' AND p.habilitado = TRUE
ORDER BY cs.nombre;

    -- Consultar cantidad de un repuesto
SELECT  r.serie,
        r.nombre,
        se.numero AS sede,
        se.nombre AS nombreSede,
        i.cantidad
FROM INVENTARIO i
JOIN REPUESTOS r ON r.serie = i.repuesto
JOIN SEDES se ON se.numero = i.sede
WHERE r.nombre = 'Filtro de aceite'
ORDER BY i.cantidad ASC;

    -- Historial de servicios del técnico
SELECT  s.numero,
        d.fecha_fin AS fechaCierre,
        s.vehiculo AS placa,
        cs.nombre AS servicio,
        d.estado
FROM DETALLE_ORDENES d
JOIN SERVICIOS s ON s.numero = d.servicio
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE d.tecnico = '2020202020' AND d.fecha_fin BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'
ORDER BY d.fecha_fin DESC;

    -- Procedimientos previos de un vehiculo
SELECT  d.fecha_inicio AS fecha,
        s.sede,
        s.numero AS numeroOrden,
        cs.nombre AS servicio,
        r.nombre AS repuestoUsado
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
LEFT JOIN CONSUMOS co ON co.servicio = d.servicio AND co.item = d.item
LEFT JOIN REPUESTOS r ON r.serie = co.repuesto
WHERE s.vehiculo = 'DEF456'
ORDER BY d.fecha_inicio DESC;

    -- Tecnicos sin servicio asignado
SELECT  p.cedula AS cedulaTecnico,
        p.nombre AS nombreTecnico,
        p.apellido AS apellidoTecnico,
        t.especialidad AS especialidadTecnico,
        p.telefono AS telefonoTecnico
FROM TECNICOS t
JOIN EMPLEADOS e ON t.empleado = e.persona
JOIN PERSONAS p ON e.persona = p.cedula
WHERE e.sede = (SELECT g.sede FROM EMPLEADOS g WHERE g.persona = '3030303030' AND g.cargo = 'G')
    AND NOT EXISTS (
        SELECT 1
        FROM DETALLE_ORDENES det
        WHERE det.tecnico = t.empleado AND det.estado = 'E'
    )
ORDER BY  t.especialidad ASC, p.nombre ASC;

    -- La información de contacto de los gerentes
SELECT  s.numero AS numeroSede,
        s.nombre AS nombreSede,
        p.nombre AS nombreGerente,
        p.apellido AS apellidoGerente,
        p.correo AS correoGerente,
        p.telefono AS telefonoGerente
FROM SEDES s
JOIN EMPLEADOS e ON e.sede = s.numero
JOIN PERSONAS p ON p.cedula = e.persona
WHERE e.cargo = 'G'
    AND e.sede <> (SELECT g.sede FROM EMPLEADOS g WHERE g.persona = '3030303030' AND g.cargo = 'G')
ORDER BY s.nombre ASC;

    -- Consultar estado de un servicio
SELECT  s.numero AS numeroOrden,
        s.sede AS sede,
        det.fecha_inicio AS fechaInicio,
        cat.nombre AS servicioRealizado,
        det.estado AS estadoServicio
FROM SERVICIOS s
JOIN VEHICULOS v ON v.placa = s.vehiculo
JOIN DETALLE_ORDENES det ON det.servicio = s.numero
JOIN CATALOGO_SERVICIOS cat ON cat.codigo = det.catalogo_servicio
WHERE v.cliente = '1010101010' AND v.placa = 'ABC123' AND s.estado = 'E'
ORDER BY det.fecha_inicio ASC;

    -- Consultar las garantias vigentes
SELECT  g.numero,
        v.placa,
        cat.nombre,
        g.fecha_inicio,
        g.fecha_fin,
        g.condiciones
FROM GARANTIAS g, VEHICULOS v, CATALOGO_SERVICIOS cat, DETALLE_ORDENES det, SERVICIOS s
WHERE g.servicio = det.servicio
    AND g.item = det.item
    AND v.placa = s.vehiculo
    AND det.catalogo_servicio = cat.codigo
    AND det.servicio = s.numero
    AND v.cliente = '1010101010'
    AND g.estado = 'V'
ORDER BY g.fecha_inicio DESC;

    -- Historial de diagnosticos de un vehiculo, devuelto como JSON (jsonb_build_object + jsonb_agg)
SELECT  s.numero,
        s.fecha_inicio,
        jsonb_agg(jsonb_build_object('item', d.item,
                                    'servicio', cs.nombre,
                                    'hallazgos', d.diagnostico ->> 'hallazgos',
                                    'sintomas', d.diagnostico -> 'sintomas')
                ORDER BY d.item) AS diagnosticos
FROM SERVICIOS s
JOIN DETALLE_ORDENES d ON d.servicio = s.numero
JOIN CATALOGO_SERVICIOS cs ON cs.codigo = d.catalogo_servicio
WHERE s.vehiculo = 'GHI789' AND d.diagnostico IS NOT NULL
GROUP BY s.numero, s.fecha_inicio
ORDER BY s.fecha_inicio ASC;

    -- Detalles cuyo diagnostico reporta un sintoma dado (contencion @>)
SELECT  d.servicio,
        d.item,
        d.diagnostico ->> 'hallazgos' AS hallazgos
FROM DETALLE_ORDENES d
WHERE d.diagnostico @> '{"sintomas": ["perdida de potencia"]}'
ORDER BY d.servicio, d.item;







--Componentes
CREATE SCHEMA SV_SERVICIOS;

CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad(empleado VARCHAR, vehiculo VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_empleado VARCHAR;
    new_servicio VARCHAR;
BEGIN
    SELECT e.sede INTO sede_empleado
    FROM EMPLEADOS e
    WHERE e.persona = ad.empleado;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La persona no es empleado de ninguna sede';
    END IF;

    INSERT INTO SERVICIOS(vehiculo, sede)
    VALUES(ad.vehiculo, sede_empleado)
    RETURNING numero INTO new_servicio;
    RETURN new_servicio;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up(empleado VARCHAR, numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up.numero
                        AND e.persona = up.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    UPDATE SERVICIOS s
    SET estado = up.estado
    WHERE s.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_detalle(empleado VARCHAR, servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    new_item INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = ad_detalle.servicio
                        AND e.persona = ad_detalle.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(MAX(d.item), 0) + 1 INTO new_item
    FROM DETALLE_ORDENES d
    WHERE d.servicio = ad_detalle.servicio;

    INSERT INTO DETALLE_ORDENES(item, estado, fecha_inicio, catalogo_servicio, servicio, tecnico)
    VALUES(new_item, 'E', CURRENT_DATE, ad_detalle.catalogo_servicio, ad_detalle.servicio, ad_detalle.tecnico);
    RETURN new_item;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_detalle(tecnico VARCHAR, servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET estado = COALESCE(up_detalle.estado, d.estado),
        horas_trabajadas = COALESCE(up_detalle.horas_trabajadas, d.horas_trabajadas),
        fecha_fin = CASE WHEN up_detalle.estado = 'F' THEN CURRENT_DATE ELSE d.fecha_fin END
    WHERE d.servicio = up_detalle.servicio
        AND d.item = up_detalle.item
        AND d.tecnico = up_detalle.tecnico;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o no esta asignado al tecnico';
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_diagnostico(tecnico VARCHAR, servicio VARCHAR, item INTEGER, diagnostico JSONB)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET diagnostico = up_diagnostico.diagnostico
    WHERE d.servicio = up_diagnostico.servicio
        AND d.item = up_diagnostico.item
        AND d.tecnico = up_diagnostico.tecnico;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o no esta asignado al tecnico';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Agrega una recomendacion al diagnostico sin reescribir el JSON:
--jsonb_set reemplaza la llave recomendaciones por el arreglo actual (o [] si no hay) || la nueva.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_recomendacion(tecnico VARCHAR, servicio VARCHAR, item INTEGER, recomendacion VARCHAR)
RETURNS VOID AS $$
BEGIN
    UPDATE DETALLE_ORDENES d
    SET diagnostico = jsonb_set(d.diagnostico, '{recomendaciones}',
            COALESCE(d.diagnostico -> 'recomendaciones', '[]'::jsonb)
            || to_jsonb(ad_recomendacion.recomendacion))
    WHERE d.servicio = ad_recomendacion.servicio
        AND d.item = ad_recomendacion.item
        AND d.tecnico = ad_recomendacion.tecnico
        AND d.diagnostico IS NOT NULL;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe, no esta asignado al tecnico o no tiene diagnostico';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Lo registra el tecnico del detalle o el gerente de la sede; solo el gerente indica el precio.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.ad_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
DECLARE
    es_gerente BOOLEAN;
BEGIN
    SELECT e.cargo = 'G' INTO es_gerente
    FROM DETALLE_ORDENES d
    JOIN SERVICIOS s ON s.numero = d.servicio
    JOIN EMPLEADOS e ON e.persona = ad_consumo.empleado
    WHERE d.servicio = ad_consumo.servicio
        AND d.item = ad_consumo.item
        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona);

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    IF NOT es_gerente AND ad_consumo.precio_unidad IS NOT NULL THEN
        RAISE EXCEPTION 'Solo el gerente de la sede puede indicar el precio del repuesto';
    END IF;

    INSERT INTO CONSUMOS(cantidad, precio_unidad, repuesto, servicio, item)
    VALUES(ad_consumo.cantidad, ad_consumo.precio_unidad, ad_consumo.repuesto, ad_consumo.servicio, ad_consumo.item);
END;
$$ LANGUAGE plpgsql;


--Corrige la cantidad de un repuesto consumido. Lo hace el tecnico asignado al detalle o el gerente de la sede.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d
                    JOIN SERVICIOS s ON s.numero = d.servicio
                    JOIN EMPLEADOS e ON e.persona = up_consumo.empleado
                    WHERE d.servicio = up_consumo.servicio
                        AND d.item = up_consumo.item
                        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona)) THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    UPDATE CONSUMOS co
    SET cantidad = up_consumo.cantidad
    WHERE co.servicio = up_consumo.servicio
        AND co.item = up_consumo.item
        AND co.repuesto = up_consumo.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El repuesto no esta registrado como consumo del detalle';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Quita un repuesto que no se uso. Lo hace el tecnico del detalle o el gerente de la sede.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.de_consumo(empleado VARCHAR, servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d
                    JOIN SERVICIOS s ON s.numero = d.servicio
                    JOIN EMPLEADOS e ON e.persona = de_consumo.empleado
                    WHERE d.servicio = de_consumo.servicio
                        AND d.item = de_consumo.item
                        AND ((e.cargo = 'G' AND e.sede = s.sede) OR d.tecnico = e.persona)) THEN
        RAISE EXCEPTION 'El detalle no existe o el empleado no es su tecnico ni el gerente de la sede';
    END IF;

    DELETE FROM CONSUMOS co
    WHERE co.servicio = de_consumo.servicio
        AND co.item = de_consumo.item
        AND co.repuesto = de_consumo.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El repuesto no esta registrado como consumo del detalle';
    END IF;
END;
$$ LANGUAGE plpgsql;


--Los servicios no se eliminan
CREATE OR REPLACE FUNCTION SV_SERVICIOS.de(empleado VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los servicios';
END;
$$ LANGUAGE plpgsql;


/* Valor total de un servicio (atributo derivado /valorTotal):
la suma de los valores cobrados en sus detalles mas la suma de (cantidad x precio por unidad)
de los repuestos consumidos en ellos. No se cuentan los detalles cancelados. */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_valorTotal(empleado VARCHAR, numero VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total_detalles NUMERIC;
    total_repuestos NUMERIC;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = co_valorTotal.numero
                        AND e.persona = co_valorTotal.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(SUM(d.valor_cobrado), 0) INTO total_detalles
    FROM DETALLE_ORDENES d
    WHERE d.servicio = co_valorTotal.numero AND d.estado <> 'C';

    SELECT COALESCE(SUM(co.cantidad * co.precio_unidad), 0) INTO total_repuestos
    FROM CONSUMOS co
    JOIN DETALLE_ORDENES d ON d.servicio = co.servicio AND d.item = co.item
    WHERE co.servicio = co_valorTotal.numero AND d.estado <> 'C';

    RETURN total_detalles + total_repuestos;
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber que ordenes de servicio de mi sede se encuentran en proceso
PARA PODER mantener un control oportuno de los trabajos que estan siendo realizados
-
Detalle
C: Numero de orden, placa, nombre y apellido del cliente y fecha de inicio.
F: Ordenes en estado E de la sede del empleado que consulta.
O: De la mas antigua a la mas reciente.
 */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_enProceso(empleado VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_enProceso';
BEGIN
    OPEN cur FOR
        SELECT  s.numero,
                s.vehiculo AS placa,
                p.nombre,
                p.apellido,
                s.fecha_inicio
        FROM SERVICIOS s
        JOIN VEHICULOS v ON v.placa = s.vehiculo
        JOIN PERSONAS p ON p.cedula = v.cliente
        JOIN EMPLEADOS e ON e.sede = s.sede
        WHERE s.estado = 'E' AND e.persona = co_enProceso.empleado
        ORDER BY s.fecha_inicio ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber como va la reparacion del vehiculo de un cliente
PARA PODER informarle al cliente el avance de su servicio
-
Detalle
C: Numero de orden, sede, fecha de inicio, servicio del catalogo y estado de cada detalle.
F: Placa del vehiculo y ordenes en estado E.
O: Por fecha de inicio.
 */
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_estado(placa VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_estado';
BEGIN
    OPEN cur FOR
        SELECT  s.numero AS numeroOrden,
                s.sede AS sede,
                det.fecha_inicio AS fechaInicio,
                cat.nombre AS servicioRealizado,
                det.estado AS estadoServicio
        FROM SERVICIOS s
        JOIN DETALLE_ORDENES det ON det.servicio = s.numero
        JOIN CATALOGO_SERVICIOS cat ON cat.codigo = det.catalogo_servicio
        WHERE s.vehiculo = co_estado.placa AND s.estado = 'E'
        ORDER BY det.fecha_inicio ASC, det.item ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


/* 
Cierra la orden completa 
Todos sus detalles deben estar finalizados o cancelados
registra el cobro pendiente por el valor total y finaliza la orden.
Devuelve el numero del movimiento de caja. 
*/
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_cierre(empleado VARCHAR, numero VARCHAR, medio_pago VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    placa VARCHAR;
    total NUMERIC;
    nuevo_movimiento VARCHAR;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up_cierre.numero AND e.persona = up_cierre.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    IF (SELECT s.estado FROM SERVICIOS s WHERE s.numero = up_cierre.numero) <> 'E' THEN
        RAISE EXCEPTION 'Solo se pueden cerrar las ordenes en proceso';
    END IF;

    IF EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'E') THEN
        RAISE EXCEPTION 'No se puede cerrar la orden: tiene detalles en proceso (items: %)',
            (SELECT string_agg(d.item::TEXT, ', ' ORDER BY d.item)
            FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'E');
    END IF;

    IF NOT EXISTS (SELECT 1 FROM DETALLE_ORDENES d WHERE d.servicio = up_cierre.numero AND d.estado = 'F') THEN
        RAISE EXCEPTION 'No se puede cerrar una orden con detalles que no estan finalizados';
    END IF;

    total := SV_SERVICIOS.co_valorTotal(up_cierre.empleado, up_cierre.numero);
    SELECT s.vehiculo INTO placa FROM SERVICIOS s WHERE s.numero = up_cierre.numero;

    INSERT INTO MOVIMIENTOS (valor, descripcion, estado)
    VALUES (total, 'Cobro orden de servicio ' || placa, 'X')
    RETURNING MOVIMIENTOS.numero INTO nuevo_movimiento;

    INSERT INTO COBROS (movimiento, medio_pago, fecha_expedido, orden)
    VALUES (nuevo_movimiento, up_cierre.medio_pago, CURRENT_DATE, up_cierre.numero);

    UPDATE SERVICIOS s SET estado = 'F' WHERE s.numero = up_cierre.numero;

    RETURN nuevo_movimiento;
END;
$$ LANGUAGE plpgsql;

-- Registra el pago del cobro de una orden.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_cobro(empleado VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SERVICIOS s
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE s.numero = up_cobro.numero AND e.persona = up_cobro.empleado) THEN
        RAISE EXCEPTION 'El servicio no existe o no pertenece a la sede del empleado';
    END IF;

    UPDATE MOVIMIENTOS m
    SET estado = 'P', fecha = CURRENT_DATE
    FROM COBROS c
    WHERE c.movimiento = m.numero AND c.orden = up_cobro.numero AND m.estado = 'X';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La orden no tiene un cobro pendiente';
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Garantias vigentes de un vehiculo.
CREATE OR REPLACE FUNCTION SV_SERVICIOS.co_garantias(placa VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_garantias';
BEGIN
    OPEN cur FOR
        SELECT  cg.garantia, cg.orden, cg.servicio_cubierto, cg.descripcion, cg.hasta,
                cg.cobertura_km, cg.mk_maximo, cg.km_actual, cg.piezas_cubiertas, cg.exclusiones, cg.cubre_hoy
        FROM COBERTURA_GARANTIAS cg
        WHERE cg.placa = co_garantias.placa
        ORDER BY cg.hasta ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;

-- Reclamo o anulacion 
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_garantia(empleado VARCHAR, garantia VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF up_garantia.estado NOT IN ('R', 'A') THEN
        RAISE EXCEPTION 'Una garantia solo se puede reclamar (R) o anular (A)';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM GARANTIAS g
                    JOIN SERVICIOS s ON s.numero = g.servicio
                    JOIN EMPLEADOS e ON e.sede = s.sede
                    WHERE g.numero = up_garantia.garantia AND e.persona = up_garantia.empleado) THEN
        RAISE EXCEPTION 'La garantia no existe o no pertenece a la sede del empleado';
    END IF;

    IF up_garantia.estado = 'R' AND NOT EXISTS (SELECT 1 FROM COBERTURA_GARANTIAS cg
                                                WHERE cg.garantia = up_garantia.garantia AND cg.cubre_hoy) THEN
        RAISE EXCEPTION 'La garantia no cubre hoy (vencida por tiempo o por kilometraje)';
    END IF;

    UPDATE GARANTIAS g SET estado = up_garantia.estado WHERE g.numero = up_garantia.garantia;
END;
$$ LANGUAGE plpgsql;

-- Marca como vencidas las garantias cuya fecha fin ya paso.
--Retorna la cantidad que se anulo
CREATE OR REPLACE FUNCTION SV_SERVICIOS.up_vencidas()
RETURNS INTEGER AS $$
DECLARE
    garantias_anuladas INTEGER;
BEGIN
    UPDATE GARANTIAS g SET estado = 'X' WHERE g.estado = 'V' AND g.fecha_fin < CURRENT_DATE;
    GET DIAGNOSTICS garantias_anuladas = ROW_COUNT;
    RETURN garantias_anuladas;
END;
$$ LANGUAGE plpgsql;




CREATE SCHEMA SV_COMPRAS;

CREATE OR REPLACE FUNCTION SV_COMPRAS.ad(gerente VARCHAR, proveedor VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_gerente VARCHAR;
    new_compra VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = ad.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    INSERT INTO COMPRAS(sede, proveedor)
    VALUES(sede_gerente, ad.proveedor)
    RETURNING numero INTO new_compra;
    RETURN new_compra;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.up(gerente VARCHAR, numero VARCHAR, proveedor VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = up.numero
                        AND e.persona = up.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    UPDATE COMPRAS c
    SET proveedor = COALESCE(up.proveedor, c.proveedor)
    WHERE c.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.de(gerente VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = de.numero
                        AND e.persona = de.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    IF EXISTS (SELECT 1 FROM PAGOS pg WHERE pg.compra = de.numero) THEN
        RAISE EXCEPTION 'La compra ya tiene pago y no se puede eliminar';
    END IF;

    DELETE FROM COMPRAS c WHERE c.numero = de.numero;
END;
$$ LANGUAGE plpgsql;


--Con justificacion el gerente fuerza la compra aunque otra sede tenga el repuesto libre.
CREATE OR REPLACE FUNCTION SV_COMPRAS.ad_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR DEFAULT NULL)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = ad_detalle.compra
                        AND e.persona = ad_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    INSERT INTO DETALLE_COMPRAS(cantidad, precio_unidad, compra, repuesto, justificacion)
    VALUES(ad_detalle.cantidad, ad_detalle.precio_unidad, ad_detalle.compra, ad_detalle.repuesto, ad_detalle.justificacion);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.up_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = up_detalle.compra
                        AND e.persona = up_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    UPDATE DETALLE_COMPRAS dc
    SET cantidad = COALESCE(up_detalle.cantidad, dc.cantidad),
        precio_unidad = COALESCE(up_detalle.precio_unidad, dc.precio_unidad)
    WHERE dc.compra = up_detalle.compra AND dc.repuesto = up_detalle.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no pertenece a la compra';
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION SV_COMPRAS.de_detalle(gerente VARCHAR, compra VARCHAR, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = de_detalle.compra
                        AND e.persona = de_detalle.gerente AND e.cargo = 'G') THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del gerente';
    END IF;

    DELETE FROM DETALLE_COMPRAS dc
    WHERE dc.compra = de_detalle.compra AND dc.repuesto = de_detalle.repuesto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El detalle no pertenece a la compra';
    END IF;
END;
$$ LANGUAGE plpgsql;


/* Valor total de una compra (atributo derivado /valorTotal):
la suma de (cantidad x precio por unidad) de sus detalles. */
CREATE OR REPLACE FUNCTION SV_COMPRAS.co_valorTotal(empleado VARCHAR, numero VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total NUMERIC;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM COMPRAS c
                    JOIN EMPLEADOS e ON e.sede = c.sede
                    WHERE c.numero = co_valorTotal.numero
                        AND e.persona = co_valorTotal.empleado) THEN
        RAISE EXCEPTION 'La compra no existe o no pertenece a la sede del empleado';
    END IF;

    SELECT COALESCE(SUM(dc.cantidad * dc.precio_unidad), 0) INTO total
    FROM DETALLE_COMPRAS dc
    WHERE dc.compra = co_valorTotal.numero;

    RETURN total;
END;
$$ LANGUAGE plpgsql;


/* COMO empleado
QUIERO conocer los repuestos cuyas existencias en mi sede estan por agotarse
PARA PODER avisar u ordenar un traslado o una compra antes de quedarnos sin ese repuesto
-
Detalle
C: Numero de serie y nombre del repuesto, cantidad disponible
(compras + traslados que llegan - traslados que salen - consumos),
cantidad usada y consumo mensual promedio.
F: Sede del empleado que consulta.
O: De menor a mayor por cantidad disponible.
 */
CREATE OR REPLACE FUNCTION SV_COMPRAS.co_porAgotarse(empleado VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_porAgotarse';
BEGIN
    OPEN cur FOR
        SELECT  ra.serie,
                ra.nombre,
                ra.cantidadDisponible,
                ra.cantidadUsada,
                ra.consumoMensualPromedio
        FROM REPUESTOS_POR_AGOTARSE ra
        JOIN EMPLEADOS e ON e.sede = ra.sede
        WHERE e.persona = co_porAgotarse.empleado
        ORDER BY ra.cantidadDisponible ASC;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


CREATE SCHEMA SV_TRASLADOS;

--El gerente de la sede que necesita el repuesto lo solicita a otra sede
CREATE OR REPLACE FUNCTION SV_TRASLADOS.ad(gerente VARCHAR, repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR)
RETURNS VARCHAR AS $$
DECLARE
    sede_gerente VARCHAR;
    new_traslado VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = ad.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    INSERT INTO TRASLADOS(cantidad, detalle, sede_llega, sede_sale, repuesto)
    VALUES(ad.cantidad, ad.detalle, sede_gerente, ad.sede_sale, ad.repuesto)
    RETURNING numero INTO new_traslado;
    RETURN new_traslado;
END;
$$ LANGUAGE plpgsql;


--Lo recibe el gerente de la sede que llega lo cancela el de cualquiera de las dos sedes.
CREATE OR REPLACE FUNCTION SV_TRASLADOS.up(gerente VARCHAR, numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
DECLARE
    sede_gerente VARCHAR;
    llega VARCHAR;
BEGIN
    SELECT e.sede, t.sede_llega INTO sede_gerente, llega
    FROM TRASLADOS t
    JOIN EMPLEADOS e ON e.sede IN (t.sede_llega, t.sede_sale)
    WHERE t.numero = up.numero AND e.persona = up.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El traslado no existe o el empleado no es gerente de una de sus sedes';
    END IF;

    IF up.estado = 'R' AND sede_gerente <> llega THEN
        RAISE EXCEPTION 'Solo el gerente de la sede que llega registra el recibido del traslado';
    END IF;

    UPDATE TRASLADOS t
    SET estado = up.estado
    WHERE t.numero = up.numero;
END;
$$ LANGUAGE plpgsql;


--Los traslados no se eliminan
CREATE OR REPLACE FUNCTION SV_TRASLADOS.de(gerente VARCHAR, numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    RAISE EXCEPTION 'No se permite eliminar los traslados';
END;
$$ LANGUAGE plpgsql;


/* COMO gerente
QUIERO saber que otras sedes tienen libre un repuesto
PARA PODER pedir un traslado en lugar de comprarlo
-
Detalle
C: Sede, nombre de la sede, serie y nombre del repuesto, disponible, reservado, margen y libre.
F: Sedes distintas a la del gerente, con unidades libres, del repuesto indicado (todos si es NULL).
O: De mayor a menor por unidades libres.
 */
CREATE OR REPLACE FUNCTION SV_TRASLADOS.co_disponibles(gerente VARCHAR, repuesto VARCHAR)
RETURNS REFCURSOR AS $$
DECLARE
    cur REFCURSOR := 'co_disponibles';
    sede_gerente VARCHAR;
BEGIN
    SELECT e.sede INTO sede_gerente
    FROM EMPLEADOS e
    WHERE e.persona = co_disponibles.gerente AND e.cargo = 'G';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado no es gerente de ninguna sede';
    END IF;

    OPEN cur FOR
        SELECT  dt.sede,
                dt.nombreSede,
                dt.repuesto,
                dt.nombre,
                dt.disponible,
                dt.reservado,
                dt.margen,
                dt.libre
        FROM DISPONIBLES_TRASLADO dt
        WHERE dt.sede <> sede_gerente
            AND dt.libre > 0
            AND (co_disponibles.repuesto IS NULL OR dt.repuesto = co_disponibles.repuesto)
        ORDER BY dt.libre DESC, dt.sede;
    RETURN cur;
END;
$$ LANGUAGE plpgsql;


--XComponentes
/*
DROP FUNCTION IF EXISTS SV_SERVICIOS.ad(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.ad_detalle(VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.de(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_detalle(VARCHAR, VARCHAR, INTEGER, VARCHAR, NUMERIC);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_diagnostico(VARCHAR, VARCHAR, INTEGER, JSONB);
DROP FUNCTION IF EXISTS SV_SERVICIOS.ad_recomendacion(VARCHAR, VARCHAR, INTEGER, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.ad_consumo(VARCHAR, VARCHAR, INTEGER, VARCHAR, INTEGER, NUMERIC);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_consumo(VARCHAR, VARCHAR, INTEGER, VARCHAR, INTEGER);
DROP FUNCTION IF EXISTS SV_SERVICIOS.de_consumo(VARCHAR, VARCHAR, INTEGER, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.co_valorTotal(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.co_enProceso(VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.co_estado(VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_cierre(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_cobro(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.co_garantias(VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_garantia(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_SERVICIOS.up_vencidas();
DROP SCHEMA IF EXISTS SV_SERVICIOS;

DROP FUNCTION IF EXISTS SV_COMPRAS.ad(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.up(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.de(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.ad_detalle(VARCHAR, VARCHAR, VARCHAR, INTEGER, NUMERIC, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.up_detalle(VARCHAR, VARCHAR, VARCHAR, INTEGER, NUMERIC);
DROP FUNCTION IF EXISTS SV_COMPRAS.de_detalle(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.co_valorTotal(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_COMPRAS.co_porAgotarse(VARCHAR);
DROP SCHEMA IF EXISTS SV_COMPRAS;

DROP FUNCTION IF EXISTS SV_TRASLADOS.ad(VARCHAR, VARCHAR, INTEGER, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_TRASLADOS.up(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_TRASLADOS.de(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_TRASLADOS.co_disponibles(VARCHAR, VARCHAR);
DROP SCHEMA IF EXISTS SV_TRASLADOS;
*/


--ComponentesOK

    --SV_SERVICIOS
-- Caso 1: La gerente de S02 (8080808080) abre un servicio para el vehiculo GHI789.
-- Queda en la sede de la gerente, con el numero consecutivo, la fecha de hoy y el estado E
SELECT SV_SERVICIOS.ad('8080808080', 'GHI789');
SELECT * FROM SERVICIOS WHERE numero = (SELECT MAX(numero) FROM SERVICIOS);

-- Caso 2: Se le agrega un cambio de aceite a ese servicio.
-- Queda como item 1, en estado E y con el precio local de S02 (155000)
SELECT SV_SERVICIOS.ad_detalle('8080808080', (SELECT MAX(numero) FROM SERVICIOS), 'CS01', '6060606060');

-- Caso 3: A la orden OS26-00000001 (S01) se le agrega una revision de frenos.
-- Queda como item 2 y con el precio base (220000) porque S01 no tiene precio local
SELECT SV_SERVICIOS.ad_detalle('3030303030', 'OS26-00000001', 'CS02', '5050505050');

-- Caso 4: El tecnico 2020202020 finaliza el item 1 de la orden OS26-00000001. Queda en F y con fecha de fin de hoy
SELECT SV_SERVICIOS.up_detalle('2020202020', 'OS26-00000001', 1, 'F', NULL);
SELECT item, estado, fecha_fin, valor_cobrado, tecnico, horas_trabajadas
FROM DETALLE_ORDENES WHERE servicio = 'OS26-00000001' ORDER BY item;

-- Caso 5: Valor total de la orden OS26-00000001: 160000 + 220000 + (1 x 25000) = 405000
SELECT SV_SERVICIOS.co_valorTotal('3030303030', 'OS26-00000001');

-- Caso 6: Estado del servicio del vehiculo ABC123: item 1 en F e item 2 en E
BEGIN;
SELECT SV_SERVICIOS.co_estado('ABC123');
FETCH ALL IN "co_estado";
COMMIT;

-- Caso 7: Se cancela el servicio abierto en el caso 1. Su detalle en proceso queda cancelado
SELECT SV_SERVICIOS.up('8080808080', (SELECT MAX(numero) FROM SERVICIOS), 'C');
SELECT servicio, item, estado FROM DETALLE_ORDENES WHERE servicio = (SELECT MAX(numero) FROM SERVICIOS);

-- Caso 8: Ordenes en proceso de la sede de la gerente 3030303030 (S01): OS26-00000001
BEGIN;
SELECT SV_SERVICIOS.co_enProceso('3030303030');
FETCH ALL IN "co_enProceso";
COMMIT;

-- Caso 9: El tecnico 2020202020 registra el diagnostico del item 1 de OS26-00000001 (sin recomendaciones)
-- y luego le agrega dos recomendaciones: quedan en el arreglo recomendaciones, sin tocar lo demas
SELECT SV_SERVICIOS.up_diagnostico('2020202020', 'OS26-00000001', 1,
    '{"sintomas": ["ruido en el motor"], "hallazgos": "Aceite por debajo del minimo"}');
SELECT SV_SERVICIOS.ad_recomendacion('2020202020', 'OS26-00000001', 1, 'revisar nivel cada 1000 km');
SELECT SV_SERVICIOS.ad_recomendacion('2020202020', 'OS26-00000001', 1, 'cambiar filtro en el proximo servicio');
SELECT diagnostico FROM DETALLE_ORDENES WHERE servicio = 'OS26-00000001' AND item = 1;

-- Caso 10: La tecnica 5050505050 registra 1 pastilla de freno (R002) en su trabajo en proceso
-- (item 2 de OS26-00000001) sin indicar precio: queda el precio de venta (60000) y la fecha de hoy.
-- Las pastillas de S01 bajan de 6 a 5
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R002';
SELECT SV_SERVICIOS.ad_consumo('5050505050', 'OS26-00000001', 2, 'R002', 1, NULL);
SELECT * FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2;
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R002';

-- Caso 11: La gerente de S01 (3030303030) registra 1 liquido de frenos (R006) con descuento (28000)
-- y 2 galones de aceite (R005) con precio NULL: el aceite queda al precio de venta (75000)
SELECT SV_SERVICIOS.ad_consumo('3030303030', 'OS26-00000001', 2, 'R006', 1, 28000);
SELECT SV_SERVICIOS.ad_consumo('3030303030', 'OS26-00000001', 2, 'R005', 2, NULL);
SELECT repuesto, cantidad, precio_unidad FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2 ORDER BY repuesto;

-- Caso 12: La tecnica corrige el aceite a 3 galones y quita el liquido de frenos, que no uso.
-- El liquido de frenos de S01 vuelve a 4 unidades
SELECT SV_SERVICIOS.up_consumo('5050505050', 'OS26-00000001', 2, 'R005', 3);
SELECT SV_SERVICIOS.de_consumo('5050505050', 'OS26-00000001', 2, 'R006');
SELECT repuesto, cantidad, precio_unidad FROM CONSUMOS WHERE servicio = 'OS26-00000001' AND item = 2 ORDER BY repuesto;
SELECT cantidad FROM INVENTARIO WHERE sede = 'S01' AND repuesto = 'R006';

-- Caso 13: Valor total de OS26-00000001: 160000 + 220000 + (1 x 25000) + (1 x 60000) + (3 x 75000) = 690000
SELECT SV_SERVICIOS.co_valorTotal('3030303030', 'OS26-00000001');


    --SV_COMPRAS
-- Caso 14: La gerente de S01 (3030303030) abre una compra al proveedor 900123456.
-- Queda en la sede de la gerente, con el numero consecutivo C000000010 y la fecha de hoy
SELECT SV_COMPRAS.ad('3030303030', '900123456');
SELECT * FROM COMPRAS WHERE numero = 'C000000010';

-- Caso 15: Se agregan 25 filtros de aceite (R001) sin indicar precio.
-- Se toma el precio de referencia del proveedor (20000). Ninguna otra sede tiene 25 filtros libres
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R001', 25, NULL);

-- Caso 16: Se corrige el precio del detalle: el proveedor los deja a 19000
SELECT SV_COMPRAS.up_detalle('3030303030', 'C000000010', 'R001', NULL, 19000);
SELECT * FROM DETALLE_COMPRAS WHERE compra = 'C000000010';

-- Caso 17: El tecnico 2020202020 (S01) consulta el valor total de la compra: 25 x 19000 = 475000
SELECT SV_COMPRAS.co_valorTotal('2020202020', 'C000000010');

-- Caso 18: La gerente de S02 abre la compra C000000011 por error, le agrega un detalle,
-- quita el detalle y elimina la compra
SELECT SV_COMPRAS.ad('8080808080', '900654321');
SELECT SV_COMPRAS.ad_detalle('8080808080', 'C000000011', 'R002', 5, 44000);
SELECT SV_COMPRAS.de_detalle('8080808080', 'C000000011', 'R002');
SELECT SV_COMPRAS.de('8080808080', 'C000000011');
SELECT COUNT(*) AS comprasC5 FROM COMPRAS WHERE numero = 'C000000011';

-- Caso 19: Repuestos por agotarse en la sede de la gerente 3030303030 (S01).
-- Los filtros de aceite ya incluyen las 25 unidades de la compra C000000010
BEGIN;
SELECT SV_COMPRAS.co_porAgotarse('3030303030');
FETCH ALL IN "co_porAgotarse";
COMMIT;


    --SV_TRASLADOS
-- Caso 20: La gerente de S02 (8080808080) solicita 3 filtros de aceite (R001) a S01.
-- Queda con el numero consecutivo TR00000008, la fecha de hoy y en estado P.
-- Los filtros ya salen de S01 (bajan en 3) pero aun no llegan a S02
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;
SELECT SV_TRASLADOS.ad('8080808080', 'R001', 3, 'S01', 'Filtros para ordenes de la Sede Sur');
SELECT * FROM TRASLADOS WHERE numero = 'TR00000008';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 21: La gerente de S02 recibe el traslado: queda en R con la fecha de recibido de hoy
-- y los 3 filtros suman en S02
SELECT SV_TRASLADOS.up('8080808080', 'TR00000008', 'R');
SELECT numero, estado, fecha_solicitud, fecha_recibido FROM TRASLADOS WHERE numero = 'TR00000008';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 22: La gerente de S01 (3030303030), sede que envia, cancela el traslado pendiente TR00000006:
-- S01 recupera los 4 filtros y S02 no los recibe
SELECT SV_TRASLADOS.up('3030303030', 'TR00000006', 'C');
SELECT numero, estado, fecha_recibido FROM TRASLADOS WHERE numero = 'TR00000006';
SELECT sede, cantidad FROM INVENTARIO WHERE repuesto = 'R001' AND sede IN ('S01', 'S02') ORDER BY sede;

-- Caso 23: La gerente de S02 solicita 2 galones de aceite (R005) a S03: queda pendiente (TR00000009)
SELECT SV_TRASLADOS.ad('8080808080', 'R005', 2, 'S03', NULL);
SELECT numero, estado, sede_sale, sede_llega, repuesto, cantidad FROM TRASLADOS WHERE estado = 'P';


    --SV_COMPRAS y SV_TRASLADOS: disponibilidad en otras sedes
-- Caso 24: Lo libre del aceite (R005) en cada sede. S03 tiene 5 galones (ya salieron los 2 pendientes),
-- pero 2 estan reservados por su mantenimiento general en proceso (OS26-00000022) y 1 es su margen: le quedan 2 libres
SELECT * FROM DISPONIBLES_TRASLADO WHERE repuesto = 'R005' ORDER BY sede;

-- Caso 25: La gerente de S01 agrega 5 galones de aceite (R005) a la compra C000000010 sin indicar precio (60000).
-- Se permite comprar: ninguna sede tiene 5 libres, aunque S03 tiene 5 en inventario (estan reservados o son su margen)
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R005', 5, NULL);

-- Caso 26: S02 y S03 tienen liquido de frenos (R006) libre, pero la gerente de S01 fuerza la compra de 2
-- con una justificacion, que queda registrada en el detalle
BEGIN;
SELECT SV_TRASLADOS.co_disponibles('3030303030', 'R006');
FETCH ALL IN "co_disponibles";
COMMIT;
SELECT SV_COMPRAS.ad_detalle('3030303030', 'C000000010', 'R006', 2, NULL, 'El proveedor entrega hoy y el traslado tarda dos dias');
SELECT repuesto, cantidad, precio_unidad, justificacion FROM DETALLE_COMPRAS WHERE compra = 'C000000010' ORDER BY repuesto;

--ComponentesNoOK
/*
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
*/




--ActoresE
/*
SV_GERENTE
-- Servicios
ad_servicio(vehiculo VARCHAR) : VARCHAR
    Abre una orden de servicio en su sede y devuelve su numero
up_servicio(numero VARCHAR, estado VARCHAR) : VOID
    Finaliza o cancela una orden en proceso de su sede
de_servicio(numero VARCHAR) : VOID
    Las ordenes no se eliminan: siempre se rechaza
ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR) : INTEGER
    Agrega un trabajo a una orden en proceso de su sede y devuelve su item
co_valorTotalServicio(numero VARCHAR) : NUMERIC
    Valor total de una orden de su sede
co_serviciosEnProcesoSede() : REFCURSOR
    Ordenes en proceso de su sede
co_estadoServicioVehiculo(placa VARCHAR) : REFCURSOR
    Avance del servicio en proceso de un vehiculo
ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC) : VOID
    Registra un repuesto usado en un trabajo en proceso de su sede; puede indicar el precio o NULL (precio de venta)
up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Corrige la cantidad de un repuesto usado en un trabajo en proceso de su sede
de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR) : VOID
    Quita un repuesto que no se uso en un trabajo en proceso de su sede
-- Compras
ad_compra(proveedor VARCHAR) : VARCHAR
    Registra una compra de su sede y devuelve su numero
up_compra(numero VARCHAR, proveedor VARCHAR) : VOID
    Cambia el proveedor de una compra de su sede sin detalles ni pago
de_compra(numero VARCHAR) : VOID
    Elimina una compra de su sede que no tiene pago
ad_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR) : VOID
    Agrega un repuesto a una compra de su sede sin pago con justificacion la fuerza aunque otra sede lo tenga libre
up_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC) : VOID
    Cambia la cantidad o el precio de un repuesto de una compra sin pago
de_detalle_compra(compra VARCHAR, repuesto VARCHAR) : VOID
    Quita un repuesto de una compra de su sede sin pago
co_valorTotalCompra(numero VARCHAR) : NUMERIC
    Valor total de una compra de su sede
co_repuestosPorAgotarseSede() : REFCURSOR
    Repuestos por agotarse en su sede
-- Traslados
ad_traslado(repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR) : VARCHAR
    Solicita a otra sede un repuesto para su sede y devuelve el numero del traslado
up_traslado(numero VARCHAR, estado VARCHAR) : VOID
    Recibe un traslado pendiente que llega a su sede o cancela uno pendiente de su sede
de_traslado(numero VARCHAR) : VOID
    Los traslados no se eliminan: siempre se rechaza
co_disponiblesTraslado(repuesto VARCHAR) : REFCURSOR
    Otras sedes con unidades libres de un repuesto (o de todos), para pedir un traslado en vez de comprar
-- Ordenes
up_cierre_servicio(numero VARCHAR, medio_pago VARCHAR) : VARCHAR
    Cierra una orden en proceso de su sede, genera el cobro pendiente y devuelve el numero del movimiento
up_cobro_servicio(numero VARCHAR) : VOID
    Registra el pago del cobro pendiente de una orden de su sede
co_garantiasVehiculo(placa VARCHAR) : REFCURSOR
    Garantias vigentes de un vehiculo con lo que cubre cada una
up_garantia_servicio(garantia VARCHAR, estado VARCHAR) : VOID
    Reclama o anula una garantia vigente de su sede
up_garantiasVencidas() : INTEGER
    Marca como vencidas las garantias vigentes cuya fecha de fin ya paso y devuelve cuantas

SV_TECNICO
-- Servicios
ad_servicio(vehiculo VARCHAR) : VARCHAR
    Abre una orden de servicio en su sede y devuelve su numero
up_servicio(numero VARCHAR, estado VARCHAR) : VOID
    Finaliza o cancela una orden en proceso de su sede
de_servicio(numero VARCHAR) : VOID
    Las ordenes no se eliminan: siempre se rechaza
ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico_asignado VARCHAR) : INTEGER
    Agrega un trabajo a una orden en proceso de su sede y devuelve su item
co_valorTotalServicio(numero VARCHAR) : NUMERIC
    Valor total de una orden de su sede
co_serviciosEnProcesoSede() : REFCURSOR
    Ordenes en proceso de su sede
co_estadoServicioVehiculo(placa VARCHAR) : REFCURSOR
    Avance del servicio en proceso de un vehiculo
up_detalle_servicio(servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC) : VOID
    Registra las horas y el estado de un trabajo asignado a el
up_diagnostico_servicio(servicio VARCHAR, item INTEGER, diagnostico JSONB) : VOID
    Registra el diagnostico de un trabajo asignado a el
ad_recomendacion_servicio(servicio VARCHAR, item INTEGER, recomendacion VARCHAR) : VOID
    Agrega una recomendacion al diagnostico de un trabajo asignado a el
ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Registra un repuesto usado en un trabajo en proceso asignado a el, al precio de venta
up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER) : VOID
    Corrige la cantidad de un repuesto usado en un trabajo en proceso asignado a el
de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR) : VOID
    Quita un repuesto que no se uso en un trabajo en proceso asignado a el
-- Compras
co_valorTotalCompra(numero VARCHAR) : NUMERIC
    Valor total de una compra de su sede
co_repuestosPorAgotarseSede() : REFCURSOR
    Repuestos por agotarse en su sede
-- Ordenes
co_garantiasVehiculo(placa VARCHAR) : REFCURSOR
    Garantias vigentes de un vehiculo con lo que cubre cada una
*/


--Actores
--Quien llama se identifica por su usuario de sesion ('db' + cedula), no por un parametro.
CREATE OR REPLACE FUNCTION fc_empleado_sesion()
RETURNS VARCHAR AS $$
DECLARE
    empleado VARCHAR;
BEGIN
    SELECT e.persona INTO empleado
    FROM EMPLEADOS e
    WHERE session_user LIKE 'db%' AND e.persona = SUBSTRING(session_user FROM 3);

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario % no es empleado de ninguna sede', session_user;
    END IF;

    RETURN empleado;
END;
$$ LANGUAGE plpgsql STABLE;


CREATE SCHEMA SV_GERENTE;

CREATE OR REPLACE FUNCTION SV_GERENTE.ad_servicio(vehiculo VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.ad(fc_empleado_sesion(), ad_servicio.vehiculo);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_servicio(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up(fc_empleado_sesion(), up_servicio.numero, up_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de(fc_empleado_sesion(), de_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico VARCHAR)
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.ad_detalle(fc_empleado_sesion(), ad_detalle_servicio.servicio, ad_detalle_servicio.catalogo_servicio, ad_detalle_servicio.tecnico);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_valorTotalServicio(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_SERVICIOS.co_valorTotal(fc_empleado_sesion(), co_valorTotalServicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_serviciosEnProcesoSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_enProceso(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_estadoServicioVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_estado(co_estadoServicioVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;






CREATE OR REPLACE FUNCTION SV_GERENTE.ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_consumo(fc_empleado_sesion(), ad_consumo_servicio.servicio, ad_consumo_servicio.item, ad_consumo_servicio.repuesto, ad_consumo_servicio.cantidad, ad_consumo_servicio.precio_unidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_consumo(fc_empleado_sesion(), up_consumo_servicio.servicio, up_consumo_servicio.item, up_consumo_servicio.repuesto, up_consumo_servicio.cantidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de_consumo(fc_empleado_sesion(), de_consumo_servicio.servicio, de_consumo_servicio.item, de_consumo_servicio.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_compra(proveedor VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_COMPRAS.ad(fc_empleado_sesion(), ad_compra.proveedor);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_compra(numero VARCHAR, proveedor VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.up(fc_empleado_sesion(), up_compra.numero, up_compra.proveedor);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_compra(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.de(fc_empleado_sesion(), de_compra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.ad_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC, justificacion VARCHAR DEFAULT NULL)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.ad_detalle(fc_empleado_sesion(), ad_detalle_compra.compra, ad_detalle_compra.repuesto, ad_detalle_compra.cantidad, ad_detalle_compra.precio_unidad, ad_detalle_compra.justificacion);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_detalle_compra(compra VARCHAR, repuesto VARCHAR, cantidad INTEGER, precio_unidad NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.up_detalle(fc_empleado_sesion(), up_detalle_compra.compra, up_detalle_compra.repuesto, up_detalle_compra.cantidad, up_detalle_compra.precio_unidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_detalle_compra(compra VARCHAR, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_COMPRAS.de_detalle(fc_empleado_sesion(), de_detalle_compra.compra, de_detalle_compra.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_valorTotalCompra(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_COMPRAS.co_valorTotal(fc_empleado_sesion(), co_valorTotalCompra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_repuestosPorAgotarseSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_COMPRAS.co_porAgotarse(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

--Traslados
CREATE OR REPLACE FUNCTION SV_GERENTE.ad_traslado(repuesto VARCHAR, cantidad INTEGER, sede_sale VARCHAR, detalle VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_TRASLADOS.ad(fc_empleado_sesion(), ad_traslado.repuesto, ad_traslado.cantidad, ad_traslado.sede_sale, ad_traslado.detalle);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.up_traslado(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_TRASLADOS.up(fc_empleado_sesion(), up_traslado.numero, up_traslado.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.de_traslado(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_TRASLADOS.de(fc_empleado_sesion(), de_traslado.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_GERENTE.co_disponiblesTraslado(repuesto VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_TRASLADOS.co_disponibles(fc_empleado_sesion(), co_disponiblesTraslado.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE SCHEMA SV_TECNICO;

CREATE OR REPLACE FUNCTION SV_TECNICO.ad_servicio(vehiculo VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.ad(fc_empleado_sesion(), ad_servicio.vehiculo);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_servicio(numero VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up(fc_empleado_sesion(), up_servicio.numero, up_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.de_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de(fc_empleado_sesion(), de_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.ad_detalle_servicio(servicio VARCHAR, catalogo_servicio VARCHAR, tecnico_asignado VARCHAR)
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.ad_detalle(fc_empleado_sesion(), ad_detalle_servicio.servicio, ad_detalle_servicio.catalogo_servicio, ad_detalle_servicio.tecnico_asignado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_valorTotalServicio(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_SERVICIOS.co_valorTotal(fc_empleado_sesion(), co_valorTotalServicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_serviciosEnProcesoSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_enProceso(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_estadoServicioVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_estado(co_estadoServicioVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_detalle_servicio(servicio VARCHAR, item INTEGER, estado VARCHAR, horas_trabajadas NUMERIC)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_detalle(fc_empleado_sesion(), up_detalle_servicio.servicio, up_detalle_servicio.item, up_detalle_servicio.estado, up_detalle_servicio.horas_trabajadas);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_diagnostico_servicio(servicio VARCHAR, item INTEGER, diagnostico JSONB)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_diagnostico(fc_empleado_sesion(), up_diagnostico_servicio.servicio, up_diagnostico_servicio.item, up_diagnostico_servicio.diagnostico);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.ad_recomendacion_servicio(servicio VARCHAR, item INTEGER, recomendacion VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_recomendacion(fc_empleado_sesion(), ad_recomendacion_servicio.servicio, ad_recomendacion_servicio.item, ad_recomendacion_servicio.recomendacion);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


--El tecnico no indica el precio: siempre se toma el precio de venta del repuesto.
CREATE OR REPLACE FUNCTION SV_TECNICO.ad_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.ad_consumo(fc_empleado_sesion(), ad_consumo_servicio.servicio, ad_consumo_servicio.item, ad_consumo_servicio.repuesto, ad_consumo_servicio.cantidad, NULL);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.up_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_consumo(fc_empleado_sesion(), up_consumo_servicio.servicio, up_consumo_servicio.item, up_consumo_servicio.repuesto, up_consumo_servicio.cantidad);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.de_consumo_servicio(servicio VARCHAR, item INTEGER, repuesto VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.de_consumo(fc_empleado_sesion(), de_consumo_servicio.servicio, de_consumo_servicio.item, de_consumo_servicio.repuesto);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE OR REPLACE FUNCTION SV_TECNICO.co_valorTotalCompra(numero VARCHAR)
RETURNS NUMERIC AS $$
BEGIN
    RETURN SV_COMPRAS.co_valorTotal(fc_empleado_sesion(), co_valorTotalCompra.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;


CREATE OR REPLACE FUNCTION SV_TECNICO.co_repuestosPorAgotarseSede()
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_COMPRAS.co_porAgotarse(fc_empleado_sesion());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



CREATE OR REPLACE FUNCTION SV_TECNICO.co_garantiasVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_garantias(co_garantiasVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_cierre_servicio(numero VARCHAR, medio_pago VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN SV_SERVICIOS.up_cierre(fc_empleado_sesion(), up_cierre_servicio.numero, up_cierre_servicio.medio_pago);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_cobro_servicio(numero VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_cobro(fc_empleado_sesion(), up_cobro_servicio.numero);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.co_garantiasVehiculo(placa VARCHAR)
RETURNS REFCURSOR AS $$
BEGIN
    RETURN SV_SERVICIOS.co_garantias(co_garantiasVehiculo.placa);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_garantia_servicio(garantia VARCHAR, estado VARCHAR)
RETURNS VOID AS $$
BEGIN
    PERFORM SV_SERVICIOS.up_garantia(fc_empleado_sesion(), up_garantia_servicio.garantia, up_garantia_servicio.estado);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

CREATE OR REPLACE FUNCTION SV_GERENTE.up_garantiasVencidas()
RETURNS INTEGER AS $$
BEGIN
    RETURN SV_SERVICIOS.up_vencidas();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;



--Seguridad
--Usuarios y roles: un rol por actor y un usuario por persona.
CREATE ROLE mecadata_gerente;
CREATE ROLE mecadata_tecnico;
CREATE ROLE mecadata_dueno;

CREATE USER db3030303030 PASSWORD 'MecaData2026';
CREATE USER db8080808080 PASSWORD 'MecaData2026';
CREATE USER db1212121212 PASSWORD 'MecaData2026';
CREATE USER db2020202020 PASSWORD 'MecaData2026';
CREATE USER db5050505050 PASSWORD 'MecaData2026';
CREATE USER db6060606060 PASSWORD 'MecaData2026';
CREATE USER db1111111111 PASSWORD 'MecaData2026';
CREATE USER db1313131313 PASSWORD 'MecaData2026';
CREATE USER db1414141414 PASSWORD 'MecaData2026';
CREATE USER dueno_red_automotriz PASSWORD 'MecaData2026';

GRANT mecadata_gerente TO db3030303030, db8080808080, db1212121212;
GRANT mecadata_tecnico TO db2020202020, db5050505050, db6060606060, db1111111111, db1313131313, db1414141414;
GRANT mecadata_dueno TO dueno_red_automotriz;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_SERVICIOS, SV_COMPRAS, SV_TRASLADOS FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_GERENTE, SV_TECNICO FROM PUBLIC;
REVOKE ALL ON SCHEMA SV_SERVICIOS, SV_COMPRAS, SV_TRASLADOS, SV_GERENTE, SV_TECNICO FROM PUBLIC;

--Privilegios sobre acciones: cada actor solo usa los servicios de su esquema
GRANT USAGE ON SCHEMA SV_GERENTE TO mecadata_gerente;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_GERENTE TO mecadata_gerente;

GRANT USAGE ON SCHEMA SV_TECNICO TO mecadata_tecnico;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_TECNICO TO mecadata_tecnico;

--Privilegios sobre datos: el dueno solo consulta los reportes 
GRANT SELECT ON GANANCIAS_SEDES, VALORES_TECNICOS, COBROS_CLIENTES, REPUESTOS_POR_AGOTARSE,
                COBERTURA_GARANTIAS, DISPONIBLES_TRASLADO TO mecadata_dueno;


--XSeguridad
/*
REVOKE SELECT ON GANANCIAS_SEDES, VALORES_TECNICOS, COBROS_CLIENTES, REPUESTOS_POR_AGOTARSE,
                COBERTURA_GARANTIAS, DISPONIBLES_TRASLADO FROM mecadata_dueno;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_GERENTE FROM mecadata_gerente;
REVOKE USAGE ON SCHEMA SV_GERENTE FROM mecadata_gerente;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA SV_TECNICO FROM mecadata_tecnico;
REVOKE USAGE ON SCHEMA SV_TECNICO FROM mecadata_tecnico;

DROP FUNCTION IF EXISTS SV_GERENTE.ad_servicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_servicio(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.de_servicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.ad_detalle_servicio(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_valorTotalServicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_serviciosEnProcesoSede();
DROP FUNCTION IF EXISTS SV_GERENTE.co_estadoServicioVehiculo(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.ad_consumo_servicio(VARCHAR, INTEGER, VARCHAR, INTEGER, NUMERIC);
DROP FUNCTION IF EXISTS SV_GERENTE.up_consumo_servicio(VARCHAR, INTEGER, VARCHAR, INTEGER);
DROP FUNCTION IF EXISTS SV_GERENTE.de_consumo_servicio(VARCHAR, INTEGER, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.ad_compra(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_compra(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.de_compra(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.ad_detalle_compra(VARCHAR, VARCHAR, INTEGER, NUMERIC, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_detalle_compra(VARCHAR, VARCHAR, INTEGER, NUMERIC);
DROP FUNCTION IF EXISTS SV_GERENTE.de_detalle_compra(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_valorTotalCompra(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_repuestosPorAgotarseSede();
DROP FUNCTION IF EXISTS SV_GERENTE.ad_traslado(VARCHAR, INTEGER, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_traslado(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.de_traslado(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_disponiblesTraslado(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.ad_servicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.up_servicio(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.de_servicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.ad_detalle_servicio(VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.co_valorTotalServicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.co_serviciosEnProcesoSede();
DROP FUNCTION IF EXISTS SV_TECNICO.co_estadoServicioVehiculo(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.up_detalle_servicio(VARCHAR, INTEGER, VARCHAR, NUMERIC);
DROP FUNCTION IF EXISTS SV_TECNICO.up_diagnostico_servicio(VARCHAR, INTEGER, JSONB);
DROP FUNCTION IF EXISTS SV_TECNICO.ad_recomendacion_servicio(VARCHAR, INTEGER, VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.ad_consumo_servicio(VARCHAR, INTEGER, VARCHAR, INTEGER);
DROP FUNCTION IF EXISTS SV_TECNICO.up_consumo_servicio(VARCHAR, INTEGER, VARCHAR, INTEGER);
DROP FUNCTION IF EXISTS SV_TECNICO.de_consumo_servicio(VARCHAR, INTEGER, VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.co_valorTotalCompra(VARCHAR);
DROP FUNCTION IF EXISTS SV_TECNICO.co_repuestosPorAgotarseSede();
DROP FUNCTION IF EXISTS SV_TECNICO.co_garantiasVehiculo(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_cierre_servicio(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_cobro_servicio(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.co_garantiasVehiculo(VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_garantia_servicio(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS SV_GERENTE.up_garantiasVencidas();
DROP FUNCTION IF EXISTS fc_empleado_sesion();

DROP SCHEMA IF EXISTS SV_GERENTE;
DROP SCHEMA IF EXISTS SV_TECNICO;

DROP USER IF EXISTS db3030303030;
DROP USER IF EXISTS db8080808080;
DROP USER IF EXISTS db1212121212;
DROP USER IF EXISTS db2020202020;
DROP USER IF EXISTS db5050505050;
DROP USER IF EXISTS db6060606060;
DROP USER IF EXISTS db1111111111;
DROP USER IF EXISTS db1313131313;
DROP USER IF EXISTS db1414141414;
DROP USER IF EXISTS dueno_red_automotriz;
DROP ROLE IF EXISTS mecadata_gerente;
DROP ROLE IF EXISTS mecadata_tecnico;
DROP ROLE IF EXISTS mecadata_dueno;
*/


--SeguridadOK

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



--SeguridadNoOK
/*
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

*/




/* CRUD de COMPRAS

COMO gerente
QUIERO mantener las compras de repuestos de mi sede
PARA PODER abastecer el inventario y saber cuanto se le debe a cada proveedor
-
Adicion
------------
Se debe asignar automaticamente el numero (C#########) y la fecha (hoy)
SQ_COMPRAS_numero y valores por omision de numero y fecha
La fecha de la compra no puede ser futura.
tg_1_COMPRAS_bi (tg.restringe)
Solo el gerente registra compras, y siempre para su propia sede.
SV_COMPRAS.ad (componente)
La compra la hace una sede existente a un proveedor registrado.
FK_COMPRAS_SEDE, FK_COMPRAS_PROVEEDOR
Cada detalle se identifica por el repuesto dentro de la compra: un repuesto aparece una sola vez por compra.
PK_DETALLE_COMPRAS, FK_DETALLE_COMPRAS_REPUESTO
La cantidad comprada debe ser mayor a cero.
CK_DETALLE_COMPRAS_CANTIDAD
Si no se indica el precio por unidad se toma el precio de referencia del proveedor
si el proveedor no tiene precio de referencia para ese repuesto, el precio se debe indicar.
tg_2_DETALLE_COMPRAS_bi (tg.automatiza)
No se compra un repuesto si otra sede puede trasladar toda la cantidad con sus unidades libres (su inventario
menos lo reservado por sus ordenes en proceso y su margen de seguridad), salvo que el gerente fuerce la compra
indicando una justificacion no vacia, que queda registrada en el detalle.
tg_3_DETALLE_COMPRAS_bi (tg.restringe), CK_DETALLE_COMPRAS_JUSTIFICACION, SV_COMPRAS.ad_detalle (componente),
DISPONIBLES_TRASLADO, RESERVAS (vistas), REQUERIMIENTOS
-
Modificacion
---------------------
Solo el gerente de la sede de la compra la modifica.
SV_COMPRAS.up, SV_COMPRAS.ad_detalle, SV_COMPRAS.up_detalle, SV_COMPRAS.de_detalle (componente)
Una compra que ya tiene pago no se puede modificar. De una compra solo cambia el proveedor,
y solo mientras no tenga detalles; el numero, la fecha y la sede no cambian.
tg_1_COMPRAS_bu (tg.restringe)
Los detalles de una compra que ya tiene pago no se agregan, no se modifican y no se eliminan.
tg_1_DETALLE_COMPRAS_bi, tg_1_DETALLE_COMPRAS_bu, tg_1_DETALLE_COMPRAS_bd (tg.restringe)
Si cambia la cantidad de un detalle sin justificacion, otra sede no puede cubrir la nueva cantidad completa con sus
unidades libres. Los detalles forzados (con justificacion) se modifican sin esa revision.
tg_2_DETALLE_COMPRAS_bu (tg.restringe)
Los pagos de las compras no se modifican ni se eliminan.
tg_1_PAGOS_bu, tg_1_PAGOS_bd (tg.restringe)
-
Eliminacion
-------------------
Solo el gerente de la sede de la compra la elimina.
SV_COMPRAS.de (componente)
Una compra que ya tiene pago no se puede eliminar.
SV_COMPRAS.de (componente), FK_PAGOS_COMPRA
Con la compra se eliminan sus detalles.
FK_DETALLE_COMPRAS_COMPRA (ON DELETE CASCADE) */



--Pruebas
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














/* CRUD de SERVICIOS

COMO gerente
QUIERO mantener las ordenes de servicio de mi sede
PARA PODER llevar el control de los trabajos que se le hacen a cada vehiculo
-
Adicion
------------
Se debe asignar automaticamente el numero (OSAA-########), la fecha de inicio (hoy) y el estado (en proceso)
SQ_SERVICIOS_numero y valores por omision de numero, fecha_inicio y estado
La fecha de inicio no puede ser futura.
tg_1_SERVICIOS_bi (tg.restringe)
El servicio se realiza sobre un vehiculo registrado y en una sede existente.
FK_SERVICIOS_VEHICULO, FK_SERVICIOS_SEDE
Cada detalle se identifica por su item dentro del servicio y aplica un servicio del catalogo.
PK_DETALLE_ORDENES, CK_DETALLE_ORDENES_ITEM, FK_DETALLE_ORDENES_CATALOGO_SERVICIO
Solo se agregan detalles a servicios en proceso y de servicios del catalogo que la sede tiene habilitados.
El valor cobrado es el precio local de la sede; si no tiene, el precio base del catalogo.
SV_SERVICIOS.ad_detalle (componente)
Quien ejecuta el detalle debe ser un tecnico.
FK_DETALLE_ORDENES_TECNICO
-
Modificacion
---------------------
Los servicios finalizados o cancelados no se pueden modificar y la fecha de inicio no puede quedar en el futuro.
tg_1_SERVICIOS_bu (tg.restringe)
Al finalizar un servicio la fecha de fin se asigna automaticamente.
tg_2_SERVICIOS_bu (tg.automatiza), CK_SERVICIOS_ESTADO_FECHA_FIN, CK_SERVICIOS_FECHAS
Al cancelar un servicio sus detalles en proceso quedan cancelados automaticamente.
tg_1_SERVICIOS_au (tg.automatiza)
Un detalle solo se puede finalizar si tiene tecnico, horas trabajadas y fecha de fin.
CK_DETALLE_ORDENES_ESTADO_TECNICO, CK_DETALLE_ORDENES_ESTADO_FECHA_FIN, CK_DETALLE_ORDENES_FECHAS
Las horas trabajadas deben ser mayores a cero.
CK_DETALLE_ORDENES_HORAS_TRABAJADAS
El tecnico agrega recomendaciones al diagnostico de su trabajo sin reescribirlo.
SV_SERVICIOS.ad_recomendacion (componente), CK_DETALLE_ORDENES_DIAGNOSTICO
Los repuestos usados en un detalle los registra el tecnico asignado o el gerente de la sede;
solo el gerente puede indicar un precio por unidad distinto al precio de venta.
SV_SERVICIOS.ad_consumo (componente)
Solo se consumen repuestos en detalles en proceso. Si no se indica el precio por unidad,
se toma el precio de venta del repuesto. La fecha de uso es la de hoy.
tg_1_CONSUMOS_bi (tg.automatiza), valor por omision de fecha_uso, CK_REPUESTOS_PRECIO_VENTA
La fecha de uso no puede ser futura y la sede de la orden debe tener en su inventario la cantidad consumida.
tg_2_CONSUMOS_bi (tg.restringe), CK_CONSUMOS_CANTIDAD
Mientras el detalle esta en proceso, de un consumo solo se corrige la cantidad; si aumenta,
la sede debe tener las unidades adicionales. El precio cobrado no cambia.
SV_SERVICIOS.up_consumo (componente), tg_1_CONSUMOS_bu (tg.restringe)
-
Eliminacion
-------------------
No esta permitido eliminar un servicio; un servicio que no continua se cancela.
tg_2_SERVICIOS_bd (tg.restringe)
Un repuesto que no se uso se quita del detalle mientras este en proceso; sus unidades vuelven al inventario.
Al cancelar la orden, los consumos que quedan son repuestos gastados: no se borran ni se cobran.
SV_SERVICIOS.de_consumo (componente), tg_1_CONSUMOS_bd (tg.restringe) */




--Pruebas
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





/* CRUD de TRASLADOS

COMO gerente
QUIERO solicitar repuestos a otras sedes y registrar cuando llegan
PARA PODER atender las ordenes de mi sede sin comprar lo que ya hay en la empresa
-
Adicion
------------
Se debe asignar automaticamente el numero (TR########) y la fecha de solicitud (hoy).
SQ_TRASLADOS_numero y valores por omision de numero y fecha_solicitud
Solo el gerente solicita traslados, y siempre para su propia sede (la sede que llega).
SV_TRASLADOS.ad (componente)
El traslado es de un repuesto registrado, entre dos sedes existentes y distintas, y la cantidad es mayor a cero.
FK_TRASLADOS_REPUESTO, FK_TRASLADOS_SEDE_LLEGA, FK_TRASLADOS_SEDE_SALE, CK_TRASLADOS_SEDES, CK_TRASLADOS_CANTIDAD
La fecha de solicitud no puede ser futura y la sede que sale debe tener la cantidad libre: su inventario
menos lo reservado por sus ordenes en proceso (lo que requieren sus servicios y aun no consumen) y su margen
de seguridad (un mes de consumo promedio).
tg_1_TRASLADOS_bi (tg.restringe), DISPONIBLES_TRASLADO, RESERVAS (vistas), REQUERIMIENTOS
Todo traslado empieza pendiente y sin fecha de recibido.
valor por omision de estado, T_ESTADO_TRASLADO, CK_TRASLADOS_ESTADO_FECHA_RECIBIDO
Mientras esta pendiente, el repuesto ya resta en la sede que sale pero aun no suma en la que llega.
INVENTARIO (vista)
-
Modificacion
---------------------
El traslado lo recibe el gerente de la sede que llega; lo cancela el gerente de cualquiera de las dos sedes.
SV_TRASLADOS.up (componente)
Solo se modifican los traslados pendientes, y de ellos solo cambia el estado (P a R o P a C).
Al recibir el traslado la fecha de recibido es la de hoy si no se indica, y no puede ser futura;
solo los recibidos tienen fecha de recibido.
tg_1_TRASLADOS_bu (tg.restringe, tg.automatiza), CK_TRASLADOS_ESTADO_FECHA_RECIBIDO, CK_TRASLADOS_FECHAS
Al recibirse, el repuesto suma en la sede que llega; al cancelarse, la sede que sale lo recupera.
INVENTARIO (vista)
-
Eliminacion
-------------------
Los traslados no se eliminan; uno que ya no se necesita o que se registro mal se cancela.
SV_TRASLADOS.de (componente), tg_1_TRASLADOS_bd (tg.restringe) */

--Pruebas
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

/* CRUD de ORDENES

COMO gerente
QUIERO cerrar una orden de servicio de mi sede, cobrarla y dejar sus garantias
PARA PODER entregar el vehiculo y atender despues cualquier reclamo
-
Adicion
------------
Se debe asignar automaticamente la fecha del consumo (hoy), el numero (G##) y el estado (vigente) de la garantia,
y el numero (M##) y la fecha (hoy) del movimiento del cobro.
SQ_GARANTIAS_numero, SQ_MOVIMIENTOS_numero y valores por omision de fecha_uso, estado y numero de garantias,
y de numero y fecha de movimientos
El tecnico asignado o el gerente de la sede registran los consumos de repuestos del trabajo; un repuesto aparece
una sola vez por detalle y la cantidad debe ser mayor a cero.
SV_SERVICIOS.ad_consumo (componente), PK_CONSUMOS, FK_CONSUMOS_REPUESTO, FK_CONSUMOS_DETALLE_ORDEN, CK_CONSUMOS_CANTIDAD
Los consumos solo se registran en detalles en proceso y si la sede tiene existencias.
tg_1_CONSUMOS_bi, tg_2_CONSUMOS_bi
Al finalizar un detalle se genera sola su garantia (si el servicio del catalogo tiene plantilla):
empieza el dia que termina el detalle, dura los meses de la plantilla, guarda el kilometraje
del vehiculo y las piezas consumidas en el detalle. Cada detalle tiene a lo sumo una garantia.
tg_1_DETALLE_ORDENES_au (tg.automatiza), CK_CATALOGO_SERVICIOS_GARANTIA, CK_GARANTIAS_CONDICIONES,
CK_GARANTIAS_KM_INICIO, UK_GARANTIAS_DETALLE_ORDEN, FK_GARANTIAS_DETALLE_ORDEN
Al cerrar la orden se genera un cobro pendiente por el valor total (detalles no cancelados y repuestos consumidos).
SV_SERVICIOS.up_cierre (componente), UK_COBROS_ORDEN, FK_COBROS_MOVIMIENTO, FK_COBROS_ORDEN
-
Modificacion
---------------------
Solo se cierran las ordenes en proceso de la sede del empleado, con todos sus detalles finalizados o cancelados
y al menos uno finalizado.
SV_SERVICIOS.up_cierre (componente), tg_1_SERVICIOS_bu (tg.restringe)
Mientras el detalle esta en proceso, de un consumo solo se corrige la cantidad.
SV_SERVICIOS.up_consumo (componente), tg_1_CONSUMOS_bu (tg.restringe)
El cobro pendiente se paga una sola vez.
SV_SERVICIOS.up_cobro (componente)
De una garantia solo cambia el estado y solo si esta vigente: se reclama si cubre hoy, se anula o se vence.
tg_1_GARANTIAS_bu (tg.restringe), SV_SERVICIOS.up_garantia, SV_SERVICIOS.up_vencidas (componente)
-
Eliminacion
-------------------
Los consumos los quita el tecnico asignado o el gerente, y solo de detalles en proceso.
SV_SERVICIOS.de_consumo (componente), tg_1_CONSUMOS_bd (tg.restringe)
Las garantias no se eliminan.
tg_1_GARANTIAS_bd (tg.restringe)
-
Consulta
-------------------
Que cubre cada garantia vigente de una orden cerrada y si cubre hoy (fecha y kilometraje).
COBERTURA_GARANTIAS (vista), SV_SERVICIOS.co_garantias (componente) */

--Pruebas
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
