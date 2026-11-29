## 3.2. Actores del sistema y roles de usuario en el MVP

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #3

Para no complicar la capa de seguridad, los actores se limitan a los roles imprescindibles para operar el ciclo principal: el **consumidor**, que usa la app móvil; el **comerciante**, que usa la app de escritorio, y el **administrador**, que supervisa la plataforma desde la app de escritorio. A ellos se suma el propio **sistema** como actor secundario, encargado de los procesos automáticos. La Figura 3.1 muestra cómo se relacionan con los componentes del sistema.

El administrador se incluye en el MVP porque garantiza la fiabilidad del directorio: un comercio registrado no aparece ante los consumidores ni puede recibir pedidos hasta que el administrador valida su alta, y las cuentas que hagan un uso indebido pueden desactivarse. Las cuentas de consumidor y de comerciante se crean mediante registro; las de administrador no pueden crearse desde la aplicación y se dan de alta al desplegar el sistema.

![fig3-1-actores.png](img/fig3-1-actores.png)

Figura 3.1. Actores del sistema en el MVP

La Tabla 3.3 describe cada actor, la aplicación que utiliza, su propósito y los requisitos en los que interviene.

| **Actor**         | **Tipo**   | **Aplicación**            | **Propósito en el negocio**                                                                                                                                                                                 | **Requisitos**               |
|-------------------|------------|---------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------|
| **Consumidor**    | Principal  | App móvil Android         | Persona que organiza la alimentación de su hogar: controla la despensa y las caducidades, crea recetas, planifica el menú semanal, genera la lista de la compra y hace pedidos a comercios cercanos.        | RF-01 a RF-09, RF-14, RF-16  |
| **Comerciante**   | Principal  | App de escritorio Windows | Responsable de un pequeño comercio o productor local. Publica su catálogo con precios, ofertas y existencias, gestiona los pedidos recibidos y consulta la ficha de sus clientes.                           | RF-01, RF-10 a RF-12, RF-15  |
| **Administrador** | Principal  | App de escritorio Windows | Responsable de la plataforma. Valida el alta de los comercios, consulta las cuentas y desactiva las que incumplen las normas de uso.                                                                        | RF-01, RF-13                 |
| **Sistema**       | Secundario | API REST                  | Ejecuta los procesos sin intervención del usuario: revisa a diario las caducidades, calcula la lista de la compra, comprueba token y rol en cada petición y registra los pedidos dentro de una transacción. | RF-03, RF-06, RNF-04, RNF-05 |

Tabla 3.3. Actores del sistema

### 3.2.1. Matriz de permisos

La Tabla 3.4 indica las operaciones permitidas a cada actor sobre las entidades del MVP. Notación: L (lectura), C (creación), M (modificación), E (eliminación), D (desactivación o borrado lógico) y — (sin acceso).

| **Entidad**                        | **Consumidor**         | **Comerciante**                         | **Administrador**                 | **Sistema**                    |
|------------------------------------|------------------------|-----------------------------------------|-----------------------------------|--------------------------------|
| **Cuenta de usuario**              | C, L, M, D (la propia) | C, L, M, D (la propia)                  | L, D (todas); M (la propia)       | L (validación de credenciales) |
| **Comercio**                       | L (solo validados)     | C, L, M (el propio)                     | L, M (validación y desactivación) | —                              |
| **Producto de la despensa**        | C, L, M, E (propios)   | —                                       | —                                 | L (revisión de caducidades)    |
| **Alerta de caducidad**            | L (propias)            | —                                       | —                                 | C (cálculo diario)             |
| **Receta y menú semanal**          | C, L, M, E (propios)   | —                                       | —                                 | L (cálculo de la lista)        |
| **Lista de la compra**             | L, M, E (propia)       | —                                       | —                                 | C (generación automática)      |
| **Producto del catálogo y oferta** | L (solo activos)       | C, L, M, D (los suyos)                  | L                                 | —                              |
| **Pedido**                         | C, L (los suyos)       | L, M del estado (los recibidos)         | —                                 | Validación de la transacción   |
| **Ficha de cliente**               | —                      | L (clientes con pedidos en su comercio) | —                                 | —                              |

Tabla 3.4. Matriz de permisos por actor

### 3.2.2. Restricciones de seguridad

Siguiendo el principio de menor privilegio, cada actor accede únicamente a la información y las operaciones imprescindibles para su función. La Tabla 3.5 detalla las restricciones y cómo se aplican.

| **Actor**         | **Restricción**                                                                                                                              | **Cómo se aplica**                                                                                                                     | **Requisito**       |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------|---------------------|
| **Consumidor**    | Solo ve y modifica sus propios datos: despensa, recetas, menús, listas y pedidos.                                                            | La API obtiene el identificador del usuario del token, nunca de los datos que envía la app.                                            | RNF-04              |
|                   | No puede acceder a las funciones del comercio ni modificar un pedido ya enviado.                                                             | Los servicios del comerciante responden 403 ante un token de consumidor; el cambio de estado solo lo puede hacer el comercio receptor. | RF-01, RF-09, RF-10 |
|                   | Del catálogo solo ve productos activos de comercios validados.                                                                               | Las consultas del directorio filtran por estado del comercio y por producto activo.                                                    | RF-08, RF-13        |
| **Comerciante**   | Solo gestiona su catálogo y los pedidos dirigidos a su comercio.                                                                             | La API filtra por el comercio asociado al usuario del token.                                                                           | RNF-04              |
|                   | Su comercio no aparece ni recibe pedidos hasta que el administrador lo valida.                                                               | La API solo devuelve y acepta pedidos de comercios en estado validado.                                                                 | RF-08, RF-13        |
|                   | No accede a la despensa, recetas, menús ni listas de los consumidores; de sus clientes solo ve nombre, contacto e historial con su comercio. | No existen servicios de esas entidades para el rol; la ficha de cliente es un DTO reducido.                                            | RF-12, RNF-04       |
|                   | No puede borrar pedidos ni eliminar físicamente productos con pedidos asociados.                                                             | Borrado lógico de productos; los pedidos solo cambian de estado según la Figura 3.3.                                                   | RNF-05, RNF-06      |
| **Administrador** | No accede a los datos domésticos ni a los pedidos de los usuarios.                                                                           | No existen servicios de esas entidades para el rol administrador.                                                                      | RNF-04              |
|                   | No puede eliminar físicamente cuentas ni comercios, solo desactivarlos.                                                                      | Una cuenta desactivada no puede iniciar sesión; un comercio desactivado deja de aparecer.                                              | RF-13, RNF-06       |
|                   | Su cuenta no puede crearse desde la aplicación y solo accede desde escritorio.                                                               | Alta en el despliegue; el registro solo permite elegir consumidor o comerciante.                                                       | RF-01               |
| **Sistema**       | Las credenciales de la base de datos solo residen en la API; las contraseñas nunca se comparan en texto plano.                               | Los clientes solo se comunican con la API; la validación se hace contra el hash bcrypt.                                                | RNF-03, RNF-04      |

Tabla 3.5. Restricciones de seguridad por actor
