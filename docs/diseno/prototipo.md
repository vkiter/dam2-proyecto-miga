## 4.4. Prototipado interactivo: el recorrido de usuario en 5 pantallas

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #10

La interfaz se ha prototipado en Figma antes de escribir código XAML o Compose. El prototipo no es un conjunto de pantallas aisladas, sino el recorrido completo (*User Journey*) que permite al consumidor pasar de su menú a un pedido y al comerciante cerrar ese pedido, sin callejones sin salida.

**Enlace al prototipo interactivo:** https://www.figma.com/design/QUSiFxdFYDoGuDzL3rjvwC

El archivo contiene una sección con la guía de estilos (colección de variables de color «MIGA / Color») y los componentes reutilizables (botones primario, secundario y de peligro, campo de texto, insignias de estado y barra de navegación inferior), y las pantallas construidas a partir de instancias de esos componentes. En el modo *Prototype* hay dos flujos de inicio: «Consumidor · app móvil», que recorre P1 → P2 → P3 → P4 → confirmación del pedido y vuelta al inicio, y «Comerciante · app de escritorio», que parte de P5 y abre la previsualización del resguardo PDF como ventana superpuesta. La barra inferior permite volver a Inicio o a la Lista desde cualquier pantalla móvil.

### 4.4.1. Guía de estilos

La paleta se basa en los colores del logotipo de M.I.G.A. y se ha comprobado frente a WCAG 2.1 AA (RNF-02). La Tabla 4.15 indica el uso de cada color y su contraste.

| **Elemento**                     | **Valor**                                            | **Uso**                                                                   | **Contraste**                                             |
|----------------------------------|------------------------------------------------------|---------------------------------------------------------------------------|-----------------------------------------------------------|
| **Verde primario**               | \#2E7D32                                             | Botones primarios, barra superior, enlaces (texto blanco encima)          | 5,13:1 sobre blanco                                       |
| **Verde oscuro**                 | \#1B5E20                                             | Estado pulsado y títulos                                                  | 7,87:1 sobre blanco                                       |
| **Naranja de acento**            | \#F9A825                                             | Insignias de oferta y alertas «Caduca pronto», siempre con texto \#212121 | 8,17:1 con texto \#212121 (no se usa como color de texto) |
| **Rojo de error**                | \#C62828                                             | Mensajes de validación y estado caducado                                  | 5,62:1 sobre blanco                                       |
| **Texto principal / secundario** | \#212121 / \#616161                                  | Cuerpo de texto y etiquetas                                               | 16,1:1 / 6,19:1 sobre blanco                              |
| **Tipografía**                   | Roboto (Android y prototipo); Segoe UI en la app WPF | Cuerpo de 14–16 pt; títulos de 20–24 pt                                   | —                                                         |
| **Lienzos**                      | 1440 × 900 (escritorio) · 360 × 800 (móvil)          | Zonas táctiles mínimas de 48 dp; foco visible en escritorio               | —                                                         |

Tabla 4.15. Guía de estilos del prototipo

### 4.4.2. Mapa de navegación

La Figura 4.6 muestra la secuencia entre pantallas. Las cinco pantallas troncales (P1 a P5) forman el recorrido principal; las líneas discontinuas indican pantallas complementarias del prototipo (despensa, recetas y menú, catálogo y ficha de cliente) que no forman parte del recorrido mínimo.

![fig4-6-mapa-navegacion.png](img/fig4-6-mapa-navegacion.png)

Figura 4.6. Mapa de navegación del MVP

### 4.4.3. Especificación de las pantallas troncales

**Pantalla P1: Inicio de sesión**

![fig4-7-inicio-sesion.png](img/fig4-7-inicio-sesion.png)

Figura 4.7. Inicio de sesión (prototipo en Figma)

Pantalla de acceso común a ambas aplicaciones, con campos de email y contraseña, botón «Entrar» y enlace «Crear cuenta». Muestra la validación en tiempo real (campo obligatorio, formato de email) y un mensaje genérico ante credenciales incorrectas. Tras autenticar, deriva al usuario según su rol y rechaza los roles que no corresponden a esa aplicación.

Responde a CU-01 y a RF-01 y RNF-04. Los campos tienen etiqueta visible y nombre accesible, y el orden de tabulación es lógico (RNF-02).

**Pantalla P2: Inicio del consumidor**

![fig4-8-inicio-consumidor.png](img/fig4-8-inicio-consumidor.png)

Figura 4.8. Inicio del consumidor (prototipo en Figma)

Panel principal de la app móvil. Muestra en tarjetas los indicadores del día: productos que caducan pronto (con insignia naranja) y caducados, las recetas del menú de hoy y el estado del último pedido. Una barra de navegación inferior persistente da acceso a Despensa, Menú, Lista y Comercios.

Responde a RF-03 y RF-05 y sirve de punto de entrada a CU-02 y CU-03.

**Pantalla P3: Lista de la compra**

![fig4-9-lista-compra.png](img/fig4-9-lista-compra.png)

Figura 4.9. Lista de la compra (prototipo en Figma)

Muestra la lista generada desde el menú de la semana agrupada por categoría, con la cantidad que falta de cada alimento y una marca que distingue los artículos automáticos de los añadidos a mano. Permite editar cantidades, eliminar o añadir artículos, y ofrece dos acciones: «Exportar» (PDF o texto) y «Hacer pedido».

Responde a CU-02 y a RF-06 y RF-07; materializa la propuesta de valor «planificar, comprobar y comprar».

**Pantalla P4: Nuevo pedido**

![fig4-10-nuevo-pedido.png](img/fig4-10-nuevo-pedido.png)

Figura 4.10. Nuevo pedido (prototipo en Figma)

Formulario transaccional del caso nuclear. El consumidor elige el comercio (filtrado por su código postal), revisa los productos propuestos para cada alimento de la lista, ajusta cantidades y ve el resumen con precio vigente, ofertas, subtotales y total. Las líneas sin existencias se marcan en rojo con un mensaje explicativo. Al confirmar, una pantalla muestra el código del pedido y su estado «Pendiente».

Responde a CU-03 y CU-04 y a RF-08, RF-09 y RNF-08 (pedido en 4 pasos como máximo).

**Pantalla P5: Pedidos recibidos**

![fig4-11-pedidos-recibidos.png](img/fig4-11-pedidos-recibidos.png)

Figura 4.11. Pedidos recibidos (prototipo en Figma)

Pantalla de trabajo del comerciante en la app WPF. Un DataGrid lista los pedidos con búsqueda por cliente o código, filtros por estado y fecha, ordenación por columnas y paginación. Al seleccionar un pedido, el panel de detalle muestra cliente, líneas y total, y los botones de las transiciones permitidas (Aceptar, Rechazar, Preparado, Entregado). El botón «Generar resguardo» abre la previsualización del PDF, lo que cierra el ciclo de valor.

Responde a CU-05 y a RF-10, RF-12 y RNF-05; desde ella se accede al catálogo (RF-11) y a la ficha de cliente (RF-12).
