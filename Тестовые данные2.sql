USE YS1DB;
GO


-- Сброс основных таблиц
DELETE FROM [RentBook];
DELETE FROM [ServiceBook];
DELETE FROM [DetailForBicycle];
DELETE FROM [Staff];
DELETE FROM [Client];
DELETE FROM [Detail];
DELETE FROM [Bicycle];

GO

-- Временные таблицы для генерации

DROP TABLE IF EXISTS #Brands;
DROP TABLE IF EXISTS #ClientNames;
DROP TABLE IF EXISTS #StaffNames;
DROP TABLE IF EXISTS #DetailTypes;
DROP TABLE IF EXISTS #DetailNames;
DROP TABLE IF EXISTS #Countries;

CREATE TABLE #Brands (Brand NVARCHAR(50));
CREATE TABLE #ClientNames (Name NVARCHAR(100));
CREATE TABLE #StaffNames (Name NVARCHAR(100));
CREATE TABLE #DetailTypes (Type NVARCHAR(50));
CREATE TABLE #DetailNames (Name NVARCHAR(50));
CREATE TABLE #Countries (Country NVARCHAR(25));


-- Данные для дальнейшей генерации

INSERT INTO #Brands VALUES 
(N'Trek'), (N'Giant'), (N'Specialized'), (N'Cannondale'), (N'Merida'),
(N'Scott'), (N'GT'), (N'CUBE'), (N'Forward'), (N'Author');

INSERT INTO #ClientNames VALUES 
(N'Козел Козлов'), (N'Баран Баранов'), (N'Угон Камазов'), (N'Забор Надоев'),
(N'Распад Намазов'), (N'Зашла Случайно'), (N'Отъём Кобылов'), (N'Маразм Крепчает'),
(N'Рассвет Республик'), (N'Откат Налево'), (N'Откат Направо'), (N'Трампизм Буянит'),
(N'Владимир Сами-Знаете-Кто'), (N'Другой Владимир'), (N'Не Помню Имя Младший'), (N'Его Величество'),
(N'Моё Величество'), (N'Череззаборногузадерищенко'), (N'Предпоследний'), (N'Последний');

INSERT INTO #StaffNames VALUES 
(N'Юрий Витальевич Салтанов'), (N'Андрей Ш.'), (N'Машута'), (N'Маруся'),
(N'Юля'), (N'Вадим'), (N'Ваня'), (N'Лена'),
(N'Саша'), (N'Александр'), (N'Мария Лебедева'), (N'Ботагоз'),
(N'Чеслав Мейер'), (N'Алсу Уляева'), (N'Валерия Феофанова'), (N'Виктория'),
(N'Титов из ЛСТ'), (N'Паша'), (N'Инга'), (N'Другая Инга');

INSERT INTO #DetailTypes VALUES 
(N'Цепь'), (N'Звезда'), (N'Педали'), (N'Тормоза'), (N'Рама'),
(N'Колесо'), (N'Шина'), (N'Седло'), (N'Руль'), (N'Вилка');

INSERT INTO #DetailNames VALUES 
(N'Shimano Chain'), (N'SRAM Star'), (N'Wellgo Pedals'), (N'Shimano Brake'),
(N'Aluminum Frame'), (N'Bontrager Wheel'), (N'Michelin Tire'), (N'Selle Italia Seat'),
(N'Bontrager Handlebar'), (N'RockShox Fork');

INSERT INTO #Countries VALUES 
(N'Россия'), (N'Беларусь'), (N'Казахстан'), (N'Германия'), (N'Польша'),
(N'Франция'), (N'Италия'), (N'Чехия');
GO


-- Заполняем велосипеды случайно

INSERT INTO [Bicycle] (Brand, RentPrice)
SELECT TOP 50 Brand, 250 + ROW_NUMBER() OVER(ORDER BY NEWID()) * 15
FROM #Brands b CROSS JOIN (SELECT TOP 5 1 AS n FROM sys.objects) n
ORDER BY NEWID();
GO


-- Заполняем клиентов

INSERT INTO [Client] (Name, Passport, Phone_number, Country)
SELECT TOP 100
    cn.Name,
    '45' + RIGHT('00' + CAST(ROW_NUMBER() OVER(ORDER BY NEWID()) AS VARCHAR(10)), 2) +
    ' ' + RIGHT('000000' + CAST(200000 + ROW_NUMBER() OVER(ORDER BY NEWID()) * 57 AS VARCHAR(10)), 6),
    '+7 (9' + CAST(10 + (ROW_NUMBER() OVER(ORDER BY NEWID()) % 9) AS VARCHAR(10)) + ') ' +
    RIGHT('000' + CAST(100 + ROW_NUMBER() OVER(ORDER BY NEWID()) AS VARCHAR(10)), 3) + '-' +
    RIGHT('00' + CAST(ROW_NUMBER() OVER(ORDER BY NEWID()) * 3 AS VARCHAR(10)), 2) + '-' +
    RIGHT('00' + CAST(ROW_NUMBER() OVER(ORDER BY NEWID()) * 7 AS VARCHAR(10)), 2),
    c.Country
FROM #ClientNames cn
CROSS JOIN #Countries c
ORDER BY NEWID();
GO


-- Заполняем сотрудников с 2010 по 2025 год
INSERT INTO [Staff] (Name, Passport, DateOn)
SELECT TOP 20
    sn.Name,
    '40' + RIGHT('00' + CAST(ROW_NUMBER() OVER(ORDER BY NEWID()) AS VARCHAR(10)), 2) +
    ' ' + RIGHT('000000' + CAST(300000 + ROW_NUMBER() OVER(ORDER BY NEWID()) * 23 AS VARCHAR(10)), 6),
    DATEFROMPARTS(
        2010 + ABS(CHECKSUM(NEWID())) % 16,         -- год 2010–2025
        1 + ABS(CHECKSUM(NEWID())) % 12,            -- месяц 1–12
        1 + ABS(CHECKSUM(NEWID())) % 28             -- день 1–28
    )
FROM #StaffNames sn
ORDER BY NEWID();


GO


-- Заполняем детали

INSERT INTO [Detail] (Brand, Type, Name, Price)
SELECT TOP 100
    (SELECT TOP 1 Brand FROM #Brands ORDER BY NEWID()),
    dt.Type,
    dn.Name,
    800 + ABS(CHECKSUM(NEWID())) % 3000
FROM #DetailTypes dt
CROSS JOIN #DetailNames dn
CROSS JOIN (SELECT TOP 10 1 AS n FROM sys.objects) n
ORDER BY NEWID();
GO


-- Заполняем таблицу связей велосипед–детали

;WITH BikeIds AS (SELECT Id FROM Bicycle),
     DetailIds AS (SELECT Id FROM Detail),
     Pairs AS (
         SELECT b.Id AS BicycleId, d.Id AS DetailId,
                ROW_NUMBER() OVER (ORDER BY NEWID()) AS rn
         FROM BikeIds b CROSS JOIN DetailIds d
     )
INSERT INTO [DetailForBicycle] (BicycleId, DetailId)
SELECT BicycleId, DetailId
FROM Pairs
WHERE rn <= 200;
GO


-- Заполняем журнал ремонта

;WITH BikeIds AS (SELECT Id FROM Bicycle),
     DetailIds AS (SELECT Id FROM Detail),
     StaffIds AS (SELECT Id FROM Staff),
     S AS (
         SELECT TOP 300
             b.Id AS BicycleId,
             d.Id AS DetailId,
             s.Id AS StaffId,
             DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 240, GETDATE()) AS [Date],
             0 + ABS(CHECKSUM(NEWID())) % 9000 AS Price
         FROM BikeIds b CROSS JOIN DetailIds d CROSS JOIN StaffIds s
         ORDER BY NEWID()
     )
INSERT INTO [ServiceBook] (BicycleId, DetailId, [Date], Price, StaffId)
SELECT BicycleId, DetailId, [Date], Price, StaffId
FROM S;
GO


-- Заполняем журнал аренды

;WITH BikeIds AS (SELECT Id FROM Bicycle),
     ClientIds AS (SELECT Id FROM Client),
     StaffIds AS (SELECT Id FROM Staff),
     R AS (
         SELECT TOP 800
             b.Id AS BicycleId,
             c.Id AS ClientId,
             s.Id AS StaffId,
             DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()) AS [Date],
             CAST((8 + (ABS(CHECKSUM(NEWID())) % 10)) + ((ABS(CHECKSUM(NEWID())) % 4) * 0.25) AS DECIMAL(4,2)) AS [Time],
             ABS(CHECKSUM(NEWID())) % 2 AS Paid
         FROM BikeIds b CROSS JOIN ClientIds c CROSS JOIN StaffIds s
         ORDER BY NEWID()
     )
INSERT INTO [RentBook] ([Date], [Time], Paid, BicycleId, ClientId, StaffId)
SELECT [Date], [Time], Paid, BicycleId, ClientId, StaffId
FROM R;
GO


-- Смотрим, что получилось

SELECT 
    N'Сколько тестовых данных' AS [Result],
    (SELECT COUNT(*) FROM [Bicycle]) AS [Bicycles],
    (SELECT COUNT(*) FROM [Client]) AS [Clients],
    (SELECT COUNT(*) FROM [Staff]) AS [Staff],
    (SELECT COUNT(*) FROM [Detail]) AS [Details],
    (SELECT COUNT(*) FROM [RentBook]) AS [Rents],
    (SELECT COUNT(*) FROM [ServiceBook]) AS [Services],
    (SELECT COUNT(*) FROM [DetailForBicycle]) AS [DetailLinks];
GO
