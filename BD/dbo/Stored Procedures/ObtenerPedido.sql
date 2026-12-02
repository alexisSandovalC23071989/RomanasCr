CREATE   PROCEDURE ObtenerPedido
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que exista el pedido
    IF NOT EXISTS
    (
        SELECT 1
        FROM Pedidos
        WHERE Id = @Id
    )
    BEGIN
        THROW 50054, 'El pedido no existe.', 1;
    END;

    -- 2. Obtener informacion del pedido
    SELECT
        P.Id,
        P.IdUsuario,
        U.Nombre AS NombreUsuario,
        P.Fecha,
        P.Total,
        P.Estado

    FROM Pedidos P

    INNER JOIN Usuarios U
        ON P.IdUsuario = U.Id

    WHERE P.Id = @Id;

    -- 3. Obtener detalle del pedido
    SELECT
        DP.Id,
        DP.IdPedido,
        DP.CodigoBarraProducto,
        PR.Descripcion AS DescripcionProducto,
        DP.Cantidad,
        DP.PrecioUnitario,
        DP.Descuento,
        DP.Subtotal

    FROM DetallePedido DP

    INNER JOIN Productos PR
        ON DP.CodigoBarraProducto = PR.CodigoBarra

    WHERE DP.IdPedido = @Id;

END;