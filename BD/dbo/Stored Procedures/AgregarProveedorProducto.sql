
CREATE   PROCEDURE AgregarProveedorProducto
    @IdProveedor UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50)
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que el proveedor exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Proveedores
        WHERE Id = @IdProveedor
    )
    BEGIN
        THROW 50035, 'El proveedor no existe.', 1;
    END;

    -- 2. Validar que el producto exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarraProducto
    )
    BEGIN
        THROW 50036, 'El producto no existe.', 1;
    END;

    -- 3. Validar que la relacion no exista
    IF EXISTS
    (
        SELECT 1
        FROM ProveedorProducto
        WHERE IdProveedor = @IdProveedor
          AND CodigoBarraProducto = @CodigoBarraProducto
    )
    BEGIN
        THROW 50037, 'El proveedor ya tiene asociado este producto.', 1;
    END;

    -- 4. Generar identificador
    DECLARE @Id UNIQUEIDENTIFIER = NEWID();

    -- 5. Registrar la relacion
    INSERT INTO ProveedorProducto
    (
        Id,
        IdProveedor,
        CodigoBarraProducto
    )
    VALUES
    (
        @Id,
        @IdProveedor,
        @CodigoBarraProducto
    );

    -- 6. Devolver identificador
    SELECT @Id AS Id;

END;