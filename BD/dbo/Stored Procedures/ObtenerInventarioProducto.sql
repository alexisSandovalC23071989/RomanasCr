
CREATE   PROCEDURE ObtenerInventarioProducto
    @CodigoBarraProducto VARCHAR(50)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        I.Id,
        I.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        I.CantidadDisponible

    FROM Inventario I

    INNER JOIN Productos P
        ON I.CodigoBarraProducto = P.CodigoBarra

    WHERE I.CodigoBarraProducto = @CodigoBarraProducto;

END;