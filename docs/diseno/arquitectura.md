# 4. Capítulo 4: Diseño del sistema acotado al MVP

> Extraído de la memoria técnica de M.I.G.A. (Bloque 3). Issue relacionada: #7

Este capítulo traslada los requisitos *Must Have* y el flujo de valor del Capítulo 3 a una arquitectura concreta, un modelo relacional normalizado, los diagramas UML del circuito crítico, el prototipo de la interfaz y los contratos de la API. El objetivo es asegurar la viabilidad técnica del MVP: cada componente diseñado responde a un requisito y se implementará en los sprints del Bloque 4.

## 4.1. Arquitectura en capas y rebanadas verticales

M.I.G.A. sigue una **arquitectura en capas distribuida en tres niveles** \[19\]: dos clientes (la app Android y la app WPF), una API REST que concentra la lógica de negocio y el acceso a datos, y la base de datos PostgreSQL. A diferencia de una aplicación de escritorio aislada, aquí los repositorios y Entity Framework Core no residen en el cliente, sino en la API, porque la misma lógica debe servir a dos aplicaciones y las credenciales de la base de datos no pueden distribuirse en los dispositivos (RNF-04). La Figura 4.1 muestra las capas y su comunicación; cada capa solo se comunica con la inmediatamente inferior.

![fig4-1-arquitectura.png](img/fig4-1-arquitectura.png)

Figura 4.1. Arquitectura en capas de M.I.G.A.

| **Capa**                      | **Tecnología**                                               | **Responsabilidad en el MVP**                                                                                                                                        |
|-------------------------------|--------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Presentación (Android)**    | Kotlin · Jetpack Compose · MVVM · Retrofit                   | Pantallas del consumidor; los ViewModels exponen el estado con StateFlow y llaman a repositorios cliente que consumen la API.                                        |
| **Presentación (escritorio)** | C# · .NET 10 · WPF · XAML · CommunityToolkit.Mvvm · QuestPDF | Pantallas del comerciante y del administrador con MVVM estricto (Commands, ObservableCollection, INotifyDataErrorInfo); genera el resguardo PDF con QuestPDF \[15\]. |
| **Lógica de negocio**         | ASP.NET Core Web API · JWT                                   | Controladores REST, autenticación y autorización por rol, servicios que aplican las reglas RN-01 a RN-10 y validación de DTO.                                        |
| **Acceso a datos**            | Entity Framework Core 10 · Npgsql                            | Repositorios y Unit of Work \[19\], consultas LINQ, migraciones y transacciones explícitas.                                                                          |
| **Persistencia**              | PostgreSQL                                                   | Almacenamiento relacional con claves, restricciones CHECK/UNIQUE e índices.                                                                                          |

Tabla 4.1. Capas tecnológicas y responsabilidades

### 4.1.1. Justificación frente a otras alternativas

La Tabla 4.2 resume las alternativas arquitectónicas valoradas y el motivo por el que se han descartado para un proyecto de las dimensiones del ciclo.

| **Alternativa**                                                               | **Motivo del descarte**                                                                                                                                             |
|-------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Monolito sin capas (los clientes acceden directamente a la base de datos)** | Obligaría a incluir las credenciales en las aplicaciones, duplicaría la lógica en C# y en Kotlin y no permitiría controlar los permisos por rol en un único punto.  |
| **Microservicios**                                                            | Exige varios despliegues, comunicación entre servicios y gestión distribuida de transacciones; su complejidad no se justifica para dos clientes y un único dominio. |
| **Arquitectura hexagonal completa**                                           | Añade puertos y adaptadores que no aportan valor inmediato en un MVP; la separación en capas con interfaces ofrece una testabilidad suficiente.                     |
| **Backend como servicio (Supabase)**                                          | Descartado en el apartado 2.3.3: no permitiría desarrollar un servidor propio, contenido central del módulo de PSP.                                                 |

Tabla 4.2. Alternativas arquitectónicas descartadas

La arquitectura elegida aporta tres ventajas, en línea con los principios de separación en capas y dependencia de abstracciones descritos por Martin \[20\]: **separación de responsabilidades**, porque cada capa puede desarrollarse y probarse por separado; **testabilidad**, porque los servicios dependen de interfaces de repositorio que pueden simularse en pruebas unitarias, y **reparto del trabajo**, porque cada integrante del equipo puede trabajar en un cliente o en la API con un contrato común (apartado 4.5).

El desarrollo se organizará por **rebanadas verticales**: en lugar de terminar una capa completa antes de empezar la siguiente, cada sprint entrega funcionalidades que atraviesan todas las capas. La primera rebanada será el inicio de sesión y el envío de un pedido (CU-01 y CU-04), desde la pantalla de Compose hasta la tabla pedido; la segunda, la gestión del pedido en la app de escritorio (CU-05); y la tercera, la lista de la compra generada desde el menú (CU-02).
