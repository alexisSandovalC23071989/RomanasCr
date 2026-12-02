CREATE   PROCEDURE EliminarProductoCarrito
    @IdUsuario UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50)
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
        THROW 50047, 'El usuario no tiene un carrito.', 1;
    END;

    -- 3. Eliminar producto del carrito
    DELETE FROM DetalleCarrito
    WHERE IdCarrito = @IdCarrito
      AND CodigoBarraProducto = @CodigoBarraProducto;

    -- 4. Validar que se elimino el producto
    IF @@ROWCOUNT = 0
    BEGIN
        THROW 50048, 'El producto no existe en el carrito.', 1;
    END;

END;