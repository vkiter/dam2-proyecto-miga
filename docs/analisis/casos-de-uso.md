## 3.3. Casos de uso del flujo principal e historias de usuario

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #4

El análisis del comportamiento se concentra en el circuito de valor del MVP (*Core Value Journey*): el usuario accede, el consumidor obtiene su lista de la compra, localiza un comercio y le envía un pedido, y el comerciante lo gestiona y emite el resguardo. La Figura 3.2 muestra los cinco casos de uso troncales en notación UML \[18\]; CU-04 es el caso nuclear del sistema. La gestión de la despensa, las recetas y el catálogo son operaciones CRUD que se cubren con las historias de usuario del apartado 3.3.2.

![fig3-2-casos-de-uso.png](img/fig3-2-casos-de-uso.png)

Figura 3.2. Diagrama de casos de uso del flujo principal del MVP

### 3.3.1. Especificación de los casos de uso

<table>
<colgroup>
<col style="width: 22%" />
<col style="width: 77%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Campo</strong></th>
<th><strong>Especificación</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>ID</strong></td>
<td><strong>CU-01</strong></td>
</tr>
<tr class="even">
<td><strong>Nombre</strong></td>
<td>Iniciar sesión con control de acceso por rol</td>
</tr>
<tr class="odd">
<td><strong>Actor principal</strong></td>
<td>Consumidor, comerciante o administrador</td>
</tr>
<tr class="even">
<td><strong>Precondiciones</strong></td>
<td>El usuario tiene una cuenta registrada y activa, y el dispositivo dispone de conexión.</td>
</tr>
<tr class="odd">
<td><strong>Flujo principal</strong></td>
<td><p>1. El usuario abre la aplicación e introduce su email y contraseña.</p>
<p>2. La aplicación valida que los campos no están vacíos y que el email tiene un formato correcto.</p>
<p>3. La aplicación envía las credenciales a la API.</p>
<p>4. El sistema comprueba la contraseña contra el hash almacenado y que la cuenta está activa.</p>
<p>5. El sistema comprueba que el rol corresponde a la aplicación desde la que se accede.</p>
<p>6. El sistema devuelve un token con validez de 60 minutos que incluye el rol.</p>
<p>7. La aplicación guarda el token y muestra la pantalla inicial del rol.</p></td>
</tr>
<tr class="even">
<td><strong>Flujos alternativos</strong></td>
<td><p>2a. Campo vacío o email no válido: se marca el campo con el error y no se envía la petición.</p>
<p>4a. Credenciales incorrectas: se muestra «Email o contraseña incorrectos», sin indicar cuál de los dos falla.</p>
<p>4b. Cuenta desactivada: se informa de que la cuenta está desactivada y no se inicia la sesión.</p>
<p>5a. Rol no permitido en esa aplicación (p. ej., un comerciante en la app móvil): se rechaza el acceso indicando la aplicación correcta.</p>
<p>7a. Comerciante con comercio pendiente de validación: accede a su catálogo con un aviso de que no recibirá pedidos hasta la validación.</p></td>
</tr>
<tr class="odd">
<td><strong>Postcondiciones</strong></td>
<td>La sesión queda iniciada con un token válido y el usuario solo ve las opciones de su rol.</td>
</tr>
<tr class="even">
<td><strong>Requisitos vinculados</strong></td>
<td>RF-01, RF-13, RNF-03, RNF-04</td>
</tr>
</tbody>
</table>

Tabla 3.6. Caso de uso CU-01: Iniciar sesión con control de acceso por rol

<table>
<colgroup>
<col style="width: 22%" />
<col style="width: 77%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Campo</strong></th>
<th><strong>Especificación</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>ID</strong></td>
<td><strong>CU-02</strong></td>
</tr>
<tr class="even">
<td><strong>Nombre</strong></td>
<td>Generar y exportar la lista de la compra</td>
</tr>
<tr class="odd">
<td><strong>Actor principal</strong></td>
<td>Consumidor (actor secundario: sistema)</td>
</tr>
<tr class="even">
<td><strong>Precondiciones</strong></td>
<td>El consumidor ha iniciado sesión y tiene al menos una receta asignada en el menú de la semana.</td>
</tr>
<tr class="odd">
<td><strong>Flujo principal</strong></td>
<td><p>1. El consumidor abre «Lista de la compra» y pulsa «Generar desde el menú».</p>
<p>2. Selecciona la semana (por defecto, la actual).</p>
<p>3. El sistema suma las cantidades de los ingredientes de las recetas del menú, agrupadas por alimento.</p>
<p>4. El sistema descuenta las cantidades disponibles en la despensa que no están caducadas (RN-06, RN-08).</p>
<p>5. La aplicación muestra los alimentos con cantidad pendiente mayor que cero.</p>
<p>6. El consumidor ajusta la lista: añade artículos, cambia cantidades o elimina líneas, y la guarda.</p>
<p>7. El consumidor pulsa «Exportar» y elige PDF o texto.</p>
<p>8. La aplicación genera el documento y abre el menú «Compartir» de Android.</p></td>
</tr>
<tr class="even">
<td><strong>Flujos alternativos</strong></td>
<td><p>3a. Menú vacío: se avisa al consumidor y se ofrece acceso directo al planificador.</p>
<p>4a. La despensa cubre todos los ingredientes: se muestra «Tienes todo lo necesario para esta semana».</p>
<p>5a. Ya existía una lista con artículos añadidos a mano: se conservan y solo se recalculan los artículos automáticos.</p>
<p>8a. Error al generar el PDF: se ofrece exportar la lista como texto.</p></td>
</tr>
<tr class="odd">
<td><strong>Postcondiciones</strong></td>
<td>La lista queda guardada y, si se ha exportado, el documento se comparte con la aplicación elegida.</td>
</tr>
<tr class="even">
<td><strong>Requisitos vinculados</strong></td>
<td>RF-05, RF-06, RF-07, RN-06, RN-08</td>
</tr>
</tbody>
</table>

Tabla 3.7. Caso de uso CU-02: Generar y exportar la lista de la compra

<table>
<colgroup>
<col style="width: 22%" />
<col style="width: 77%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Campo</strong></th>
<th><strong>Especificación</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>ID</strong></td>
<td><strong>CU-03</strong></td>
</tr>
<tr class="even">
<td><strong>Nombre</strong></td>
<td>Localizar un comercio y consultar su catálogo</td>
</tr>
<tr class="odd">
<td><strong>Actor principal</strong></td>
<td>Consumidor</td>
</tr>
<tr class="even">
<td><strong>Precondiciones</strong></td>
<td>El consumidor ha iniciado sesión.</td>
</tr>
<tr class="odd">
<td><strong>Flujo principal</strong></td>
<td><p>1. El consumidor abre «Comercios».</p>
<p>2. La aplicación propone el código postal de su perfil.</p>
<p>3. El consumidor filtra por código postal o por localidad.</p>
<p>4. El sistema devuelve los comercios validados que cumplen el filtro, ordenados por nombre y paginados.</p>
<p>5. El consumidor selecciona un comercio.</p>
<p>6. La aplicación muestra el catálogo de productos activos con su precio vigente y destaca las ofertas.</p>
<p>7. El consumidor busca por nombre o filtra por categoría.</p></td>
</tr>
<tr class="even">
<td><strong>Flujos alternativos</strong></td>
<td><p>4a. No hay comercios en ese código postal: se informa y se propone buscar por localidad.</p>
<p>6a. Producto sin existencias: se muestra como «Agotado» y no puede añadirse al pedido.</p>
<p>7a. La búsqueda no devuelve resultados: se muestra un mensaje y se mantiene el filtro.</p></td>
</tr>
<tr class="odd">
<td><strong>Postcondiciones</strong></td>
<td>El consumidor dispone del catálogo del comercio y puede iniciar un pedido (CU-04).</td>
</tr>
<tr class="even">
<td><strong>Requisitos vinculados</strong></td>
<td>RF-08, RF-13, RNF-01, RN-04</td>
</tr>
</tbody>
</table>

Tabla 3.8. Caso de uso CU-03: Localizar un comercio y consultar su catálogo

<table>
<colgroup>
<col style="width: 22%" />
<col style="width: 77%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Campo</strong></th>
<th><strong>Especificación</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>ID</strong></td>
<td><strong>CU-04 (caso nuclear del MVP)</strong></td>
</tr>
<tr class="even">
<td><strong>Nombre</strong></td>
<td>Enviar un pedido a un comercio</td>
</tr>
<tr class="odd">
<td><strong>Actor principal</strong></td>
<td>Consumidor (actor secundario: sistema)</td>
</tr>
<tr class="even">
<td><strong>Precondiciones</strong></td>
<td>El consumidor ha iniciado sesión y ha seleccionado un comercio validado (CU-03).</td>
</tr>
<tr class="odd">
<td><strong>Flujo principal</strong></td>
<td><p>1. Desde la lista de la compra o desde el catálogo, el consumidor pulsa «Hacer pedido».</p>
<p>2. El sistema propone, para cada alimento de la lista, el producto equivalente del catálogo del comercio; el consumidor lo confirma o lo cambia.</p>
<p>3. El consumidor indica las cantidades.</p>
<p>4. La aplicación muestra el resumen: productos, precio vigente, subtotales, total y aviso de recogida en el establecimiento.</p>
<p>5. El consumidor confirma el pedido.</p>
<p>6. El sistema valida que el comercio está validado, que todos los productos son suyos y están activos, y que hay existencias suficientes.</p>
<p>7. El sistema registra el pedido y sus líneas en una única transacción, con estado «Pendiente» y el precio congelado en cada línea.</p>
<p>8. El sistema devuelve el código localizador del pedido.</p>
<p>9. La aplicación muestra la confirmación y marca como comprados los artículos correspondientes de la lista.</p></td>
</tr>
<tr class="even">
<td><strong>Flujos alternativos</strong></td>
<td><p>2a. Un alimento de la lista no tiene producto equivalente en el comercio: queda fuera del pedido y se avisa al consumidor.</p>
<p>6a. Existencias insuficientes: se indican las líneas afectadas; el consumidor ajusta las cantidades y vuelve al paso 5.</p>
<p>6b. El comercio se ha desactivado o algún producto se ha retirado: se cancela la operación y se informa al consumidor.</p>
<p>7a. Error durante la transacción: se deshace por completo (rollback), no queda ningún pedido registrado y se ofrece reintentar.</p>
<p>8a. Se pierde la conexión antes de recibir la respuesta: antes de reintentar, la aplicación consulta «Mis pedidos» para no duplicar el envío.</p></td>
</tr>
<tr class="odd">
<td><strong>Postcondiciones</strong></td>
<td>El pedido queda registrado en estado «Pendiente», es visible para el comerciante y el consumidor puede seguir su estado.</td>
</tr>
<tr class="even">
<td><strong>Requisitos vinculados</strong></td>
<td>RF-06, RF-09, RNF-01, RNF-05, RNF-08, RN-01, RN-03, RN-04, RN-09</td>
</tr>
</tbody>
</table>

Tabla 3.9. Caso de uso CU-04: Enviar un pedido a un comercio

<table>
<colgroup>
<col style="width: 22%" />
<col style="width: 77%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Campo</strong></th>
<th><strong>Especificación</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>ID</strong></td>
<td><strong>CU-05</strong></td>
</tr>
<tr class="even">
<td><strong>Nombre</strong></td>
<td>Gestionar un pedido recibido y emitir el resguardo</td>
</tr>
<tr class="odd">
<td><strong>Actor principal</strong></td>
<td>Comerciante</td>
</tr>
<tr class="even">
<td><strong>Precondiciones</strong></td>
<td>El comerciante ha iniciado sesión, su comercio está validado y ha recibido al menos un pedido.</td>
</tr>
<tr class="odd">
<td><strong>Flujo principal</strong></td>
<td><p>1. El comerciante abre «Pedidos».</p>
<p>2. La aplicación muestra los pedidos en una tabla con filtros por estado y fecha; los pendientes aparecen primero.</p>
<p>3. El comerciante selecciona un pedido y consulta el detalle: cliente, líneas y total.</p>
<p>4. Pulsa «Aceptar».</p>
<p>5. El sistema comprueba que la transición es válida y que hay existencias, las descuenta y actualiza el estado en una única transacción.</p>
<p>6. La tabla refleja el nuevo estado y el consumidor puede verlo en su aplicación.</p>
<p>7. El comerciante pulsa «Generar resguardo» y obtiene un PDF con el código, el cliente, las líneas, el total y la fecha, que puede previsualizar, guardar o imprimir.</p>
<p>8. Cuando el pedido está listo lo marca como «Preparado» y, tras la recogida, como «Entregado».</p></td>
</tr>
<tr class="even">
<td><strong>Flujos alternativos</strong></td>
<td><p>4a. El comerciante rechaza el pedido: debe indicar un motivo y el pedido pasa a «Rechazado»; el consumidor ve el motivo.</p>
<p>5a. Las existencias ya no son suficientes: no se acepta el pedido y se informa al comerciante, que puede rechazarlo o actualizar sus existencias.</p>
<p>5b. Transición no permitida (p. ej., de «Entregado» a «Pendiente»): los botones no válidos aparecen deshabilitados y, si la petición llega a la API, se rechaza.</p>
<p>5c. El pedido se ha modificado desde otro puesto: se avisa al comerciante y se recarga el pedido antes de continuar.</p></td>
</tr>
<tr class="odd">
<td><strong>Postcondiciones</strong></td>
<td>El pedido queda en su nuevo estado, las existencias se actualizan y, si se ha solicitado, se genera el resguardo en PDF.</td>
</tr>
<tr class="even">
<td><strong>Requisitos vinculados</strong></td>
<td>RF-10, RF-11, RF-12, RNF-05, RN-01, RN-02, RN-05</td>
</tr>
</tbody>
</table>

Tabla 3.10. Caso de uso CU-05: Gestionar un pedido recibido y emitir el resguardo
