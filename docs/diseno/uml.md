## 4.3. Diagramas UML del circuito crítico

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #9

### 4.3.1. Diagrama de clases del dominio

La Figura 4.3 representa las clases del modelo de dominio que se implementarán en la API. No se incluyen propiedades de infraestructura del ORM, sino los atributos y métodos de negocio: por ejemplo, Producto.PrecioVigente() aplica la oferta (RN-03), Pedido.CambiarEstado() solo admite las transiciones de la Figura 3.3 (RN-02) y DespensaItem.CaducaPronto() implementa RN-06. Siguiendo la notación UML \[18\], la relación entre Pedido y LineaPedido es de composición, porque las líneas no existen fuera de su pedido, y la de Comercio con Producto es de agregación.

![fig4-3-diagrama-clases.png](img/fig4-3-diagrama-clases.png)

Figura 4.3. Diagrama de clases del dominio del MVP

### 4.3.2. Diagramas de secuencia

La Figura 4.4 modela el caso nuclear CU-04 (enviar un pedido) atravesando todas las capas: pantalla de Compose, ViewModel, repositorio Retrofit, controlador y servicio de la API y DbContext de EF Core. El bloque alternativo recoge los tres desenlaces posibles: comercio o producto no disponible (409), existencias insuficientes (422) y registro correcto dentro de una transacción (201).

![fig4-4-secuencia-cu04.png](img/fig4-4-secuencia-cu04.png)

Figura 4.4. Diagrama de secuencia de CU-04: enviar un pedido

La Figura 4.5 muestra la contraparte en la app de escritorio (CU-05): el comerciante acepta el pedido desde la vista WPF, el ViewModel ejecuta el comando, la API valida la transición y descuenta existencias en una transacción y, opcionalmente, se genera el resguardo con QuestPDF.

![fig4-5-secuencia-cu05.png](img/fig4-5-secuencia-cu05.png)

Figura 4.5. Diagrama de secuencia de CU-05: aceptar un pedido y emitir el resguardo
