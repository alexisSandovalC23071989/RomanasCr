CREATE   PROCEDURE ObtenerCarrito
    @IdUsuario UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        C.Id AS IdCarrito,
        C.IdUsuario,
        DC.Id AS IdDetalleCarrito,
        DC.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        P.Precio,
        DC.Cantidad,
        P.Precio * DC.Cantidad AS Subtotal

    FROM Carritos C

    INNER JOIN DetalleCarrito DC
        ON C.Id = DC.IdCarrito

    INNER JOIN Productos P
        ON DC.CodigoBarraProducto = P.CodigoBarra

    WHERE C.IdUsuario = @IdUsuario;

END;