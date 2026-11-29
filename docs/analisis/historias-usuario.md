### 3.3.2. Historias de usuario del backlog

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #5

Para poblar el backlog de GitHub Projects del Bloque 4 se definen las historias de usuario de la Tabla 3.11, con criterios de aceptación en formato *Dado–Cuando–Entonces* (*Given–When–Then*). Cada historia se registrará como una *issue* enlazada a su requisito.

<table style="width:100%;">
<colgroup>
<col style="width: 8%" />
<col style="width: 28%" />
<col style="width: 52%" />
<col style="width: 9%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>ID</strong></th>
<th><strong>Historia de usuario</strong></th>
<th><strong>Criterios de aceptación</strong></th>
<th><strong>RF</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>HU-01</strong></td>
<td>Como <strong>consumidor</strong>, quiero registrar los alimentos de mi despensa con su fecha de caducidad, para saber qué tengo en casa.</td>
<td><p>Dado un formulario con alimento, cantidad y fecha, cuando guardo con todos los campos válidos, entonces el producto aparece en la despensa.</p>
<p>Dado una cantidad negativa o una fecha vacía, cuando intento guardar, entonces se marca el campo y no se guarda.</p></td>
<td>RF-02</td>
</tr>
<tr class="even">
<td><strong>HU-02</strong></td>
<td>Como <strong>consumidor</strong>, quiero recibir avisos de lo que va a caducar, para consumirlo a tiempo.</td>
<td><p>Dado un producto que caduca en 3 días o menos, cuando abro la app, entonces aparece en «Caduca pronto».</p>
<p>Dado un producto con fecha pasada, entonces se muestra como caducado y no se descuenta en la lista.</p></td>
<td>RF-03</td>
</tr>
<tr class="odd">
<td><strong>HU-03</strong></td>
<td>Como <strong>consumidor</strong>, quiero asignar recetas a los días de la semana, para planificar mis comidas.</td>
<td><p>Dado el planificador semanal, cuando asigno una receta a un día y franja, entonces se guarda y se muestra en el calendario.</p>
<p>Dado un hueco ocupado, cuando asigno otra receta, entonces la nueva sustituye a la anterior.</p></td>
<td>RF-04, RF-05</td>
</tr>
<tr class="even">
<td><strong>HU-04</strong></td>
<td>Como <strong>consumidor</strong>, quiero generar la lista de la compra desde el menú, para no comprar lo que ya tengo.</td>
<td><p>Dado un menú con recetas y una despensa con alimentos, cuando genero la lista, entonces cada cantidad es la necesaria menos la disponible.</p>
<p>Dado la lista generada, cuando pulso «Exportar PDF», entonces se abre el menú «Compartir» con el documento.</p></td>
<td>RF-06, RF-07</td>
</tr>
<tr class="odd">
<td><strong>HU-05</strong></td>
<td>Como <strong>consumidor</strong>, quiero buscar comercios por mi código postal, para comprar cerca de casa.</td>
<td><p>Dado un código postal con comercios validados, cuando filtro, entonces veo solo esos comercios en menos de 500 ms.</p>
<p>Dado un comercio pendiente de validación, entonces no aparece en los resultados.</p></td>
<td>RF-08</td>
</tr>
<tr class="even">
<td><strong>HU-06</strong></td>
<td>Como <strong>consumidor</strong>, quiero convertir mi lista en un pedido a un comercio, para recogerlo sin hacer cola.</td>
<td><p>Dado un pedido con existencias suficientes, cuando confirmo, entonces recibo un código y el pedido queda «Pendiente».</p>
<p>Dado una línea sin existencias, cuando confirmo, entonces se marca la línea y no se registra el pedido.</p></td>
<td>RF-09</td>
</tr>
<tr class="odd">
<td><strong>HU-07</strong></td>
<td>Como <strong>comerciante</strong>, quiero ver y actualizar el estado de los pedidos recibidos, para prepararlos a tiempo.</td>
<td><p>Dado un pedido «Pendiente», cuando lo acepto, entonces pasa a «Aceptado» y se descuentan las existencias.</p>
<p>Dado un pedido que rechazo sin indicar motivo, entonces no se permite confirmar el rechazo.</p></td>
<td>RF-10</td>
</tr>
<tr class="even">
<td><strong>HU-08</strong></td>
<td>Como <strong>comerciante</strong>, quiero publicar mis productos con precio, oferta y existencias, para que los clientes los encuentren.</td>
<td><p>Dado un producto con oferta vigente, cuando un consumidor consulta el catálogo, entonces ve el precio de oferta.</p>
<p>Dado un producto con pedidos, cuando lo doy de baja, entonces queda inactivo y no se borra.</p></td>
<td>RF-11</td>
</tr>
<tr class="odd">
<td><strong>HU-09</strong></td>
<td>Como <strong>comerciante</strong>, quiero consultar la ficha de cada cliente, para conocer su historial de compras.</td>
<td><p>Dado un cliente con pedidos en mi comercio, cuando abro su ficha, entonces veo sus pedidos y el importe acumulado.</p>
<p>Dado un cliente sin pedidos en mi comercio, entonces no puedo acceder a su ficha.</p></td>
<td>RF-12</td>
</tr>
<tr class="even">
<td><strong>HU-10</strong></td>
<td>Como <strong>administrador</strong>, quiero validar los comercios registrados, para garantizar que el directorio es fiable.</td>
<td><p>Dado un comercio pendiente, cuando lo valido, entonces aparece en el directorio.</p>
<p>Dado una cuenta desactivada, cuando su titular intenta iniciar sesión, entonces se rechaza el acceso.</p></td>
<td>RF-13</td>
</tr>
</tbody>
</table>

Tabla 3.11. Historias de usuario con criterios de aceptación
