
CREATE   PROCEDURE EliminarProveedorProducto
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que la relacion exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM ProveedorProducto
        WHERE Id = @Id
    )
    BEGIN
        THROW 50038, 'La relacion entre el proveedor y el producto no existe.', 1;
    END;

    -- 2. Eliminar la relacion
    DELETE FROM ProveedorProducto
    WHERE Id = @Id;

END;