# 🥖 M.I.G.A. — Módulo Integral de Gestión Alimentaria

**Plataforma para gestionar la alimentación del hogar de forma responsable, organizada, saludable y sostenible, conectando al usuario con el comercio local.**

> Proyecto Intermodular · 2.º DAM · IES San Vicente · Curso 2026/2027

---

## 📌 Descripción

M.I.G.A. está formado por dos aplicaciones conectadas a una misma API y base de datos:

- 📱 **App móvil (consumidores):** despensa con control de caducidades, recetas y menú semanal, lista de la compra automática y pedidos a comercios de la zona.
- 🖥️ **App de escritorio (comercios):** catálogo con precios, ofertas y existencias, gestión de pedidos recibidos con resguardo en PDF y ficha de clientes. El administrador valida los comercios desde esta misma app.

---

## 👥 Equipo

| Integrante | Rol |
|---|---|
| Iván Asensi Torrecillas | [Rol] |
| Nerea Sánchez Tendero | [Rol] |
| Valeriy Khokhlov Kudriavykh | [Rol] |

---

## 🛠️ Stack tecnológico

| Capa | Tecnologías | Módulo |
|---|---|---|
| App de escritorio (comercios) | C# · .NET 10 · WPF · XAML · MVVM | DI |
| App móvil (consumidores) | Kotlin · Jetpack Compose · Android 8.0+ | PMDM |
| Backend y servicios | ASP.NET Core Web API (.NET 10) · JWT | PSP |
| Base de datos y ORM | PostgreSQL 18 · Entity Framework Core 10 · Npgsql | AD |
| Gestión comercial (opcional) | Odoo | SGE |
| Gestión y diseño | Git · GitHub · GitHub Projects · Figma | Transversal |

---

## 📄 Documentación

| Entregable | Enlace |
|---|---|
| Memoria técnica (cap. 3 y 4) | [docs/memoria](docs/memoria) |
| Análisis del sistema | [docs/analisis](docs/analisis) |
| Diseño (arquitectura, datos, UML, API) | [docs/diseno](docs/diseno) |
| Esquema SQL | [docs/database/schema.sql](docs/database/schema.sql) |
| Prototipo interactivo | [Figma](https://www.figma.com/design/QUSiFxdFYDoGuDzL3rjvwC) |

---

## 🌿 Flujo de ramas

- `main` → versión estable de cada entrega. Protegida: solo se actualiza mediante Pull Request.
- `develop` → rama de integración.
- `feature/<tarea>` · `docs/<tarea>` · `fix/<tarea>` → una rama por issue, se fusiona en `develop` mediante Pull Request con `Closes #N`.

Los commits siguen **Conventional Commits** (`feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`).

---

## 📋 Gestión del proyecto

- **Tablero Kanban:** [Tablero de Desarrollo - M.I.G.A.](https://github.com/users/vkiter/projects/3)
- **Issues:** tareas por bloque e historias de usuario con criterios de aceptación (Dado–Cuando–Entonces).
- **Milestones:** una por bloque de entrega y por sprint.
