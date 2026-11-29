-- =====================================================================
-- M.I.G.A. - Módulo Integral de Gestión Alimentaria
-- Esquema relacional del MVP (PostgreSQL 18)
-- Generado a partir del diccionario de datos de la memoria técnica
-- (apartado 4.2, Tablas 4.3 a 4.14). Modelo normalizado en 3FN.
-- =====================================================================

BEGIN;

-- ---------------------------------------------------------------------
-- Núcleo común
-- ---------------------------------------------------------------------

-- Tabla 4.4. Cuentas de los tres roles
CREATE TABLE usuario (
    id             integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email          varchar(120) NOT NULL UNIQUE,
    password_hash  varchar(72)  NOT NULL,
    nombre         varchar(100) NOT NULL,
    rol            varchar(15)  NOT NULL
                   CHECK (rol IN ('consumidor', 'comerciante', 'administrador')),
    telefono       varchar(15),
    codigo_postal  char(5),
    activo         boolean      NOT NULL DEFAULT true,
    created_at     timestamptz  NOT NULL DEFAULT now()
);

-- Tabla 4.9. Catálogo común de alimentos genéricos
CREATE TABLE alimento (
    id         integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre     varchar(80) NOT NULL UNIQUE,
    categoria  varchar(40) NOT NULL,
    unidad     varchar(10) NOT NULL
);

-- ---------------------------------------------------------------------
-- Núcleo comercial
-- ---------------------------------------------------------------------

-- Tabla 4.5. Establecimiento asociado a un usuario comerciante
CREATE TABLE comercio (
    id             integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id     integer      NOT NULL UNIQUE
                   REFERENCES usuario (id) ON DELETE RESTRICT,
    nombre         varchar(120) NOT NULL,
    cif            varchar(9)   NOT NULL UNIQUE,
    direccion      varchar(200) NOT NULL,
    codigo_postal  char(5)      NOT NULL,
    localidad      varchar(80)  NOT NULL,
    telefono       varchar(15),
    estado         varchar(12)  NOT NULL DEFAULT 'pendiente'
                   CHECK (estado IN ('pendiente', 'validado', 'desactivado')),
    created_at     timestamptz  NOT NULL DEFAULT now()
);

-- Tabla 4.6. Producto del catálogo de un comercio
CREATE TABLE producto (
    id             integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comercio_id    integer       NOT NULL
                   REFERENCES comercio (id) ON DELETE RESTRICT,
    alimento_id    integer
                   REFERENCES alimento (id) ON DELETE SET NULL,
    nombre         varchar(120)  NOT NULL,
    categoria      varchar(40)   NOT NULL,
    unidad_venta   varchar(10)   NOT NULL,
    precio         numeric(10,2) NOT NULL CHECK (precio > 0),
    precio_oferta  numeric(10,2),
    oferta_hasta   date,
    existencias    numeric(10,3) NOT NULL CHECK (existencias >= 0),  -- RN-01
    activo         boolean       NOT NULL DEFAULT true,               -- RN-05
    updated_at     timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_producto_oferta CHECK (precio_oferta IS NULL OR precio_oferta < precio)
);

-- Tabla 4.7. Cabecera del pedido de un consumidor a un comercio
CREATE TABLE pedido (
    id              integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo          varchar(16)  NOT NULL UNIQUE,
    consumidor_id   integer      NOT NULL
                    REFERENCES usuario (id) ON DELETE RESTRICT,
    comercio_id     integer      NOT NULL
                    REFERENCES comercio (id) ON DELETE RESTRICT,     -- RN-04
    estado          varchar(10)  NOT NULL DEFAULT 'pendiente'
                    CHECK (estado IN ('pendiente', 'aceptado', 'preparado',
                                      'entregado', 'rechazado')),    -- RN-02
    motivo_rechazo  varchar(200),
    observaciones   varchar(300),
    created_at      timestamptz  NOT NULL DEFAULT now(),
    updated_at      timestamptz  NOT NULL DEFAULT now(),             -- control de concurrencia
    CONSTRAINT ck_pedido_motivo_rechazo
        CHECK (estado <> 'rechazado' OR motivo_rechazo IS NOT NULL)
);

-- Tabla 4.8. Línea de un pedido
CREATE TABLE linea_pedido (
    id               integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id        integer       NOT NULL
                     REFERENCES pedido (id) ON DELETE CASCADE,
    producto_id      integer       NOT NULL
                     REFERENCES producto (id) ON DELETE RESTRICT,
    cantidad         numeric(10,3) NOT NULL CHECK (cantidad > 0),
    precio_unitario  numeric(10,2) NOT NULL,                         -- RN-03 precio congelado
    CONSTRAINT uq_linea_pedido_producto UNIQUE (pedido_id, producto_id)
);

-- ---------------------------------------------------------------------
-- Núcleo doméstico
-- ---------------------------------------------------------------------

-- Tabla 4.10. Alimento disponible en la despensa de un consumidor
CREATE TABLE despensa_item (
    id               integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id       integer       NOT NULL
                     REFERENCES usuario (id) ON DELETE CASCADE,
    alimento_id      integer       NOT NULL
                     REFERENCES alimento (id) ON DELETE RESTRICT,
    cantidad         numeric(10,3) NOT NULL CHECK (cantidad > 0),
    fecha_caducidad  date,                                            -- RN-06
    created_at       timestamptz   NOT NULL DEFAULT now()
);

-- Tabla 4.11. Receta creada por un consumidor
CREATE TABLE receta (
    id           integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id   integer      NOT NULL
                 REFERENCES usuario (id) ON DELETE CASCADE,
    nombre       varchar(120) NOT NULL,
    raciones     smallint     NOT NULL CHECK (raciones > 0),
    elaboracion  text
);

-- Tabla 4.12. Ingredientes de cada receta
CREATE TABLE receta_ingrediente (
    receta_id    integer       NOT NULL
                 REFERENCES receta (id) ON DELETE CASCADE,
    alimento_id  integer       NOT NULL
                 REFERENCES alimento (id) ON DELETE RESTRICT,
    cantidad     numeric(10,3) NOT NULL CHECK (cantidad > 0),
    PRIMARY KEY (receta_id, alimento_id)
);

-- Tabla 4.13. Asignación de una receta a un día y franja del menú
CREATE TABLE menu_entrada (
    id          integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id  integer    NOT NULL
                REFERENCES usuario (id) ON DELETE CASCADE,
    fecha       date       NOT NULL,
    franja      varchar(6) NOT NULL CHECK (franja IN ('comida', 'cena')),
    receta_id   integer    NOT NULL
                REFERENCES receta (id) ON DELETE CASCADE,
    CONSTRAINT uq_menu_hueco UNIQUE (usuario_id, fecha, franja)       -- RN-07
);

-- Tabla 4.14. Artículo de la lista de la compra de un consumidor
CREATE TABLE lista_item (
    id           integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id   integer       NOT NULL
                 REFERENCES usuario (id) ON DELETE CASCADE,
    alimento_id  integer       NOT NULL
                 REFERENCES alimento (id) ON DELETE RESTRICT,
    cantidad     numeric(10,3) NOT NULL CHECK (cantidad > 0),         -- RN-08
    origen       varchar(10)   NOT NULL CHECK (origen IN ('automatico', 'manual')),
    comprado     boolean       NOT NULL DEFAULT false
);

-- ---------------------------------------------------------------------
-- Índices para las consultas frecuentes (RNF-01, apartado 4.2.2)
-- ---------------------------------------------------------------------
CREATE INDEX ix_producto_comercio_activo   ON producto (comercio_id, activo);
CREATE INDEX ix_pedido_comercio_estado     ON pedido (comercio_id, estado, created_at);
CREATE INDEX ix_pedido_consumidor          ON pedido (consumidor_id, created_at);
CREATE INDEX ix_despensa_usuario_caducidad ON despensa_item (usuario_id, fecha_caducidad);
CREATE INDEX ix_comercio_cp_estado         ON comercio (codigo_postal, estado);
CREATE INDEX ix_producto_nombre            ON producto (lower(nombre));
CREATE INDEX ix_alimento_nombre            ON alimento (lower(nombre));

COMMIT;
