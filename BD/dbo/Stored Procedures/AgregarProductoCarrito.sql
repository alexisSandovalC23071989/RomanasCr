
CREATE   PROCEDURE AgregarProductoCarrito
    @IdUsuario UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50),
    @Cantidad INT
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Validar usuario
        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Id = @IdUsuario
        )
        BEGIN
            THROW 50039, 'El usuario no existe.', 1;
        END;

        -- 2. Validar producto
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE CodigoBarra = @CodigoBarraProducto
        )
        BEGIN
            THROW 50040, 'El producto no existe.', 1;
        END;

        -- 3. Validar cantidad
        IF @Cantidad IS NULL OR @Cantidad <= 0
        BEGIN
            THROW 50041, 'La cantidad debe ser mayor que cero.', 1;
        END;

        -- 4. Buscar carrito del usuario
        DECLARE @IdCarrito UNIQUEIDENTIFIER;

        SELECT @IdCarrito = Id
        FROM Carritos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario;

        -- 5. Crear carrito si no existe
        IF @IdCarrito IS NULL
        BEGIN

            SET @IdCarrito = NEWID();

            INSERT INTO Carritos
            (
                Id,
                IdUsuario
            )
            VALUES
            (
                @IdCarrito,
                @IdUsuario
            );

        END;

        -- 6. Obtener cantidad actual del carrito
        DECLARE @CantidadActual INT = 0;

        SELECT @CantidadActual = Cantidad
        FROM DetalleCarrito WITH (UPDLOCK, HOLDLOCK)
        WHERE IdCarrito = @IdCarrito
          AND CodigoBarraProducto = @CodigoBarraProducto;

        -- 7. Calcular nueva cantidad
        DECLARE @CantidadTotal INT;

        SET @CantidadTotal = @CantidadActual + @Cantidad;

        -- 8. Validar inventario disponible
        IF NOT EXISTS
        (
            SELECT 1
            FROM Inventario
            WHERE CodigoBarraProducto = @CodigoBarraProducto
              AND CantidadDisponible >= @CantidadTotal
        )
        BEGIN
            THROW 50042, 'No hay inventario suficiente.', 1;
        END;

        -- 9. Verificar si el producto ya esta agregado
        IF EXISTS
        (
            SELECT 1
            FROM DetalleCarrito
            WHERE IdCarrito = @IdCarrito
              AND CodigoBarraProducto = @CodigoBarraProducto
        )
        BEGIN

            UPDATE DetalleCarrito
            SET Cantidad = @CantidadTotal
            WHERE IdCarrito = @IdCarrito
              AND CodigoBarraProducto = @CodigoBarraProducto;

        END
        ELSE
        BEGIN

            INSERT INTO DetalleCarrito
            (
                Id,
                IdCarrito,
                CodigoBarraProducto,
                Cantidad
            )
            VALUES
            (
                NEWID(),
                @IdCarrito,
                @CodigoBarraProducto,
                @Cantidad
            );

        END;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;