CREATE   PROCEDURE ObtenerPedidos
AS
BEGIN

    SET NOCOUNT ON;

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

    ORDER BY P.Fecha DESC;

END;