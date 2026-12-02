use RomanasCr
----Se crea la Tabla de Usuarios
CREATE TABLE Usuarios
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    Nombre VARCHAR(100) NOT NULL,
    Telefono VARCHAR(20) NOT NULL,
    Correo VARCHAR(150) NOT NULL,
    Contrasena VARCHAR(255) NOT NULL,

    CONSTRAINT PK_Usuarios PRIMARY KEY (Id),
    CONSTRAINT UQ_Usuarios_Correo UNIQUE (Correo)
);

----Se crea la Tabla de Productos


CREATE TABLE Productos
(
    CodigoBarra VARCHAR(50) NOT NULL,

    Descripcion VARCHAR(200) NOT NULL,

    Marca VARCHAR(100) NOT NULL,

    Modelo VARCHAR(100) NOT NULL,

    Precio DECIMAL(18,2) NOT NULL,

    PorcentajeIVA DECIMAL(5,2) NOT NULL,

    Imagen VARCHAR(500) NULL,

    CONSTRAINT PK_Productos
        PRIMARY KEY (CodigoBarra),

    CONSTRAINT CK_Productos_Precio
        CHECK (Precio >= 0),

    CONSTRAINT CK_Productos_PorcentajeIVA
        CHECK (PorcentajeIVA >= 0 AND PorcentajeIVA <= 100)
);

----- Se crea la Tabla de Inventario

CREATE TABLE Inventario
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),

    CodigoBarraProducto VARCHAR(50) NOT NULL,

    CantidadDisponible INT NOT NULL DEFAULT 0,

    CONSTRAINT PK_Inventario
        PRIMARY KEY (Id),

    CONSTRAINT FK_Inventario_Productos
        FOREIGN KEY (CodigoBarraProducto)
        REFERENCES Productos(CodigoBarra),

    CONSTRAINT UQ_Inventario_CodigoBarraProducto
        UNIQUE (CodigoBarraProducto),

    CONSTRAINT CK_Inventario_CantidadDisponible
        CHECK (CantidadDisponible >= 0)
);

---Tabla de Movimientos de Inventario.

CREATE TABLE MovimientosInventario
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),

    CodigoBarraProducto VARCHAR(50) NOT NULL,

    TipoMovimiento VARCHAR(20) NOT NULL,

    Cantidad INT NOT NULL,

    Fecha DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_MovimientosInventario
        PRIMARY KEY (Id),

    CONSTRAINT FK_MovimientosInventario_Productos
        FOREIGN KEY (CodigoBarraProducto)
        REFERENCES Productos(CodigoBarra),

    CONSTRAINT CK_MovimientosInventario_Cantidad
        CHECK (Cantidad > 0),

    CONSTRAINT CK_MovimientosInventario_Tipo
        CHECK (TipoMovimiento IN
        (
            'Entrada',
            'Salida',
            'AjustePositivo',
            'AjusteNegativo'
        ))
);

-----------------------------Procedimiento Almacenados-----------------------------------------------------------------------


------------------------------Obtener Usuarios----------------------------------
    CREATE PROCEDURE ObtenerUsuarios
      AS
    BEGIN

    SELECT
        Id,
        Nombre,
        Telefono,
        Correo,
        Contrasena
    FROM Usuarios;

    END;
 
 --------------------------Obtener usuario por ID--------------------------------

 CREATE PROCEDURE ObtenerUsuario
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SELECT
        Id,
        Nombre,
        Telefono,
        Correo
    FROM Usuarios
    WHERE Id = @Id;

END;
------------------------------------------Agregar Usuario-----------------------------------------


CREATE PROCEDURE AgregarUsuario
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255)
AS
BEGIN

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();

    INSERT INTO Usuarios
    (
        Id,
        Nombre,
        Telefono,
        Correo,
        Contrasena
    )
    VALUES
    (
        @Id,
        @Nombre,
        @Telefono,
        @Correo,
        @Contrasena
    );

    SELECT @Id AS Id;

END;

-------------------------------------Editar Usuario------------------------------------------------

CREATE PROCEDURE EditarUsuario
    @Id UNIQUEIDENTIFIER,
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150)
AS
BEGIN

    UPDATE Usuarios
    SET
        Nombre = @Nombre,
        Telefono = @Telefono,
        Correo = @Correo
    WHERE Id = @Id;

END;

-------------------------------------Eliminar Usuario -------------------------------------

CREATE PROCEDURE EliminarUsuario
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    DELETE FROM Usuarios
    WHERE Id = @Id;

END;


-----------------------------------------Validacion para no tener usuarios duplicados----------------------

ALTER TABLE Usuarios
ADD CONSTRAINT UQ_Usuarios_Correo
UNIQUE (Correo);
----------------------------------------Se Actualizo el procedimiento almacenado de agregar Usuario-------------

ALTER PROCEDURE AgregarUsuario
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255)
AS
BEGIN

    IF EXISTS
    (
        SELECT 1
        FROM Usuarios
        WHERE Correo = @Correo
    )
    BEGIN
        THROW 50001, 'El correo ya está registrado.', 1;
    END;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();

    INSERT INTO Usuarios
    (
        Id,
        Nombre,
        Telefono,
        Correo,
        Contrasena
    )
    VALUES
    (
        @Id,
        @Nombre,
        @Telefono,
        @Correo,
        @Contrasena
    );

    SELECT @Id AS Id;

END;

---------------------------------------- Actualizacion del procedimiento de Editar Usuario----------------------------------

ALTER PROCEDURE EditarUsuario
    @Id UNIQUEIDENTIFIER,
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150)
AS
BEGIN

    IF NOT EXISTS
    (
        SELECT 1
        FROM Usuarios
        WHERE Id = @Id
    )
    BEGIN
        THROW 50002, 'El usuario no existe.', 1;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM Usuarios
        WHERE Correo = @Correo
          AND Id <> @Id
    )
    BEGIN
        THROW 50003, 'El correo ya pertenece a otro usuario.', 1;
    END;

    UPDATE Usuarios
    SET
        Nombre = @Nombre,
        Telefono = @Telefono,
        Correo = @Correo
    WHERE Id = @Id;

END;

---------------------------------------------------Actualizar procedimiento Eliminar-------------------------


CREATE PROCEDURE ObtenerProductos
AS
BEGIN

    SELECT
        CodigoBarra,
        Descripcion,
        Marca,
        Modelo,
        Precio,
        PorcentajeIVA,
        Imagen
    FROM Productos;

END;
GO

CREATE PROCEDURE ObtenerProducto
    @CodigoBarra VARCHAR(50)
AS
BEGIN

    SELECT
        CodigoBarra,
        Descripcion,
        Marca,
        Modelo,
        Precio,
        PorcentajeIVA,
        Imagen
    FROM Productos
    WHERE CodigoBarra = @CodigoBarra;

END;
GO


CREATE PROCEDURE AgregarProducto
    @CodigoBarra VARCHAR(50),
    @Descripcion VARCHAR(200),
    @Marca VARCHAR(100),
    @Modelo VARCHAR(100),
    @Precio DECIMAL(18,2),
    @PorcentajeIVA DECIMAL(5,2),
    @Imagen VARCHAR(500)
AS
BEGIN

    INSERT INTO Productos
    (
        CodigoBarra,
        Descripcion,
        Marca,
        Modelo,
        Precio,
        PorcentajeIVA,
        Imagen
    )
    VALUES
    (
        @CodigoBarra,
        @Descripcion,
        @Marca,
        @Modelo,
        @Precio,
        @PorcentajeIVA,
        @Imagen
    );

END;
GO

-------------------------------------------Se actualizo el procedimiento almacenado-----------------------------------

ALTER PROCEDURE AgregarProducto
    @CodigoBarra VARCHAR(50),
    @Descripcion VARCHAR(200),
    @Marca VARCHAR(100),
    @Modelo VARCHAR(100),
    @Precio DECIMAL(18,2),
    @PorcentajeIVA DECIMAL(5,2),
    @Imagen VARCHAR(500)
AS
BEGIN

    IF EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarra
    )
    BEGIN
        THROW 50005, 'El producto con este código de barras ya existe.', 1;
    END;

    INSERT INTO Productos
    (
        CodigoBarra,
        Descripcion,
        Marca,
        Modelo,
        Precio,
        PorcentajeIVA,
        Imagen
    )
    VALUES
    (
        @CodigoBarra,
        @Descripcion,
        @Marca,
        @Modelo,
        @Precio,
        @PorcentajeIVA,
        @Imagen
    );

END;
GO

--------------------------------------Procedimiento Editar Producto --------------------------------------------

CREATE PROCEDURE EditarProducto
    @CodigoBarra VARCHAR(50),
    @Descripcion VARCHAR(200),
    @Marca VARCHAR(100),
    @Modelo VARCHAR(100),
    @Precio DECIMAL(18,2),
    @PorcentajeIVA DECIMAL(5,2),
    @Imagen VARCHAR(500)
AS
BEGIN

    IF NOT EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarra
    )
    BEGIN
        THROW 50006, 'El producto no existe.', 1;
    END;

    UPDATE Productos
    SET
        Descripcion = @Descripcion,
        Marca = @Marca,
        Modelo = @Modelo,
        Precio = @Precio,
        PorcentajeIVA = @PorcentajeIVA,
        Imagen = @Imagen
    WHERE CodigoBarra = @CodigoBarra;

END;
GO

--------------------------------------Procedimiento de Eliminar Producto---------------------------------
CREATE PROCEDURE EliminarProducto
    @CodigoBarra VARCHAR(50)
AS
BEGIN

    IF NOT EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarra
    )
    BEGIN
        THROW 50007, 'El producto no existe.', 1;
    END;

    DELETE FROM Productos
    WHERE CodigoBarra = @CodigoBarra;

END;
GO

---------------------------Procedimiento Almacenado Inventario----------------------

CREATE PROCEDURE ObtenerInventario
AS
BEGIN

    SELECT
        I.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        I.Cantidad
    FROM Inventario I

    INNER JOIN Productos P
        ON I.CodigoBarraProducto = P.CodigoBarra;

END;
GO
-------------------------Obtener Inventario por Codigo de Barra-----------------------

ALTER PROCEDURE ObtenerInventarioProducto
    @CodigoBarraProducto VARCHAR(50)
AS
BEGIN

    SELECT
        I.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        I.Cantidad
    FROM Inventario I

    INNER JOIN Productos P
        ON I.CodigoBarraProducto = P.CodigoBarra

    WHERE I.CodigoBarraProducto = @CodigoBarraProducto;

END;
GO
--------------------------------Registrar Movimiento de Inventario ---------------------

CREATE OR ALTER PROCEDURE RegistrarMovimientoInventario
    @CodigoBarraProducto VARCHAR(50),
    @TipoMovimiento VARCHAR(20),
    @Cantidad INT
AS
BEGIN

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Validar que el producto exista
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE CodigoBarra = @CodigoBarraProducto
        )
        BEGIN
            THROW 50008, 'El producto no existe.', 1;
        END;

        -- Validar que la cantidad sea mayor que cero
        IF @Cantidad <= 0
        BEGIN
            THROW 50009, 'La cantidad debe ser mayor que cero.', 1;
        END;

        -- ENTRADA
        IF @TipoMovimiento = 'Entrada'
        BEGIN

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible + @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;

        -- SALIDA
        ELSE IF @TipoMovimiento = 'Salida'
        BEGIN

            IF
            (
                SELECT CantidadDisponible
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            ) < @Cantidad
            BEGIN
                THROW 50010, 'No existe suficiente inventario.', 1;
            END;

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible - @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;

        -- AJUSTE POSITIVO
        ELSE IF @TipoMovimiento = 'AjustePositivo'
        BEGIN

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible + @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;

        -- AJUSTE NEGATIVO
        ELSE IF @TipoMovimiento = 'AjusteNegativo'
        BEGIN

            IF
            (
                SELECT CantidadDisponible
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            ) < @Cantidad
            BEGIN
                THROW 50011, 'No existe suficiente inventario para realizar el ajuste.', 1;
            END;

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible - @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;

        -- Tipo de movimiento incorrecto
        ELSE
        BEGIN
            THROW 50012, 'El tipo de movimiento no es válido.', 1;
        END;

        -- Guardar el movimiento
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad
        )
        VALUES
        (
            @CodigoBarraProducto,
            @TipoMovimiento,
            @Cantidad
        );

        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;

    END CATCH;

END;
GO

--------------------------------RegistrarMovimientoInventario---------------------------------
USE RomanasCr;
GO

CREATE OR ALTER PROCEDURE RegistrarMovimientoInventario
    @CodigoBarraProducto VARCHAR(50),
    @TipoMovimiento VARCHAR(20),
    @Cantidad INT
AS
BEGIN

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Validar que el producto exista
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE CodigoBarra = @CodigoBarraProducto
        )
        BEGIN
            THROW 50008, 'El producto no existe.', 1;
        END;

        -- Validar que la cantidad sea mayor que cero
        IF @Cantidad <= 0
        BEGIN
            THROW 50009, 'La cantidad debe ser mayor que cero.', 1;
        END;


        -- ENTRADA
        IF @TipoMovimiento = 'Entrada'
        BEGIN

            -- ¿Ya existe el producto en Inventario?
            IF EXISTS
            (
                SELECT 1
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            )
            BEGIN

                -- Si existe, aumentar la cantidad
                UPDATE Inventario
                SET CantidadDisponible = CantidadDisponible + @Cantidad
                WHERE CodigoBarraProducto = @CodigoBarraProducto;

            END
            ELSE
            BEGIN

                -- Si no existe, crear el registro de inventario
                INSERT INTO Inventario
                (
                    CodigoBarraProducto,
                    CantidadDisponible
                )
                VALUES
                (
                    @CodigoBarraProducto,
                    @Cantidad
                );

            END;

        END;


        -- SALIDA
        ELSE IF @TipoMovimiento = 'Salida'
        BEGIN

            IF NOT EXISTS
            (
                SELECT 1
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            )
            BEGIN
                THROW 50010, 'El producto no tiene inventario disponible.', 1;
            END;

            IF
            (
                SELECT CantidadDisponible
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            ) < @Cantidad
            BEGIN
                THROW 50011, 'No existe suficiente inventario.', 1;
            END;

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible - @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;


        -- AJUSTE POSITIVO
        ELSE IF @TipoMovimiento = 'AjustePositivo'
        BEGIN

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible + @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;


        -- AJUSTE NEGATIVO
        ELSE IF @TipoMovimiento = 'AjusteNegativo'
        BEGIN

            IF
            (
                SELECT CantidadDisponible
                FROM Inventario
                WHERE CodigoBarraProducto = @CodigoBarraProducto
            ) < @Cantidad
            BEGIN
                THROW 50012,
                'No existe suficiente inventario para realizar el ajuste.',
                1;
            END;

            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible - @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

        END;


        -- TIPO DE MOVIMIENTO INCORRECTO
        ELSE
        BEGIN
            THROW 50013, 'El tipo de movimiento no es válido.', 1;
        END;


        -- Registrar el movimiento
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad
        )
        VALUES
        (
            @CodigoBarraProducto,
            @TipoMovimiento,
            @Cantidad
        );


        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;

    END CATCH;

END;
GO

-----------------------  ObtenerMovimientosInventario-------------------

USE RomanasCr;
GO

CREATE OR ALTER PROCEDURE ObtenerMovimientosInventario
AS
BEGIN

    SELECT
        M.Id,
        M.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        M.TipoMovimiento,
        M.Cantidad,
        M.Fecha

    FROM MovimientosInventario M

    INNER JOIN Productos P
        ON M.CodigoBarraProducto = P.CodigoBarra

    ORDER BY M.Fecha DESC;

END;
GO


---------------------Actulizado RegistrarMovimientoInventario------------------

USE RomanasCr;
GO

CREATE OR ALTER PROCEDURE RegistrarMovimientoInventario
    @CodigoBarraProducto VARCHAR(50),
    @TipoMovimiento VARCHAR(20),
    @Cantidad INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Validar los parámetros
        IF @CodigoBarraProducto IS NULL
           OR LTRIM(RTRIM(@CodigoBarraProducto)) = ''
        BEGIN
            THROW 50008, 'Debe indicar el codigo de barras.', 1;
        END;

        IF @Cantidad IS NULL OR @Cantidad <= 0
        BEGIN
            THROW 50009, 'La cantidad debe ser mayor que cero.', 1;
        END;

        IF @TipoMovimiento IS NULL
           OR @TipoMovimiento NOT IN
           (
               'Entrada',
               'Salida',
               'AjustePositivo',
               'AjusteNegativo'
           )
        BEGIN
            THROW 50013, 'El tipo de movimiento no es valido.', 1;
        END;

        -- 2. Verificar que el producto exista
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE CodigoBarra = @CodigoBarraProducto
        )
        BEGIN
            THROW 50010, 'El producto no existe.', 1;
        END;

        -- 3. ENTRADA O AJUSTE POSITIVO
        IF @TipoMovimiento IN ('Entrada', 'AjustePositivo')
        BEGIN

            -- Intentar aumentar el inventario existente
            UPDATE Inventario WITH (UPDLOCK, SERIALIZABLE)
            SET CantidadDisponible = CantidadDisponible + @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto;

            -- Si no se actualizo ninguna fila, crear el inventario
            IF @@ROWCOUNT = 0
            BEGIN
                INSERT INTO Inventario
                (
                    CodigoBarraProducto,
                    CantidadDisponible
                )
                VALUES
                (
                    @CodigoBarraProducto,
                    @Cantidad
                );
            END;

        END;

        -- 4. SALIDA O AJUSTE NEGATIVO
        ELSE IF @TipoMovimiento IN ('Salida', 'AjusteNegativo')
        BEGIN

            -- Restar solamente si existe cantidad suficiente
            UPDATE Inventario
            SET CantidadDisponible = CantidadDisponible - @Cantidad
            WHERE CodigoBarraProducto = @CodigoBarraProducto
              AND CantidadDisponible >= @Cantidad;

            -- Si no se actualizo ninguna fila, no habia suficiente
            IF @@ROWCOUNT = 0
            BEGIN
                THROW 50011,
                    'El producto no tiene inventario suficiente.',
                    1;
            END;

        END;

        -- 5. Registrar el movimiento en el historial
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad
        )
        VALUES
        (
            @CodigoBarraProducto,
            @TipoMovimiento,
            @Cantidad
        );

        -- 6. Confirmar los cambios
        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;

    END CATCH;

END;
GO

-------------------------ObtenerMovimientosPorProducto-----------------------------
USE RomanasCr;
GO

CREATE OR ALTER PROCEDURE ObtenerMovimientosPorProducto
    @CodigoBarraProducto VARCHAR(50)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        M.Id,
        M.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        M.TipoMovimiento,
        M.Cantidad,
        M.Fecha

    FROM MovimientosInventario M

    INNER JOIN Productos P
        ON M.CodigoBarraProducto = P.CodigoBarra

    WHERE M.CodigoBarraProducto = @CodigoBarraProducto

    ORDER BY M.Fecha DESC;

END;
GO
------------------------ ObtenerPromociones--------------------------

CREATE OR ALTER PROCEDURE ObtenerPromociones
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PR.Id,
        PR.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        PR.PorcentajeDescuento,
        PR.FechaInicio,
        PR.FechaFin,
        P.Precio AS PrecioOriginal,

        P.Precio -
        (P.Precio * PR.PorcentajeDescuento / 100.0)
        AS PrecioConDescuento

    FROM Promociones PR

    INNER JOIN Productos P
        ON PR.CodigoBarraProducto = P.CodigoBarra;

END;
GO

-----------------------  ObtenerPromocion-------------------------------


CREATE OR ALTER PROCEDURE ObtenerPromocion
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PR.Id,
        PR.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto,
        PR.PorcentajeDescuento,
        PR.FechaInicio,
        PR.FechaFin,
        P.Precio AS PrecioOriginal,

        P.Precio -
        (P.Precio * PR.PorcentajeDescuento / 100.0)
        AS PrecioConDescuento

    FROM Promociones PR

    INNER JOIN Productos P
        ON PR.CodigoBarraProducto = P.CodigoBarra

    WHERE PR.Id = @Id;

END;
GO
----------------------------AgregarPromocion----------------------


CREATE OR ALTER PROCEDURE AgregarPromocion
    @CodigoBarraProducto VARCHAR(50),
    @PorcentajeDescuento DECIMAL(5,2),
    @FechaInicio DATETIME2,
    @FechaFin DATETIME2
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que el producto exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarraProducto
    )
    BEGIN
        THROW 50014, 'El producto no existe.', 1;
    END;

    -- 2. Validar el porcentaje de descuento
    IF @PorcentajeDescuento IS NULL
       OR @PorcentajeDescuento <= 0
       OR @PorcentajeDescuento > 100
    BEGIN
        THROW 50015,
              'El descuento debe ser mayor que 0 y menor o igual a 100.',
              1;
    END;

    -- 3. Validar las fechas
    IF @FechaInicio IS NULL
       OR @FechaFin IS NULL
       OR @FechaFin < @FechaInicio
    BEGIN
        THROW 50016,
              'La fecha final no puede ser anterior a la fecha inicial.',
              1;
    END;

    -- 4. Crear identificador
    DECLARE @Id UNIQUEIDENTIFIER = NEWID();

    -- 5. Registrar la promocion
    INSERT INTO Promociones
    (
        Id,
        CodigoBarraProducto,
        PorcentajeDescuento,
        FechaInicio,
        FechaFin
    )
    VALUES
    (
        @Id,
        @CodigoBarraProducto,
        @PorcentajeDescuento,
        @FechaInicio,
        @FechaFin
    );

    -- 6. Devolver el identificador creado
    SELECT @Id AS Id;

END;
GO

------------------------- EditarPromocion-------------------------------------



CREATE OR ALTER PROCEDURE EditarPromocion
    @Id UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50),
    @PorcentajeDescuento DECIMAL(5,2),
    @FechaInicio DATETIME2,
    @FechaFin DATETIME2
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que la promocion exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Promociones
        WHERE Id = @Id
    )
    BEGIN
        THROW 50017, 'La promocion no existe.', 1;
    END;

    -- 2. Validar que el producto exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Productos
        WHERE CodigoBarra = @CodigoBarraProducto
    )
    BEGIN
        THROW 50018, 'El producto no existe.', 1;
    END;

    -- 3. Validar el porcentaje de descuento
    IF @PorcentajeDescuento IS NULL
       OR @PorcentajeDescuento <= 0
       OR @PorcentajeDescuento > 100
    BEGIN
        THROW 50019,
              'El descuento debe ser mayor que 0 y menor o igual a 100.',
              1;
    END;

    -- 4. Validar las fechas
    IF @FechaInicio IS NULL
       OR @FechaFin IS NULL
       OR @FechaFin < @FechaInicio
    BEGIN
        THROW 50020,
              'La fecha final no puede ser anterior a la fecha inicial.',
              1;
    END;

    -- 5. Actualizar la promocion
    UPDATE Promociones
    SET
        CodigoBarraProducto = @CodigoBarraProducto,
        PorcentajeDescuento = @PorcentajeDescuento,
        FechaInicio = @FechaInicio,
        FechaFin = @FechaFin
    WHERE Id = @Id;

END;
GO

------------------------EliminarPromocion---------------------------



CREATE OR ALTER PROCEDURE EliminarPromocion
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que la promocion exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Promociones
        WHERE Id = @Id
    )
    BEGIN
        THROW 50021, 'La promocion no existe.', 1;
    END;

    -- 2. Eliminar la promocion
    DELETE FROM Promociones
    WHERE Id = @Id;

END;
GO

------------------------Obtener proveedores--------------------

USE RomanasCr;
GO

CREATE OR ALTER PROCEDURE ObtenerProveedores
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        Id,
        Nombre,
        Telefono,
        Correo,
        Direccion
    FROM Proveedores;

END;
GO


-----------------Obtener proveedor------------------

CREATE OR ALTER PROCEDURE ObtenerProveedor
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        Id,
        Nombre,
        Telefono,
        Correo,
        Direccion
    FROM Proveedores
    WHERE Id = @Id;

END;
GO

-------------------Agregar Proveedor------------------------------

CREATE OR ALTER PROCEDURE AgregarProveedor
    @Nombre VARCHAR(150),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150),
    @Direccion VARCHAR(250)
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar el nombre
    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
    BEGIN
        THROW 50022, 'El nombre del proveedor es obligatorio.', 1;
    END;

    -- 2. Validar el telefono
    IF @Telefono IS NULL OR LTRIM(RTRIM(@Telefono)) = ''
    BEGIN
        THROW 50023, 'El telefono del proveedor es obligatorio.', 1;
    END;

    -- 3. Validar el correo
    IF @Correo IS NULL OR LTRIM(RTRIM(@Correo)) = ''
    BEGIN
        THROW 50024, 'El correo del proveedor es obligatorio.', 1;
    END;

    -- 4. Validar la direccion
    IF @Direccion IS NULL OR LTRIM(RTRIM(@Direccion)) = ''
    BEGIN
        THROW 50025, 'La direccion del proveedor es obligatoria.', 1;
    END;

    -- 5. Validar correo duplicado
    IF EXISTS
    (
        SELECT 1
        FROM Proveedores
        WHERE Correo = @Correo
    )
    BEGIN
        THROW 50026, 'Ya existe un proveedor con ese correo.', 1;
    END;

    -- 6. Generar identificador
    DECLARE @Id UNIQUEIDENTIFIER = NEWID();

    -- 7. Registrar proveedor
    INSERT INTO Proveedores
    (
        Id,
        Nombre,
        Telefono,
        Correo,
        Direccion
    )
    VALUES
    (
        @Id,
        @Nombre,
        @Telefono,
        @Correo,
        @Direccion
    );

    -- 8. Devolver identificador
    SELECT @Id AS Id;

END;
GO

---------------------------- Editar Proveedor-------------------

CREATE OR ALTER PROCEDURE EditarProveedor
    @Id UNIQUEIDENTIFIER,
    @Nombre VARCHAR(150),
    @Telefono VARCHAR(20),
    @Correo VARCHAR(150),
    @Direccion VARCHAR(250)
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que el proveedor exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Proveedores
        WHERE Id = @Id
    )
    BEGIN
        THROW 50027, 'El proveedor no existe.', 1;
    END;

    -- 2. Validar el nombre
    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
    BEGIN
        THROW 50028, 'El nombre del proveedor es obligatorio.', 1;
    END;

    -- 3. Validar el telefono
    IF @Telefono IS NULL OR LTRIM(RTRIM(@Telefono)) = ''
    BEGIN
        THROW 50029, 'El telefono del proveedor es obligatorio.', 1;
    END;

    -- 4. Validar el correo
    IF @Correo IS NULL OR LTRIM(RTRIM(@Correo)) = ''
    BEGIN
        THROW 50030, 'El correo del proveedor es obligatorio.', 1;
    END;

    -- 5. Validar la direccion
    IF @Direccion IS NULL OR LTRIM(RTRIM(@Direccion)) = ''
    BEGIN
        THROW 50031, 'La direccion del proveedor es obligatoria.', 1;
    END;

    -- 6. Validar que otro proveedor no tenga el mismo correo
    IF EXISTS
    (
        SELECT 1
        FROM Proveedores
        WHERE Correo = @Correo
          AND Id <> @Id
    )
    BEGIN
        THROW 50032, 'Ya existe otro proveedor con ese correo.', 1;
    END;

    -- 7. Actualizar los datos
    UPDATE Proveedores
    SET
        Nombre = @Nombre,
        Telefono = @Telefono,
        Correo = @Correo,
        Direccion = @Direccion
    WHERE Id = @Id;

END;
GO
-------------------------------- EliminarProveedor --------------------------

CREATE OR ALTER PROCEDURE EliminarProveedor
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    -- 1. Validar que el proveedor exista
    IF NOT EXISTS
    (
        SELECT 1
        FROM Proveedores
        WHERE Id = @Id
    )
    BEGIN
        THROW 50033, 'El proveedor no existe.', 1;
    END;

    -- 2. Validar que no tenga productos asociados
    IF EXISTS
    (
        SELECT 1
        FROM ProveedorProducto
        WHERE IdProveedor = @Id
    )
    BEGIN
        THROW 50034,
              'No se puede eliminar el proveedor porque tiene productos asociados.',
              1;
    END;

    -- 3. Eliminar el proveedor
    DELETE FROM Proveedores
    WHERE Id = @Id;

END;
GO
------------------------ObtenerProveedoresProductos------------------------

CREATE OR ALTER PROCEDURE ObtenerProveedoresProductos
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PP.Id,
        PP.IdProveedor,
        PR.Nombre AS NombreProveedor,
        PP.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto

    FROM ProveedorProducto PP

    INNER JOIN Proveedores PR
        ON PP.IdProveedor = PR.Id

    INNER JOIN Productos P
        ON PP.CodigoBarraProducto = P.CodigoBarra;

END;
GO

--------------------Obtener Proveedor Producto ---------------

CREATE OR ALTER PROCEDURE ObtenerProveedorProducto
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PP.Id,
        PP.IdProveedor,
        PR.Nombre AS NombreProveedor,
        PP.CodigoBarraProducto,
        P.Descripcion AS DescripcionProducto

    FROM ProveedorProducto PP

    INNER JOIN Proveedores PR
        ON PP.IdProveedor = PR.Id

    INNER JOIN Productos P
        ON PP.CodigoBarraProducto = P.CodigoBarra

    WHERE PP.Id = @Id;

END;
GO

--------------------------Modificamos el procedimiento de Agregar Proveedor Producto------------

CREATE OR ALTER PROCEDURE AgregarProveedorProducto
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
GO

---------------------------Eliminar Proveedor Producto Proveedor----------------------

CREATE OR ALTER PROCEDURE EliminarProveedorProducto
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
GO
--------------------------Obtener Inventario--------------------------

CREATE OR ALTER PROCEDURE ObtenerInventario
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
        ON I.CodigoBarraProducto = P.CodigoBarra;

END;
GO

--------------------Obtener Inventario Producto -------------------------

CREATE OR ALTER PROCEDURE ObtenerInventarioProducto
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
GO

---------------------------------ObtenerCarrito----------------------------
CREATE OR ALTER PROCEDURE ObtenerCarrito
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
GO
----------------------Agregar Producto al Carrito.--------------------

CREATE OR ALTER PROCEDURE AgregarProductoCarrito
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
GO

-------------------------------ActualizarProductoCarrito------------------
CREATE OR ALTER PROCEDURE ActualizarProductoCarrito
    @IdUsuario UNIQUEIDENTIFIER,
    @CodigoBarraProducto VARCHAR(50),
    @Cantidad INT
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Validar cantidad
        IF @Cantidad IS NULL OR @Cantidad <= 0
        BEGIN
            THROW 50043, 'La cantidad debe ser mayor que cero.', 1;
        END;

        -- 2. Buscar carrito del usuario
        DECLARE @IdCarrito UNIQUEIDENTIFIER;

        SELECT @IdCarrito = Id
        FROM Carritos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario;

        -- 3. Validar que exista el carrito
        IF @IdCarrito IS NULL
        BEGIN
            THROW 50044, 'El usuario no tiene un carrito.', 1;
        END;

        -- 4. Validar producto dentro del carrito
        IF NOT EXISTS
        (
            SELECT 1
            FROM DetalleCarrito WITH (UPDLOCK, HOLDLOCK)
            WHERE IdCarrito = @IdCarrito
              AND CodigoBarraProducto = @CodigoBarraProducto
        )
        BEGIN
            THROW 50045, 'El producto no existe en el carrito.', 1;
        END;

        -- 5. Validar inventario disponible
        IF NOT EXISTS
        (
            SELECT 1
            FROM Inventario
            WHERE CodigoBarraProducto = @CodigoBarraProducto
              AND CantidadDisponible >= @Cantidad
        )
        BEGIN
            THROW 50046, 'No hay inventario suficiente.', 1;
        END;

        -- 6. Actualizar cantidad
        UPDATE DetalleCarrito
        SET Cantidad = @Cantidad
        WHERE IdCarrito = @IdCarrito
          AND CodigoBarraProducto = @CodigoBarraProducto;

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;
GO

-----------------------------EliminarProductoCarrito-------------------------
CREATE OR ALTER PROCEDURE EliminarProductoCarrito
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
GO

------------------------VaciarCarrito----------------------------

CREATE OR ALTER PROCEDURE VaciarCarrito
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
GO

--------------------------AgregarPedido----------------------------

CREATE OR ALTER PROCEDURE AgregarPedido
    @IdUsuario UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Declarar variables
        DECLARE @IdCarrito UNIQUEIDENTIFIER;
        DECLARE @IdPedido UNIQUEIDENTIFIER = NEWID();
        DECLARE @Total DECIMAL(18,2);
        DECLARE @Fecha DATETIME2 = GETDATE();
        DECLARE @CantidadProductos INT;

        -- 2. Validar usuario
        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Id = @IdUsuario
        )
        BEGIN
            THROW 50050, 'El usuario no existe.', 1;
        END;

        -- 3. Obtener carrito
        SELECT @IdCarrito = Id
        FROM Carritos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario;

        IF @IdCarrito IS NULL
        BEGIN
            THROW 50051, 'El usuario no tiene un carrito.', 1;
        END;

        -- 4. Crear tabla temporal de trabajo
        DECLARE @Detalle TABLE
        (
            CodigoBarraProducto VARCHAR(50) PRIMARY KEY,
            Cantidad INT,
            PrecioUnitario DECIMAL(18,2),
            Descuento DECIMAL(18,2),
            Subtotal DECIMAL(18,2)
        );

        -- 5. Obtener productos y calcular precios
        INSERT INTO @Detalle
        (
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        )
        SELECT
            DC.CodigoBarraProducto,
            DC.Cantidad,
            P.Precio,

            D.Descuento,

            ROUND(
                (P.Precio * DC.Cantidad - D.Descuento)
                * (1 + P.PorcentajeIVA / 100.0),
                2
            )

        FROM DetalleCarrito DC WITH (UPDLOCK, HOLDLOCK)

        INNER JOIN Productos P
            ON DC.CodigoBarraProducto = P.CodigoBarra

        OUTER APPLY
        (
            SELECT MAX(PR.PorcentajeDescuento)
                AS PorcentajeDescuento
            FROM Promociones PR
            WHERE PR.CodigoBarraProducto = P.CodigoBarra
              AND @Fecha BETWEEN PR.FechaInicio
                             AND PR.FechaFin
        ) PR

        CROSS APPLY
        (
            SELECT ROUND(
                P.Precio * DC.Cantidad
                * ISNULL(PR.PorcentajeDescuento, 0)
                / 100.0,
                2
            ) AS Descuento
        ) D

        WHERE DC.IdCarrito = @IdCarrito;

        -- 6. Validar que el carrito tenga productos
        SELECT @CantidadProductos = COUNT(*)
        FROM @Detalle;

        IF @CantidadProductos = 0
        BEGIN
            THROW 50052, 'El carrito esta vacio.', 1;
        END;

        -- 7. Descontar y validar inventario
        UPDATE I
        SET I.CantidadDisponible =
            I.CantidadDisponible - D.Cantidad

        FROM Inventario I

        INNER JOIN @Detalle D
            ON I.CodigoBarraProducto =
               D.CodigoBarraProducto

        WHERE I.CantidadDisponible >= D.Cantidad;

        IF @@ROWCOUNT <> @CantidadProductos
        BEGIN
            THROW 50053, 'No hay inventario suficiente.', 1;
        END;

        -- 8. Calcular total del pedido
        SELECT @Total = SUM(Subtotal)
        FROM @Detalle;

        -- 9. Registrar pedido
        INSERT INTO Pedidos
        (
            Id,
            IdUsuario,
            Fecha,
            Total,
            Estado
        )
        VALUES
        (
            @IdPedido,
            @IdUsuario,
            @Fecha,
            @Total,
            'Pendiente'
        );

        -- 10. Registrar detalle del pedido
        INSERT INTO DetallePedido
        (
            IdPedido,
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        )
        SELECT
            @IdPedido,
            CodigoBarraProducto,
            Cantidad,
            PrecioUnitario,
            Descuento,
            Subtotal
        FROM @Detalle;

        -- 11. Registrar movimientos de inventario
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad,
            Fecha
        )
        SELECT
            CodigoBarraProducto,
            'Salida',
            Cantidad,
            @Fecha
        FROM @Detalle;

        -- 12. Vaciar carrito
        DELETE FROM DetalleCarrito
        WHERE IdCarrito = @IdCarrito;

        -- 13. Confirmar transaccion
        COMMIT TRANSACTION;

        -- 14. Devolver pedido generado
        SELECT @IdPedido AS Id;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;
GO

-------------------------CREATE OR ALTER PROCEDURE ObtenerPedidos
CREATE OR ALTER PROCEDURE ObtenerPedidos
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
GO

------------------------ObtenerPedido------------------------

CREATE OR ALTER PROCEDURE ObtenerPedido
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
GO

--------------------Actualizar Estado Pedido----------------

CREATE OR ALTER PROCEDURE ActualizarEstadoPedido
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
GO

-----------------------CancelarPedido--------------------

CREATE OR ALTER PROCEDURE CancelarPedido
    @Id UNIQUEIDENTIFIER
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. Declarar variables
        DECLARE @EstadoActual VARCHAR(30);
        DECLARE @CantidadProductos INT;

        -- 2. Obtener estado actual del pedido
        SELECT @EstadoActual = Estado
        FROM Pedidos WITH (UPDLOCK, HOLDLOCK)
        WHERE Id = @Id;

        -- 3. Validar que exista el pedido
        IF @EstadoActual IS NULL
        BEGIN
            THROW 50058, 'El pedido no existe.', 1;
        END;

        -- 4. Validar estado del pedido
        IF @EstadoActual <> 'Pendiente'
        BEGIN
            THROW 50059, 'Solo se pueden cancelar pedidos pendientes.', 1;
        END;

        -- 5. Obtener productos del pedido
        DECLARE @Detalle TABLE
        (
            CodigoBarraProducto VARCHAR(50) PRIMARY KEY,
            Cantidad INT
        );

        INSERT INTO @Detalle
        (
            CodigoBarraProducto,
            Cantidad
        )
        SELECT
            CodigoBarraProducto,
            SUM(Cantidad)
        FROM DetallePedido
        WHERE IdPedido = @Id
        GROUP BY CodigoBarraProducto;

        -- 6. Validar detalle del pedido
        SELECT @CantidadProductos = COUNT(*)
        FROM @Detalle;

        IF @CantidadProductos = 0
        BEGIN
            THROW 50060, 'El pedido no contiene productos.', 1;
        END;

        -- 7. Devolver unidades al inventario
        UPDATE I
        SET I.CantidadDisponible =
            I.CantidadDisponible + D.Cantidad

        FROM Inventario I

        INNER JOIN @Detalle D
            ON I.CodigoBarraProducto =
               D.CodigoBarraProducto;

        -- 8. Validar actualizacion del inventario
        IF @@ROWCOUNT <> @CantidadProductos
        BEGIN
            THROW 50061, 'No se pudo devolver todo el inventario.', 1;
        END;

        -- 9. Registrar movimientos de entrada
        INSERT INTO MovimientosInventario
        (
            CodigoBarraProducto,
            TipoMovimiento,
            Cantidad
        )
        SELECT
            CodigoBarraProducto,
            'Entrada',
            Cantidad
        FROM @Detalle;

        -- 10. Actualizar estado del pedido
        UPDATE Pedidos
        SET Estado = 'Cancelado'
        WHERE Id = @Id;

        -- 11. Confirmar transaccion
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;
GO