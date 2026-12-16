CREATE TABLE [Роли] (
    [КодРоли] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Роли] PRIMARY KEY ([КодРоли]),
    CONSTRAINT [UQ_Роли_Наименование] UNIQUE ([Наименование])
);


CREATE TABLE [Пользователи] (
    [КодПользователя] INT IDENTITY(1,1) NOT NULL,
    [Фамилия] NVARCHAR(50) NOT NULL,
    [Имя] NVARCHAR(50) NOT NULL,
    [Отчество] NVARCHAR(50) NULL,
    [Логин] NVARCHAR(50) NOT NULL,
    [КодРоли] INT NOT NULL,
    CONSTRAINT [PK_Пользователи] PRIMARY KEY ([КодПользователя]),
    CONSTRAINT [UQ_Пользователи_Логин] UNIQUE ([Логин]),
    CONSTRAINT [FK_Пользователи_Роли] FOREIGN KEY ([КодРоли]) REFERENCES [Роли]([КодРоли])
);


CREATE TABLE [Категории] (
    [КодКатегории] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(100) NOT NULL,
    CONSTRAINT [PK_Категории] PRIMARY KEY ([КодКатегории]),
    CONSTRAINT [UQ_Категории_Наименование] UNIQUE ([Наименование])
);


CREATE TABLE [Подкатегории] (
    [КодПодкатегории] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(100) NOT NULL,
    [КодКатегории] INT NOT NULL,
    CONSTRAINT [PK_Подкатегории] PRIMARY KEY ([КодПодкатегории]),
    CONSTRAINT [FK_Подкатегории_Категории] FOREIGN KEY ([КодКатегории]) REFERENCES [Категории]([КодКатегории]) ON DELETE CASCADE
);


CREATE TABLE [Толщины] (
    [КодТолщины] INT IDENTITY(1,1) NOT NULL,
    [Значение] DECIMAL(4,1) NOT NULL,
    CONSTRAINT [PK_Толщины] PRIMARY KEY ([КодТолщины]),
    CONSTRAINT [UQ_Толщины_Значение] UNIQUE ([Значение]),
    CONSTRAINT [CK_Толщины_Значение] CHECK ([Значение] >= 0.1 AND [Значение] <= 10.0)
);


CREATE TABLE [Детали] (
    [КодДетали] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(200) NOT NULL,
    [Размеры] NVARCHAR(100) NULL,
    [КодКатегории] INT NOT NULL,
    [Цена] DECIMAL(18,2) NOT NULL,
    CONSTRAINT [PK_Детали] PRIMARY KEY ([КодДетали]),
    CONSTRAINT [FK_Детали_Категории] FOREIGN KEY ([КодКатегории]) REFERENCES [Категории]([КодКатегории]),
    CONSTRAINT [CK_Детали_Цена] CHECK ([Цена] >= 0)
);


CREATE TABLE [ОстаткиНаСкладе] (
    [КодОстатка] INT IDENTITY(1,1) NOT NULL,
    [КодДетали] INT NOT NULL,
    [КодТолщины] INT NOT NULL,
    [Количество] INT NOT NULL,
    CONSTRAINT [PK_ОстаткиНаСкладе] PRIMARY KEY ([КодОстатка]),
    CONSTRAINT [FK_Остатки_Детали] FOREIGN KEY ([КодДетали]) REFERENCES [Детали]([КодДетали]) ON DELETE CASCADE,
    CONSTRAINT [FK_Остатки_Толщины] FOREIGN KEY ([КодТолщины]) REFERENCES [Толщины]([КодТолщины]),
    CONSTRAINT [UQ_Остатки_ДетальТолщина] UNIQUE ([КодДетали], [КодТолщины]),
    CONSTRAINT [CK_Остатки_Количество] CHECK ([Количество] >= 0)
);


CREATE TABLE [Клиенты] (
    [КодКлиента] INT IDENTITY(1,1) NOT NULL,
    [Фамилия] NVARCHAR(50) NOT NULL,
    [Имя] NVARCHAR(50) NOT NULL,
    [Отчество] NVARCHAR(50) NULL,
    CONSTRAINT [PK_Клиенты] PRIMARY KEY ([КодКлиента])
);


CREATE TABLE [Заказы] (
    [КодЗаказа] INT IDENTITY(1,1) NOT NULL,
    [НомерЗаказа] NVARCHAR(20) NOT NULL,
    [ДатаЗаказа] DATE NOT NULL DEFAULT GETDATE(),
    [КодКлиента] INT NOT NULL,
    [КодПользователя] INT NOT NULL,
    CONSTRAINT [PK_Заказы] PRIMARY KEY ([КодЗаказа]),
    CONSTRAINT [UQ_Заказы_Номер] UNIQUE ([НомерЗаказа]),
    CONSTRAINT [FK_Заказы_Клиенты] FOREIGN KEY ([КодКлиента]) REFERENCES [Клиенты]([КодКлиента]),
    CONSTRAINT [FK_Заказы_Пользователи] FOREIGN KEY ([КодПользователя]) REFERENCES [Пользователи]([КодПользователя])
);


CREATE TABLE [СоставЗаказа] (
    [КодПозиции] INT IDENTITY(1,1) NOT NULL,
    [КодЗаказа] INT NOT NULL,
    [КодОстатка] INT NOT NULL,
    [Количество] INT NOT NULL,
    [ЦенаЗаЕдиницу] DECIMAL(18,2) NOT NULL,
    CONSTRAINT [PK_СоставЗаказа] PRIMARY KEY ([КодПозиции]),
    CONSTRAINT [FK_СоставЗаказа_Заказы] FOREIGN KEY ([КодЗаказа]) REFERENCES [Заказы]([КодЗаказа]) ON DELETE CASCADE,
    CONSTRAINT [FK_СоставЗаказа_Остатки] FOREIGN KEY ([КодОстатка]) REFERENCES [ОстаткиНаСкладе]([КодОстатка]),
    CONSTRAINT [CK_СоставЗаказа_Количество] CHECK ([Количество] > 0)
);
GO




INSERT INTO [Роли] ([Наименование]) VALUES (N'Пользователь'), (N'Менеджер'), (N'Администратор');

INSERT INTO [Пользователи] ([Фамилия], [Имя], [Отчество], [Логин], [КодРоли]) VALUES 
(N'Ковалев', N'Артём', N'Сергеевич', N'adm_kovalev', 3),
(N'Белов', N'Максим', N'Игоревич', N'adm_belov', 3),
(N'Громов', N'Роман', N'Алексеевич', N'mng_gromov', 2),
(N'Зайцев', N'Денис', N'Олегович', N'mng_zaytsev', 2),
(N'Орлов', N'Павел', N'Витальевич', N'mng_orlov', 2),
(N'Кириллов', N'Андрей', N'Николаевич', N'usr_kirillov', 1),
(N'Макаров', N'Илья', N'Романович', N'usr_makarov', 1),
(N'Захаров', N'Кирилл', N'Дмитриевич', N'usr_zaharov', 1),
(N'Егоров', N'Никита', N'Александрович', N'usr_egorov', 1),
(N'Титов', N'Егор', N'Павлович', N'usr_titov', 1),
(N'Комаров', N'Владислав', N'Ильич', N'usr_komarov', 1),
(N'Гусев', N'Станислав', N'Русланович', N'usr_gusev', 1),
(N'Фомин', N'Матвей', N'Тимофеевич', N'usr_fomin', 1),
(N'Давыдов', N'Тимур', N'Маратович', N'usr_davydov', 1),
(N'Борисов', N'Арсений', N'Львович', N'usr_borisov', 1);

INSERT INTO [Категории] ([Наименование]) VALUES (N'Углеродистая сталь'), (N'Коррозионностойкая сталь'), (N'Алюминиевые сплавы');

INSERT INTO [Подкатегории] ([Наименование], [КодКатегории]) VALUES 
(N'Плоские детали', 1), (N'Гнутые детали', 1),
(N'Плоские детали', 2), (N'Гнутые детали', 2),
(N'Плоские детали', 3), (N'Гнутые детали', 3);

INSERT INTO [Толщины] ([Значение]) VALUES (0.1), (1.0), (1.5), (2.0), (3.0), (4.0), (5.0), (6.0), (10.0);

INSERT INTO [Детали] ([Наименование], [Размеры], [КодКатегории], [Цена]) VALUES 
(N'ПЛ-01-001', N'520.0mm x 25.0mm', 1, 1450.00),
(N'ПЛ-01-002', N'575.0mm x 180.0mm', 1, 1250.00),
(N'ПЛ-01-003', N'510.0mm x 120.0mm', 1, 1150.00),
(N'ПЛ-01-004', N'500.0mm x 95.0mm', 1, 1350.00),
(N'ГН-01-005', N'880.0mm x 625.0mm', 1, 2550.00),
(N'ГН-01-006', N'625.0mm x 470.0mm', 1, 1850.00),
(N'ГН-01-007', N'1340.0mm x 365.0mm', 1, 3250.00),
(N'ГН-01-008', N'1340.0mm x 365.0mm', 1, 3150.00),
(N'ПЛ-01-009', N'475.0mm x 90.0mm', 1, 950.00),
(N'ГН-01-010', N'1285.0mm x 525.0mm', 1, 2950.00),
(N'ПЛ-01-011', N'80.0mm x 24.0mm', 1, 420.00),
(N'ГН-01-012', N'195.0mm x 165.0mm', 1, 720.00),
(N'ГН-01-013', N'855.0mm x 82.0mm', 1, 2050.00),
(N'ГН-01-014', N'1360.0mm x 200.0mm', 1, 3550.00),
(N'ГН-01-015', N'1360.0mm x 200.0mm', 1, 3550.00),
(N'ПЛ-01-016', N'158.0mm x 115.0mm', 1, 820.00),
(N'ПЛ-01-017', N'158.0mm x 115.0mm', 1, 820.00),
(N'ПЛ-01-018', N'98.0mm x 66.0mm', 1, 520.00),
(N'ПЛ-02-019', N'65.0mm x 30.0mm', 2, 1550.00),
(N'ГН-02-020', N'195.0mm x 195.0mm', 2, 3050.00),
(N'ПЛ-02-021', N'68.0mm x 48.0mm', 2, 1850.00),
(N'ГН-02-022', N'195.0mm x 165.0mm', 2, 2250.00),
(N'ГН-02-023', N'195.0mm x 158.0mm', 2, 2150.00),
(N'ГН-02-024', N'435.0mm x 190.0mm', 2, 2850.00),
(N'ПЛ-02-025', N'124.0mm x 95.0mm', 2, 1250.00),
(N'ГН-02-026', N'470.0mm x 180.0mm', 2, 2650.00),
(N'ПЛ-02-027', N'138.0mm x 78.0mm', 2, 1150.00),
(N'ПЛ-03-028', N'40.0mm x 15.0mm', 3, 320.00),
(N'ГН-03-029', N'575.0mm x 270.0mm', 3, 4600.00);

INSERT INTO [ОстаткиНаСкладе] ([КодДетали], [КодТолщины], [Количество]) VALUES 
(1, 2, 140), (1, 3, 75), (1, 5, 4),
(2, 2, 190), (2, 4, 115), (2, 7, 45),
(3, 2, 85), (3, 5, 3),
(4, 4, 65), (4, 6, 55),
(5, 5, 38), (5, 9, 2),
(6, 2, 290), (6, 4, 190), (6, 5, 95),
(7, 4, 145), (7, 6, 75),
(8, 2, 480), (8, 5, 290), (8, 7, 48),
(9, 4, 95), (9, 9, 28),
(10, 5, 58), (10, 9, 3),
(11, 2, 780), (11, 4, 580), (11, 5, 390),
(12, 4, 680), (12, 6, 190),
(13, 5, 115), (13, 7, 75),
(14, 6, 145), (14, 9, 48),
(15, 7, 78), (15, 9, 4),
(16, 2, 240), (16, 4, 115), (16, 5, 58),
(17, 4, 175), (17, 6, 88),
(18, 2, 195), (18, 5, 145), (18, 7, 68),
(19, 4, 135), (19, 6, 105),
(20, 5, 98), (20, 9, 18),
(21, 2, 115), (21, 5, 48),
(22, 4, 95), (22, 6, 38),
(23, 3, 68), (23, 5, 28),
(24, 2, 88), (24, 7, 23),
(25, 3, 58), (25, 6, 14),
(26, 2, 78), (26, 5, 33),
(27, 2, 48), (27, 4, 18),
(28, 2, 38), (28, 5, 9),
(29, 3, 28), (29, 5, 4);

INSERT INTO [Клиенты] ([Фамилия], [Имя], [Отчество]) VALUES 
(N'ООО "СтройЛиния"', N'Сергей', N'Петрович'),
(N'ИП Григорьев', N'Григорий', N'Анатольевич'),
(N'ООО "ТехноМет"', N'Алексей', N'Владимирович'),
(N'Романов', N'Денис', N'Александрович'),
(N'Никитин', N'Андрей', N'Дмитриевич'),
(N'Семенова', N'Екатерина', N'Игоревна'),
(N'ООО "МастерСталь"', N'Николай', N'Валерьевич'),
(N'Павлов', N'Виктор', N'Сергеевич'),
(N'ООО "ПромСтрой"', N'Александр', N'Андреевич'),
(N'Тимофеев', N'Максим', N'Максимович');


DECLARE @i INT = 1;
DECLARE @OrderDate DATE;
DECLARE @ClientId INT;
DECLARE @UserId INT;
DECLARE @StockId INT;
DECLARE @Price DECIMAL(18,2);
DECLARE @Qty INT;

WHILE @i <= 30
BEGIN
    SET @OrderDate = DATEADD(day, -ABS(CHECKSUM(NEWID())) % 90, CAST(GETDATE() AS DATE));
    SET @ClientId = (SELECT TOP 1 [КодКлиента] FROM [Клиенты] ORDER BY NEWID());
    SET @UserId = (SELECT TOP 1 [КодПользователя] FROM [Пользователи] ORDER BY NEWID());
    
    INSERT INTO [Заказы] ([НомерЗаказа], [ДатаЗаказа], [КодКлиента], [КодПользователя]) 
    VALUES (CONCAT('ORD-', RIGHT('0000' + CAST(@i AS VARCHAR), 4)), @OrderDate, @ClientId, @UserId);
    
    DECLARE @OrderId INT = SCOPE_IDENTITY();
    
    DECLARE @j INT = 1;
    DECLARE @ItemsCount INT = ABS(CHECKSUM(NEWID())) % 3 + 1;
    
    WHILE @j <= @ItemsCount
    BEGIN
        SET @StockId = (SELECT TOP 1 [КодОстатка] FROM [ОстаткиНаСкладе] ORDER BY NEWID());
        SET @Price = (SELECT p.[Цена] FROM [Детали] p 
                      INNER JOIN [ОстаткиНаСкладе] o ON p.[КодДетали] = o.[КодДетали] 
                      WHERE o.[КодОстатка] = @StockId);
        SET @Qty = ABS(CHECKSUM(NEWID())) % 10 + 1;
        
        IF NOT EXISTS (SELECT 1 FROM [СоставЗаказа] WHERE [КодЗаказа] = @OrderId AND [КодОстатка] = @StockId)
        BEGIN
            INSERT INTO [СоставЗаказа] ([КодЗаказа], [КодОстатка], [Количество], [ЦенаЗаЕдиницу])
            VALUES (@OrderId, @StockId, @Qty, @Price);
        END
        SET @j = @j + 1;
    END
    SET @i = @i + 1;
END
GO