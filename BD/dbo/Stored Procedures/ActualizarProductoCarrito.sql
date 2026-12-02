CREATE   PROCEDURE ActualizarProductoCarrito
    @IdUsuario UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50),
    @Cantidad INT
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Validar cantidad
        IF @Cantidad IS NULL OR @Cantidad <= 0
        BEGIN
            THROW 50043, 'La cantidad debe ser mayor que cero.', 1;
        END;

        -- 2. Buscar carrito del usuario
        DECLARE @IdCarrito UNIQUEIDENTIFIER;

        SELECT @IdCarrito = Id
        FROM Carritos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario;

        -- 3. Validar que exista el carrito
        IF @IdCarrito IS NULL
        BEGIN
            THROW 50044, 'El usuario no tiene un carrito.', 1;
        END;

        -- 4. Validar producto dentro del carrito
        IF NOT EXISTS
        (
            SELECT 1
            FROM DetalleCarrito WITH (UPDLOCK, HOLDLOCK)
            WHERE IdCarrito = @IdCarrito
              AND CodigoBarraProducto = @CodigoBarraProducto
        )
        BEGIN
            THROW 50045, 'El producto no existe en el carrito.', 1;
        END;

        -- 5. Validar inventario disponible
        IF NOT EXISTS
        (
            SELECT 1
            FROM Inventario
            WHERE CodigoBarraProducto = @CodigoBarraProducto
              AND CantidadDisponible >= @Cantidad
        )
        BEGIN
            THROW 50046, 'No hay inventario suficiente.', 1;
        END;

        -- 6. Actualizar cantidad
        UPDATE DetalleCarrito
        SET Cantidad = @Cantidad
        WHERE IdCarrito = @IdCarrito
          AND CodigoBarraProducto = @CodigoBarraProducto;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;