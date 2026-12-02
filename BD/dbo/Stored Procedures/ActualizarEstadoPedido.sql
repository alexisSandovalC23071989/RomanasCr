CREATE   PROCEDURE ActualizarEstadoPedido
    @Id UNIQUEIDENTIFIER,
    @Estado VARCHAR(30)
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Declarar variable
        DECLARE @EstadoActual VARCHAR(30);

        -- 2. Obtener estado actual del pedido
        SELECT @EstadoActual = Estado
        FROM Pedidos WITH (UPDLOCK, HOLDLOCK)
        WHERE Id = @Id;

        -- 3. Validar que exista el pedido
        IF @EstadoActual IS NULL
        BEGIN
            THROW 50055, 'El pedido no existe.', 1;
        END;

        -- 4. Validar el nuevo estado
        IF @Estado IS NULL OR
           @Estado NOT IN ('Pagado', 'Enviado', 'Entregado')
        BEGIN
            THROW 50056, 'El estado no es valido.', 1;
        END;

        -- 5. Validar transicion de estado
        IF NOT
        (
            (@EstadoActual = 'Pendiente' AND @Estado = 'Pagado')
            OR
            (@EstadoActual = 'Pagado' AND @Estado = 'Enviado')
            OR
            (@EstadoActual = 'Enviado' AND @Estado = 'Entregado')
        )
        BEGIN
            THROW 50057, 'El cambio de estado no esta permitido.', 1;
        END;

        -- 6. Actualizar estado del pedido
        UPDATE Pedidos
        SET Estado = @Estado
        WHERE Id = @Id;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;