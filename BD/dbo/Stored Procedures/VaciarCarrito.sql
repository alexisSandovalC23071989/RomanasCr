CREATE   PROCEDURE VaciarCarrito
    @IdUsuario UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Buscar carrito del usuario
    DECLARE @IdCarrito UNIQUEIDENTIFIER;

    SELECT @IdCarrito = Id
    FROM Carritos
    WHERE IdUsuario = @IdUsuario;

    -- 2. Validar que exista el carrito
    IF @IdCarrito IS NULL
    BEGIN
        THROW 50049, 'El usuario no tiene un carrito.', 1;
    END;

    -- 3. Eliminar todos los productos del carrito
    DELETE FROM DetalleCarrito
    WHERE IdCarrito = @IdCarrito;

END;