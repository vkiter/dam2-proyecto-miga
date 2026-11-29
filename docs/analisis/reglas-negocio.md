## 3.4. Reglas de negocio y restricciones de integridad del dominio

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #6

Las reglas de negocio son restricciones que el sistema hará cumplir siempre, tanto en la capa de servicios como, cuando es posible, en la propia base de datos. Se recogen en la Tabla 3.12; el ciclo de vida del pedido (RN-02) se representa en la Figura 3.3.

| **ID**    | **Regla de negocio**                                                                                                                                                                                        | **Nivel de aplicación**                                      | **Justificación**                                                   |
|-----------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------|---------------------------------------------------------------------|
| **RN-01** | Existencias: la cantidad pedida de cada producto no puede superar sus existencias. Las existencias se descuentan al aceptar el pedido y nunca pueden ser negativas.                                         | Servicio + BD (CHECK existencias ≥ 0)                        | Evita aceptar pedidos que el comercio no puede servir.              |
| **RN-02** | Ciclo de vida del pedido: solo se permiten las transiciones de la Figura 3.3; el rechazo exige motivo; «Entregado» y «Rechazado» son estados finales, y el consumidor no puede modificar un pedido enviado. | Servicio + BD (CHECK estado)                                 | Garantiza la trazabilidad del pedido entre ambas aplicaciones.      |
| **RN-03** | Precio congelado: cada línea guarda el precio vigente en el momento del envío (el de oferta si la fecha actual no supera oferta_hasta). Los cambios posteriores de precio no afectan a pedidos ya enviados. | Servicio + BD (precio_unitario NOT NULL)                     | El importe aceptado por el cliente no puede cambiar.                |
| **RN-04** | Un pedido se dirige a un único comercio validado y solo puede contener productos activos de ese comercio.                                                                                                   | Servicio + BD (claves foráneas NOT NULL)                     | Integridad referencial y coherencia del pedido.                     |
| **RN-05** | Borrado lógico: los usuarios, comercios y productos con pedidos asociados no se eliminan físicamente, sino que se desactivan; los pedidos nunca se eliminan.                                                | Persistencia (filtro global en EF Core + ON DELETE RESTRICT) | Conserva el historial de clientes y ventas.                         |
| **RN-06** | Caducidad: un producto de la despensa genera alerta cuando faltan 3 días o menos para su fecha de caducidad; los caducados se marcan y no se descuentan al calcular la lista de la compra.                  | Servicio (proceso diario)                                    | Reduce el desperdicio y evita contar alimentos no aprovechables.    |
| **RN-07** | Menú: cada consumidor puede tener como máximo una receta por fecha y franja (comida o cena).                                                                                                                | BD (UNIQUE usuario_id, fecha, franja)                        | Evita duplicados en la planificación.                               |
| **RN-08** | Lista de la compra: para cada alimento, cantidad a comprar = máx(0, cantidad necesaria según el menú − cantidad disponible en la despensa no caducada), expresada en la unidad del alimento.                | Servicio                                                     | Implementa la propuesta de valor «planificar, comprobar y comprar». |
| **RN-09** | El total del pedido se calcula siempre en el servidor como la suma de cantidad × precio unitario de sus líneas; la aplicación cliente no lo envía.                                                          | Servicio                                                     | Impide manipular importes desde el cliente.                         |
| **RN-10** | Unicidad: un email por cuenta, un único comercio por usuario comerciante y un CIF por comercio.                                                                                                             | BD (UNIQUE)                                                  | Evita cuentas y comercios duplicados.                               |

Tabla 3.12. Reglas de negocio del dominio

![fig3-3-estados-pedido.png](img/fig3-3-estados-pedido.png)

Figura 3.3. Diagrama de estados del pedido (RN-02)
