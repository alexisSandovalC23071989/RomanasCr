# RomanasCR

Backend en desarrollo para gestionar productos e inventario por código de barras. El proyecto combina una API en C# con ASP.NET Core 8 y una base de datos en SQL Server. La lógica más avanzada está en los procedimientos almacenados de inventario.

## Cómo se registra una salida de inventario

El procedimiento [RegistrarMovimientoInventario](BD/dbo/Stored%20Procedures/RegistrarMovimientoInventario.sql) recibe el código de barras del producto, el tipo de movimiento y la cantidad. Si hay 3 unidades disponibles y se solicita una salida de 5, el procedimiento devuelve un error por inventario insuficiente. Si se solicita una salida de 2, descuenta las unidades y registra el movimiento en el historial dentro de la misma transacción.

## Estructura y avance

| Proyecto | Contenido |
|---|---|
| [BD](BD) | Tablas y procedimientos de SQL Server para productos, usuarios, inventario, promociones y proveedores. También incluye tablas de pedidos y carrito. |
| [Abstraciones](Abstraciones) | Modelos de solicitudes y respuestas, e interfaces para las capas de la aplicación. |
| [API](API) | Proyecto ASP.NET Core con controladores y Swagger configurado para desarrollo. El controlador de usuarios está pendiente de implementación. |
| [Flujo](Flujo) | Proyecto destinado a coordinar las operaciones de negocio. |
| [DA](DA) | Capa de acceso a datos. Los métodos de usuarios están definidos y pendientes de implementación. |

Para explorar el código, abrí [RomanasCR.sln](RomanasCR.sln). Podés empezar por la [consulta de un producto](BD/dbo/Stored%20Procedures/ObtenerProducto.sql) y seguir con el procedimiento de inventario para ver cómo se validan las salidas y se conserva el historial.

## Base de datos — SQL Server

RomanasCR es un sistema de comercio electrónico orientado a la venta de romanas y básculas. La base de datos `RomanasCr` centraliza clientes, productos, proveedores, inventario, promociones, carritos y pedidos.

**Estado del diseño:** 11 tablas de negocio, 39 procedimientos almacenados, 8 módulos y 11 llaves foráneas. Pruebas funcionales de Usuarios y Productos completadas según resultados reportados; los demás módulos están pendientes.

### Tecnologías

- SQL Server y T-SQL: almacenamiento relacional, procedimientos, restricciones y transacciones.
- SQL Server Management Studio (SSMS): administración y pruebas.
- Visual Studio: proyecto SQL.
- ASP.NET Core y Dapper: integración prevista con el backend.

### Modelo relacional

```mermaid
erDiagram
    Usuarios ||--o| Carritos : posee
    Usuarios ||--o{ Pedidos : realiza
    Carritos ||--o{ DetalleCarrito : contiene
    Pedidos ||--o{ DetallePedido : contiene
    Productos ||--o{ DetalleCarrito : seleccionado
    Productos ||--o{ DetallePedido : comprado
    Productos ||--o| Inventario : existencias
    Productos ||--o{ MovimientosInventario : movimientos
    Productos ||--o{ Promociones : descuentos
    Productos ||--o{ ProveedorProducto : vinculado
    Proveedores ||--o{ ProveedorProducto : abastece
```

Cada línea representa una llave foránea. Un producto puede tener muchos proveedores y un proveedor puede abastecer muchos productos gracias a la tabla intermedia ProveedorProducto.

### Tablas y responsabilidades

| Tabla | Llave primaria | Responsabilidad y relaciones |
|---|---|---|
| Usuarios | Id | Guarda nombre, teléfono, correo y campo de contraseña. Conecta al cliente con su carrito y pedidos. |
| Productos | CodigoBarra | Catálogo de romanas: descripción, marca, modelo, precio base, IVA e imagen. No almacena existencias directamente. |
| Inventario | Id | Guarda CantidadDisponible por producto. CodigoBarraProducto es FK y UNIQUE para garantizar un único saldo por producto. |
| MovimientosInventario | Id | Historial de entradas, salidas y ajustes con producto, cantidad, tipo y fecha. Explica cómo cambia el saldo. |
| Promociones | Id | Guarda descuentos porcentuales y fechas de vigencia por producto sin modificar su precio base. |
| Proveedores | Id | Guarda nombre, teléfono, correo y dirección del abastecedor. |
| ProveedorProducto | Id | Vincula IdProveedor y CodigoBarraProducto; evita asociaciones duplicadas mediante UNIQUE compuesto. |
| Carritos | Id | Encabezado del carrito. IdUsuario es FK y UNIQUE: como máximo un carrito por usuario. |
| DetalleCarrito | Id | Guarda productos y cantidades seleccionados; relaciona carrito y producto sin descontar existencias. |
| Pedidos | Id | Encabezado de compra: usuario, fecha, total y estado. Un usuario puede realizar múltiples pedidos. |
| DetallePedido | Id | Conserva productos comprados, cantidades, precio unitario, descuento monetario y subtotal por línea. |

Las diez tablas distintas de Productos usan GUID (UNIQUEIDENTIFIER). Las referencias a productos apuntan a Productos.CodigoBarra.

### Procedimientos almacenados

Los procedimientos encapsulan operaciones de lectura y escritura, validaciones y reglas de persistencia. Las descripciones corresponden al diseño; las firmas y cuerpos exactos deben verificarse contra el código publicado.

#### Usuarios (5)

| Procedimiento | Función |
|---|---|
| AgregarUsuario | Registra un usuario después de validar que su correo no esté duplicado. |
| ObtenerUsuarios | Consulta el listado de usuarios; verificar que no exponga contraseñas ni hashes. |
| ObtenerUsuario | Busca un usuario por Id. |
| EditarUsuario | Actualiza datos conservando Id y controlando correos duplicados. |
| EliminarUsuario | Elimina una cuenta si las referencias existentes lo permiten. |

#### Productos (5)

| Procedimiento | Función |
|---|---|
| AgregarProducto | Registra una romana con código único, precio e IVA válidos. |
| ObtenerProductos | Consulta el catálogo completo. |
| ObtenerProducto | Consulta un producto por código de barras. |
| EditarProducto | Actualiza atributos conservando el código. |
| EliminarProducto | Elimina un producto si no existen referencias que lo impidan. |

#### Inventario (5)

| Procedimiento | Función |
|---|---|
| RegistrarMovimientoInventario | Valida el movimiento, actualiza o crea el saldo y registra el historial dentro de una transacción. |
| ObtenerInventario | Consulta existencias con información del catálogo. |
| ObtenerInventarioProducto | Consulta el saldo de un producto específico. |
| ObtenerMovimientosInventario | Consulta el historial general. |
| ObtenerMovimientosPorProducto | Filtra movimientos por código de producto. |

Las entradas y ajustes positivos aumentan el saldo; las salidas y ajustes negativos lo reducen sin permitir existencias negativas. Ejemplo: entrada de 20, salida de 5, ajuste positivo de 3 y negativo de 2 dejan 16 unidades.

#### Promociones (5)

| Procedimiento | Función |
|---|---|
| AgregarPromocion | Registra descuento y vigencia validando producto, porcentaje y fechas. |
| ObtenerPromociones | Consulta promociones, producto y precio descontado. |
| ObtenerPromocion | Busca una promoción por Id. |
| EditarPromocion | Modifica datos conservando las validaciones. |
| EliminarPromocion | Elimina la promoción sin eliminar el producto. |

#### Proveedores (5)

| Procedimiento | Función |
|---|---|
| AgregarProveedor | Registra un proveedor, valida datos obligatorios y controla correos duplicados según diseño. |
| ObtenerProveedores | Consulta el directorio de proveedores. |
| ObtenerProveedor | Busca un proveedor por Id. |
| EditarProveedor | Actualiza datos de contacto y valida duplicados. |
| EliminarProveedor | Elimina un proveedor sin asociaciones que impidan su eliminación. |

#### ProveedorProducto (4)

| Procedimiento | Función |
|---|---|
| AgregarProveedorProducto | Vincula proveedor y producto existentes sin duplicar la pareja. |
| ObtenerProveedoresProductos | Consulta asociaciones mediante JOIN con ambos catálogos. |
| ObtenerProveedorProducto | Busca una asociación por Id. |
| EliminarProveedorProducto | Elimina únicamente el vínculo, no el proveedor ni el producto. |

#### Carrito de compras (5)

| Procedimiento | Función |
|---|---|
| AgregarProductoCarrito | Crea el carrito si falta, agrega o acumula cantidades y valida existencias. |
| ObtenerCarrito | Consulta líneas, cantidades, precio y subtotal base. |
| ActualizarProductoCarrito | Reemplaza la cantidad de una línea y valida existencias. |
| EliminarProductoCarrito | Elimina una línea sin modificar inventario. |
| VaciarCarrito | Elimina todas las líneas conservando el encabezado. |

#### Pedidos (5)

| Procedimiento | Función |
|---|---|
| AgregarPedido | Valida carrito, calcula descuentos e IVA, descuenta stock, registra pedido, detalles y salidas y vacía carrito en una transacción. |
| ObtenerPedidos | Consulta encabezados junto con información del usuario. |
| ObtenerPedido | Devuelve encabezado y detalles en dos conjuntos de resultados. |
| ActualizarEstadoPedido | Controla transiciones válidas del estado. |
| CancelarPedido | Cancela un pedido pendiente, restaura existencias y registra entradas en una transacción. |

### Flujo de una compra

```mermaid
flowchart TD
    A[Registrar usuario y producto] --> B[Vincular proveedor y registrar inventario]
    B --> C[Registrar promoción si aplica]
    C --> D[Agregar productos al carrito]
    D --> E[AgregarPedido: validar y calcular total]
    E --> F[Descontar stock y registrar pedido, detalles y salidas]
    F --> G[Vaciar carrito y confirmar transacción]
    G --> H[Pedido Pendiente]
    H --> I[Pagado tras confirmación confiable]
    I --> J[Enviado]
    J --> K[Entregado]
    H --> L[CancelarPedido]
    L --> M[Restaurar stock y marcar Cancelado]
```

Ejemplo: dos romanas de ₡25.000 cada una, con descuento vigente del 10% e IVA del 13%.

| Concepto | Importe |
|---|---:|
| Precio base | ₡50.000 |
| Descuento | −₡5.000 |
| Base gravable | ₡45.000 |
| IVA | ₡5.850 |
| Total | **₡50.850** |

El stock se descuenta al crear el pedido pendiente, no al agregar productos al carrito. Si se cancela mientras está pendiente, se restauran existencias. El diseño selecciona el mayor descuento vigente sin acumular promociones. La integración real de pagos todavía está pendiente.

### Integridad y transacciones

| Mecanismo | Cantidad | Propósito |
|---|---:|---|
| PRIMARY KEY | 11 | Identificar registros. |
| FOREIGN KEY | 11 | Mantener referencias válidas. |
| UNIQUE | 5 | Evitar correos y asociaciones duplicados y múltiples saldos o carritos por entidad. |
| CHECK | 13 | Validar cantidades, precios, porcentajes, tipos de movimiento y fechas. |
| DEFAULT | 15 | Generar GUID, fechas, saldos, descuentos y estado inicial. |

BEGIN TRANSACTION inicia una unidad de trabajo, COMMIT confirma, ROLLBACK revierte y TRY/CATCH y THROW gestionan errores. Los bloqueos y actualizaciones condicionadas por saldo buscan evitar ventas simultáneas que excedan existencias; sus pruebas de concurrencia siguen pendientes.

### Estado de las pruebas

| Módulo | Estado |
|---|---|
| Usuarios | Completado: 7 pruebas exitosas reportadas |
| Productos | Completado: 9 pruebas exitosas reportadas |
| Inventario | Pendiente |
| Promociones | Pendiente |
| Proveedores | Pendiente |
| ProveedorProducto | Pendiente |
| Carrito | Pendiente |
| Pedidos | Pendiente |

**Avance por módulos: 2/8 (25%).** No se han ejecutado pruebas automatizadas independientes.

### Integración prevista con el backend

```mermaid
flowchart LR
    A[Frontend] --> B[API Controllers]
    B --> C[Flujo]
    C --> D[DA / Dapper]
    D --> E[Procedimientos SQL]
    E --> F[Tablas SQL Server]
    G[Abstracciones: modelos e interfaces] -.-> B
    G -.-> C
    G -.-> D
```

Abstracciones define contratos compartidos; DA gestiona acceso a datos; Flujo aplica reglas de negocio; API expone endpoints HTTP. La implementación completa de estas capas es la siguiente etapa.

### Mejoras pendientes

- [ ] Completar pruebas SQL y automatizarlas con una base temporal.
- [ ] Verificar firmas y definiciones exactas de procedimientos y restricciones publicadas.
- [ ] Incorporar CHECK de estados de pedidos propuesto.
- [ ] Implementar BCrypt, JWT, roles y autorización; no devolver contraseñas ni hashes.
- [ ] Evaluar IVA histórico, trazabilidad de movimientos por pedido y promociones superpuestas.
- [ ] Integrar confirmación confiable de pagos, idempotencia y liberación de reservas vencidas.

> Documentación basada en la guía técnica SQL de RomanasCR v2.0 (diciembre de 2026). Describe el diseño y los resultados reportados; no sustituye la revisión del repositorio ni certifica que el sistema esté listo para producción.
