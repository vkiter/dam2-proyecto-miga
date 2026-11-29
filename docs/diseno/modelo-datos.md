## 4.2. Modelo de datos: esquema relacional normalizado (3FN)

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #8

El esquema se ha diseñado con el principio de economía técnica: solo se crean las tablas necesarias para los requisitos *Must Have*. Al tratarse de dos rebanadas verticales, el modelo se compone de dos núcleos que comparten la tabla usuario: el **núcleo comercial**, con 5 entidades (usuario, comercio, producto, pedido y linea_pedido), y el **núcleo doméstico**, con 6 entidades (alimento, despensa_item, receta, receta_ingrediente, menu_entrada y lista_item). En total son 11 tablas. La Figura 4.2 muestra el diagrama entidad-relación.

Los datos derivables no se almacenan, lo que evita redundancias: las alertas de caducidad se calculan comparando la fecha de caducidad con la fecha actual, el total del pedido es la suma de sus líneas y la ficha de cliente y su importe acumulado se obtienen mediante consultas sobre los pedidos.

![fig4-2-diagrama-er.png](img/fig4-2-diagrama-er.png)

Figura 4.2. Diagrama entidad-relación del MVP

La tabla **alimento** actúa como catálogo común de alimentos genéricos (p. ej., «Tomate», en kg). Es la pieza que conecta las dos rebanadas: las recetas, la despensa y la lista de la compra la referencian, lo que permite descontar cantidades (RN-08), y cada producto de un comercio puede asociarse a un alimento para proponerlo automáticamente al convertir la lista en un pedido (CU-04, paso 2).

### 4.2.1. Verificación de la normalización

- **Primera forma normal (1FN):** todos los atributos son atómicos. Los ingredientes de una receta no se guardan como texto ni como lista dentro de receta, sino en la tabla receta_ingrediente; las líneas del pedido están en linea_pedido.

- **Segunda forma normal (2FN):** en la única clave compuesta, receta_ingrediente (receta_id, alimento_id), el atributo cantidad depende de la clave completa. El resto de tablas tienen clave simple.

- **Tercera forma normal (3FN):** no hay dependencias transitivas entre atributos no clave. Los datos del comercio no se repiten en producto ni en pedido; la categoría y la unidad pertenecen a alimento y no se copian en despensa_item ni en lista_item. El campo linea_pedido.precio_unitario no es redundante con producto.precio: registra el precio pactado en un momento concreto (RN-03) y puede diferir del precio actual. En comercio, codigo_postal y localidad se guardan por separado porque en España no existe dependencia funcional entre ellos (un código postal puede abarcar varias localidades y viceversa).

### 4.2.2. Integridad referencial e índices

| **Relación (FK)**                                             | **ON DELETE** | **Motivo**                                                                     |
|---------------------------------------------------------------|---------------|--------------------------------------------------------------------------------|
| **comercio.usuario_id → usuario**                             | RESTRICT      | Los usuarios no se borran físicamente (RN-05).                                 |
| **producto.comercio_id → comercio**                           | RESTRICT      | Los productos con pedidos deben conservarse.                                   |
| **producto.alimento_id → alimento**                           | SET NULL      | La equivalencia con un alimento es opcional.                                   |
| **pedido.consumidor_id / pedido.comercio_id**                 | RESTRICT      | El historial de pedidos nunca se pierde.                                       |
| **linea_pedido.pedido_id → pedido**                           | CASCADE       | Las líneas no existen sin su pedido (los pedidos no se borran en la práctica). |
| **linea_pedido.producto_id → producto**                       | RESTRICT      | Un producto con ventas solo puede desactivarse.                                |
| **despensa_item, receta, menu_entrada, lista_item → usuario** | CASCADE       | Son datos privados del consumidor, sin valor para terceros.                    |
| **receta_ingrediente.receta_id → receta**                     | CASCADE       | Los ingredientes forman parte de la receta.                                    |
| **menu_entrada.receta_id → receta**                           | CASCADE       | Si se elimina una receta, desaparece del menú.                                 |
| **… .alimento_id → alimento (despensa, receta, lista)**       | RESTRICT      | No se puede eliminar un alimento en uso.                                       |

Tabla 4.3. Reglas de integridad referencial

Además de las claves primarias y únicas, se definen índices \[11\] para las consultas más frecuentes y así cumplir RNF-01: producto (comercio_id, activo), pedido (comercio_id, estado, created_at), pedido (consumidor_id, created_at), despensa_item (usuario_id, fecha_caducidad), comercio (codigo_postal, estado) y un índice sobre lower(nombre) en producto y alimento para la búsqueda por nombre.

### 4.2.3. Diccionario de datos

Las tablas siguientes describen cada entidad. Todas las claves primarias son integer GENERATED ALWAYS AS IDENTITY; los importes usan numeric(10,2) y las cantidades numeric(10,3). Los nombres siguen la convención snake_case de PostgreSQL \[11\], y el borrado lógico se implementa con filtros de consulta globales de EF Core \[10\].

| **Campo**         | **Tipo SQL** | **Restricciones**                                        | **Descripción**                                   |
|-------------------|--------------|----------------------------------------------------------|---------------------------------------------------|
| **id**            | integer      | PK                                                       | Identificador de la cuenta.                       |
| **email**         | varchar(120) | NOT NULL, UNIQUE                                         | Email de acceso (RN-10).                          |
| **password_hash** | varchar(72)  | NOT NULL                                                 | Hash bcrypt de la contraseña (RNF-03).            |
| **nombre**        | varchar(100) | NOT NULL                                                 | Nombre visible del usuario.                       |
| **rol**           | varchar(15)  | NOT NULL, CHECK (consumidor, comerciante, administrador) | Rol que determina la aplicación y los permisos.   |
| **telefono**      | varchar(15)  | NULL                                                     | Teléfono de contacto para el comercio.            |
| **codigo_postal** | char(5)      | NULL                                                     | Código postal por defecto para filtrar comercios. |
| **activo**        | boolean      | NOT NULL, DEFAULT true                                   | Borrado lógico de la cuenta (RN-05).              |
| **created_at**    | timestamptz  | NOT NULL, DEFAULT now()                                  | Fecha de alta.                                    |

Tabla 4.4. Diccionario de datos: tabla usuario — Cuentas de los tres roles.

| **Campo**         | **Tipo SQL** | **Restricciones**                                                       | **Descripción**                        |
|-------------------|--------------|-------------------------------------------------------------------------|----------------------------------------|
| **id**            | integer      | PK                                                                      | Identificador del comercio.            |
| **usuario_id**    | integer      | FK → usuario, NOT NULL, UNIQUE                                          | Comerciante titular (relación 1:1).    |
| **nombre**        | varchar(120) | NOT NULL                                                                | Nombre comercial.                      |
| **cif**           | varchar(9)   | NOT NULL, UNIQUE                                                        | CIF o NIF del titular (RN-10).         |
| **direccion**     | varchar(200) | NOT NULL                                                                | Dirección para la recogida de pedidos. |
| **codigo_postal** | char(5)      | NOT NULL                                                                | Código postal del establecimiento.     |
| **localidad**     | varchar(80)  | NOT NULL                                                                | Localidad del establecimiento.         |
| **telefono**      | varchar(15)  | NULL                                                                    | Teléfono del establecimiento.          |
| **estado**        | varchar(12)  | NOT NULL, DEFAULT 'pendiente', CHECK (pendiente, validado, desactivado) | Estado de validación (RF-13).          |
| **created_at**    | timestamptz  | NOT NULL, DEFAULT now()                                                 | Fecha de alta.                         |

Tabla 4.5. Diccionario de datos: tabla comercio — Establecimiento asociado a un usuario comerciante.

| **Campo**         | **Tipo SQL**  | **Restricciones**       | **Descripción**                                                 |
|-------------------|---------------|-------------------------|-----------------------------------------------------------------|
| **id**            | integer       | PK                      | Identificador del producto.                                     |
| **comercio_id**   | integer       | FK → comercio, NOT NULL | Comercio que lo ofrece.                                         |
| **alimento_id**   | integer       | FK → alimento, NULL     | Alimento genérico equivalente (para proponerlo desde la lista). |
| **nombre**        | varchar(120)  | NOT NULL                | Nombre comercial del producto.                                  |
| **categoria**     | varchar(40)   | NOT NULL                | Categoría para el filtro del catálogo.                          |
| **unidad_venta**  | varchar(10)   | NOT NULL                | Unidad de venta (kg, ud, l…).                                   |
| **precio**        | numeric(10,2) | NOT NULL, CHECK \> 0    | Precio por unidad de venta.                                     |
| **precio_oferta** | numeric(10,2) | NULL, CHECK \< precio   | Precio rebajado, si hay oferta.                                 |
| **oferta_hasta**  | date          | NULL                    | Último día de validez de la oferta.                             |
| **existencias**   | numeric(10,3) | NOT NULL, CHECK ≥ 0     | Existencias disponibles (RN-01).                                |
| **activo**        | boolean       | NOT NULL, DEFAULT true  | Borrado lógico (RN-05).                                         |
| **updated_at**    | timestamptz   | NOT NULL                | Última modificación (auditoría).                                |

Tabla 4.6. Diccionario de datos: tabla producto — Producto del catálogo de un comercio.

| **Campo**          | **Tipo SQL** | **Restricciones**                                                                           | **Descripción**                                                           |
|--------------------|--------------|---------------------------------------------------------------------------------------------|---------------------------------------------------------------------------|
| **id**             | integer      | PK                                                                                          | Identificador interno.                                                    |
| **codigo**         | varchar(16)  | NOT NULL, UNIQUE                                                                            | Localizador visible (p. ej., MIGA-2027-0042).                             |
| **consumidor_id**  | integer      | FK → usuario, NOT NULL                                                                      | Consumidor que realiza el pedido.                                         |
| **comercio_id**    | integer      | FK → comercio, NOT NULL                                                                     | Comercio que lo recibe (RN-04).                                           |
| **estado**         | varchar(10)  | NOT NULL, DEFAULT 'pendiente', CHECK (pendiente, aceptado, preparado, entregado, rechazado) | Estado del ciclo de vida (RN-02).                                         |
| **motivo_rechazo** | varchar(200) | NULL; obligatorio si estado = rechazado (CHECK)                                             | Motivo indicado por el comerciante.                                       |
| **observaciones**  | varchar(300) | NULL                                                                                        | Comentario del consumidor.                                                |
| **created_at**     | timestamptz  | NOT NULL, DEFAULT now()                                                                     | Fecha de envío.                                                           |
| **updated_at**     | timestamptz  | NOT NULL                                                                                    | Último cambio de estado; se usa como control de concurrencia (CU-05, 5c). |

Tabla 4.7. Diccionario de datos: tabla pedido — Cabecera del pedido de un consumidor a un comercio.

| **Campo**           | **Tipo SQL**  | **Restricciones**               | **Descripción**                                   |
|---------------------|---------------|---------------------------------|---------------------------------------------------|
| **id**              | integer       | PK                              | Identificador de la línea.                        |
| **pedido_id**       | integer       | FK → pedido, NOT NULL           | Pedido al que pertenece.                          |
| **producto_id**     | integer       | FK → producto, NOT NULL         | Producto pedido.                                  |
| **cantidad**        | numeric(10,3) | NOT NULL, CHECK \> 0            | Cantidad solicitada.                              |
| **precio_unitario** | numeric(10,2) | NOT NULL                        | Precio congelado en el momento del envío (RN-03). |
|                     |               | UNIQUE (pedido_id, producto_id) | Un producto aparece una sola vez por pedido.      |

Tabla 4.8. Diccionario de datos: tabla linea_pedido — Línea de un pedido.

| **Campo**     | **Tipo SQL** | **Restricciones** | **Descripción**                                          |
|---------------|--------------|-------------------|----------------------------------------------------------|
| **id**        | integer      | PK                | Identificador del alimento.                              |
| **nombre**    | varchar(80)  | NOT NULL, UNIQUE  | Nombre genérico (p. ej., «Tomate»).                      |
| **categoria** | varchar(40)  | NOT NULL          | Categoría (fruta, lácteos, carne…).                      |
| **unidad**    | varchar(10)  | NOT NULL          | Unidad de referencia para sumar y descontar (g, ml, ud). |

Tabla 4.9. Diccionario de datos: tabla alimento — Catálogo común de alimentos genéricos.

| **Campo**           | **Tipo SQL**  | **Restricciones**       | **Descripción**                                       |
|---------------------|---------------|-------------------------|-------------------------------------------------------|
| **id**              | integer       | PK                      | Identificador.                                        |
| **usuario_id**      | integer       | FK → usuario, NOT NULL  | Propietario de la despensa.                           |
| **alimento_id**     | integer       | FK → alimento, NOT NULL | Alimento almacenado.                                  |
| **cantidad**        | numeric(10,3) | NOT NULL, CHECK \> 0    | Cantidad en la unidad del alimento.                   |
| **fecha_caducidad** | date          | NULL                    | Fecha de caducidad; NULL para no perecederos (RN-06). |
| **created_at**      | timestamptz   | NOT NULL, DEFAULT now() | Fecha de registro.                                    |

Tabla 4.10. Diccionario de datos: tabla despensa_item — Alimento disponible en la despensa de un consumidor.

| **Campo**       | **Tipo SQL** | **Restricciones**      | **Descripción**       |
|-----------------|--------------|------------------------|-----------------------|
| **id**          | integer      | PK                     | Identificador.        |
| **usuario_id**  | integer      | FK → usuario, NOT NULL | Autor de la receta.   |
| **nombre**      | varchar(120) | NOT NULL               | Nombre de la receta.  |
| **raciones**    | smallint     | NOT NULL, CHECK \> 0   | Número de raciones.   |
| **elaboracion** | text         | NULL                   | Pasos de elaboración. |

Tabla 4.11. Diccionario de datos: tabla receta — Receta creada por un consumidor.

| **Campo**       | **Tipo SQL**  | **Restricciones**    | **Descripción**                          |
|-----------------|---------------|----------------------|------------------------------------------|
| **receta_id**   | integer       | PK, FK → receta      | Receta.                                  |
| **alimento_id** | integer       | PK, FK → alimento    | Ingrediente.                             |
| **cantidad**    | numeric(10,3) | NOT NULL, CHECK \> 0 | Cantidad para las raciones de la receta. |

Tabla 4.12. Diccionario de datos: tabla receta_ingrediente — Ingredientes de cada receta.

| **Campo**      | **Tipo SQL** | **Restricciones**                  | **Descripción**               |
|----------------|--------------|------------------------------------|-------------------------------|
| **id**         | integer      | PK                                 | Identificador.                |
| **usuario_id** | integer      | FK → usuario, NOT NULL             | Consumidor.                   |
| **fecha**      | date         | NOT NULL                           | Día planificado.              |
| **franja**     | varchar(6)   | NOT NULL, CHECK (comida, cena)     | Franja del día.               |
| **receta_id**  | integer      | FK → receta, NOT NULL              | Receta asignada.              |
|                |              | UNIQUE (usuario_id, fecha, franja) | Una receta por hueco (RN-07). |

Tabla 4.13. Diccionario de datos: tabla menu_entrada — Asignación de una receta a un día y franja del menú.

| **Campo**       | **Tipo SQL**  | **Restricciones**                    | **Descripción**                                     |
|-----------------|---------------|--------------------------------------|-----------------------------------------------------|
| **id**          | integer       | PK                                   | Identificador.                                      |
| **usuario_id**  | integer       | FK → usuario, NOT NULL               | Consumidor.                                         |
| **alimento_id** | integer       | FK → alimento, NOT NULL              | Alimento que se debe comprar.                       |
| **cantidad**    | numeric(10,3) | NOT NULL, CHECK \> 0                 | Cantidad pendiente (RN-08).                         |
| **origen**      | varchar(10)   | NOT NULL, CHECK (automatico, manual) | Si procede del menú o se añadió a mano (CU-02, 5a). |
| **comprado**    | boolean       | NOT NULL, DEFAULT false              | Se marca al incluirlo en un pedido o a mano.        |

Tabla 4.14. Diccionario de datos: tabla lista_item — Artículo de la lista de la compra de un consumidor.
