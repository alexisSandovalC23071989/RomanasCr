CREATE   PROCEDURE CancelarPedido
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Declarar variables
        DECLARE @EstadoActual VARCHAR(30);
        DECLARE @CantidadProductos INT;

        -- 2. Obtener estado actual del pedido
        SELECT @EstadoActual = Estado
        FROM Pedidos WITH (UPDLOCK, HOLDLOCK)
        WHERE Id = @Id;

        -- 3. Validar que exista el pedido
        IF @EstadoActual IS NULL
        BEGIN
            THROW 50058, 'El pedido no existe.', 1;
        END;

        -- 4. Validar estado del pedido
        IF @EstadoActual <> 'Pendiente'
        BEGIN
            THROW 50059, 'Solo se pueden cancelar pedidos pendientes.', 1;
        END;

        -- 5. Obtener productos del pedido
        DECLARE @Detalle TABLE
        (
            CodigoBarraProducto VARCHAR(50) PRIMARY KEY,
            Cantidad INT
        );

        INSERT INTO @Detalle
        (
            CodigoBarraProducto,
            Cantidad
        )
        SELECT
            CodigoBarraProducto,
            SUM(Cantidad)
        FROM DetallePedido
        WHERE IdPedido = @Id
        GROUP BY CodigoBarraProducto;

        -- 6. Validar detalle del pedido
        SELECT @CantidadProductos = COUNT(*)
        FROM @Detalle;

        IF @CantidadProductos = 0
        BEGIN
            THROW 50060, 'El pedido no contiene productos.', 1;
        END;

        -- 7. Devolver unidades al inventario
        UPDATE I
        SET I.CantidadDisponible =
            I.CantidadDisponible + D.Cantidad

        FROM Inventario I

        INNER JOIN @Detalle D
            ON I.CodigoBarraProducto =
               D.CodigoBarraProducto;

        -- 8. Validar actualizacion del inventario
        IF @@ROWCOUNT <> @CantidadProductos
        BEGIN
            THROW 50061, 'No se pudo devolver todo el inventario.', 1;
        END;

        -- 9. Registrar movimientos de entrada
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad
        )
        SELECT
            CodigoBarraProducto,
            'Entrada',
            Cantidad
        FROM @Detalle;

        -- 10. Actualizar estado del pedido
        UPDATE Pedidos
        SET Estado = 'Cancelado'
        WHERE Id = @Id;

        -- 11. Confirmar transaccion
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;