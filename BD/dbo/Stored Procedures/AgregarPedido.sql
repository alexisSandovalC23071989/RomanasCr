
CREATE   PROCEDURE AgregarPedido
    @IdUsuario UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Declarar variables
        DECLARE @IdCarrito UNIQUEIDENTIFIER;
        DECLARE @IdPedido UNIQUEIDENTIFIER = NEWID();
        DECLARE @Total DECIMAL(18,2);
        DECLARE @Fecha DATETIME2 = GETDATE();
        DECLARE @CantidadProductos INT;

        -- 2. Validar usuario
        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Id = @IdUsuario
        )
        BEGIN
            THROW 50050, 'El usuario no existe.', 1;
        END;

        -- 3. Obtener carrito
        SELECT @IdCarrito = Id
        FROM Carritos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario;

        IF @IdCarrito IS NULL
        BEGIN
            THROW 50051, 'El usuario no tiene un carrito.', 1;
        END;

        -- 4. Crear tabla temporal de trabajo
        DECLARE @Detalle TABLE
        (
            CodigoBarraProducto VARCHAR(50) PRIMARY KEY,
            Cantidad INT,
            PrecioUnitario DECIMAL(18,2),
            Descuento DECIMAL(18,2),
            Subtotal DECIMAL(18,2)
        );

        -- 5. Obtener productos y calcular precios
        INSERT INTO @Detalle
        (
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        )
        SELECT
            DC.CodigoBarraProducto,
            DC.Cantidad,
            P.Precio,

            D.Descuento,

            ROUND(
                (P.Precio * DC.Cantidad - D.Descuento)
                * (1 + P.PorcentajeIVA / 100.0),
                2
            )

        FROM DetalleCarrito DC WITH (UPDLOCK, HOLDLOCK)

        INNER JOIN Productos P
            ON DC.CodigoBarraProducto = P.CodigoBarra

        OUTER APPLY
        (
            SELECT MAX(PR.PorcentajeDescuento)
                AS PorcentajeDescuento
            FROM Promociones PR
            WHERE PR.CodigoBarraProducto = P.CodigoBarra
              AND @Fecha BETWEEN PR.FechaInicio
                             AND PR.FechaFin
        ) PR

        CROSS APPLY
        (
            SELECT ROUND(
                P.Precio * DC.Cantidad
                * ISNULL(PR.PorcentajeDescuento, 0)
                / 100.0,
                2
            ) AS Descuento
        ) D

        WHERE DC.IdCarrito = @IdCarrito;

        -- 6. Validar que el carrito tenga productos
        SELECT @CantidadProductos = COUNT(*)
        FROM @Detalle;

        IF @CantidadProductos = 0
        BEGIN
            THROW 50052, 'El carrito esta vacio.', 1;
        END;

        -- 7. Descontar y validar inventario
        UPDATE I
        SET I.CantidadDisponible =
            I.CantidadDisponible - D.Cantidad

        FROM Inventario I

        INNER JOIN @Detalle D
            ON I.CodigoBarraProducto =
               D.CodigoBarraProducto

        WHERE I.CantidadDisponible >= D.Cantidad;

        IF @@ROWCOUNT <> @CantidadProductos
        BEGIN
            THROW 50053, 'No hay inventario suficiente.', 1;
        END;

        -- 8. Calcular total del pedido
        SELECT @Total = SUM(Subtotal)
        FROM @Detalle;

        -- 9. Registrar pedido
        INSERT INTO Pedidos
        (
            Id,
            IdUsuario,
            Fecha,
            Total,
            Estado
        )
        VALUES
        (
            @IdPedido,
            @IdUsuario,
            @Fecha,
            @Total,
            'Pendiente'
        );

        -- 10. Registrar detalle del pedido
        INSERT INTO DetallePedido
        (
            IdPedido,
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        )
        SELECT
            @IdPedido,
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        FROM @Detalle;

        -- 11. Registrar movimientos de inventario
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad,
            Fecha
        )
        SELECT
            CodigoBarraProducto,
            'Salida',
            Cantidad,
            @Fecha
        FROM @Detalle;

        -- 12. Vaciar carrito
        DELETE FROM DetalleCarrito
        WHERE IdCarrito = @IdCarrito;

        -- 13. Confirmar transaccion
        COMMIT TRANSACTION;

        -- 14. Devolver pedido generado
        SELECT @IdPedido AS Id;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;