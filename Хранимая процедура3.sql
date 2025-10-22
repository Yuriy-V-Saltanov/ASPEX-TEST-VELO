USE YS1DB;
GO

IF OBJECT_ID('DataMart.sp_LoadStaffBonusDataMart', 'P') IS NOT NULL
    DROP PROCEDURE DataMart.sp_LoadStaffBonusDataMart;
GO

CREATE PROCEDURE DataMart.sp_LoadStaffBonusDataMart
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Создаём таблицу витрины, если её нет
    IF OBJECT_ID('DataMart.StaffBonusMart', 'U') IS NULL
    BEGIN
        CREATE TABLE DataMart.StaffBonusMart (
            [Year] INT,
            [Month] INT,
            [StaffId] INT,
            [StaffName] NVARCHAR(100),
            [BonusAmount] DECIMAL(18,2),
            CONSTRAINT PK_StaffBonusMart PRIMARY KEY ([Year], [Month], [StaffId])
        );
    END;

    -- 2. Очищаем таблицу перед загрузкой
    TRUNCATE TABLE DataMart.StaffBonusMart;

    -- 3. Генерация всех месяцев с 2010 по текущий месяц
    ;WITH Months AS (
        SELECT CAST('2010-01-01' AS DATE) AS MonthStart
        UNION ALL
        SELECT DATEADD(MONTH, 1, MonthStart)
        FROM Months
        WHERE MonthStart < DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
    )

    -- 4. Загрузка данных с учётом даты найма сотрудника
    INSERT INTO DataMart.StaffBonusMart ([Year], [Month], [StaffId], [StaffName], [BonusAmount])
    SELECT 
        YEAR(m.MonthStart) AS [Year],
        MONTH(m.MonthStart) AS [Month],
        s.Id AS StaffId,
        s.Name AS StaffName,
        CAST((
            (ISNULL(rb.TotalRentPrice, 0) * 0.3 + ISNULL(sb.TotalServicePrice, 0) * 0.8)
            *
            CASE 
                WHEN DATEDIFF(YEAR, s.DateOn, m.MonthStart) < 1 THEN 0.05
                WHEN DATEDIFF(YEAR, s.DateOn, m.MonthStart) < 2 THEN 0.10
                ELSE 0.15
            END
        ) AS DECIMAL(18,2)) AS BonusAmount
    FROM Staff s
    CROSS JOIN Months m
    LEFT JOIN (
        SELECT 
            StaffId,
            DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1) AS MonthStart,
            SUM(b.RentPrice * r.Time) AS TotalRentPrice
        FROM RentBook r
        INNER JOIN Bicycle b ON r.BicycleId = b.Id
        WHERE r.Paid = 1
        GROUP BY StaffId, DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1)
    ) rb ON s.Id = rb.StaffId AND rb.MonthStart = m.MonthStart
    LEFT JOIN (
        SELECT 
            StaffId,
            DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1) AS MonthStart,
            SUM(Price) AS TotalServicePrice
        FROM ServiceBook
        GROUP BY StaffId, DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1)
    ) sb ON s.Id = sb.StaffId AND sb.MonthStart = m.MonthStart
    WHERE m.MonthStart >= DATEFROMPARTS(YEAR(s.DateOn), MONTH(s.DateOn), 1) -- ✅ фильтр по дате найма
    OPTION (MAXRECURSION 0);  -- чтобы рекурсивный CTE мог генерировать все месяцы до текущего
END;
GO
