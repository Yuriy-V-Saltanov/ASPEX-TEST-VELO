USE YS1DB;
GO

-- Рейтинг производительности сотрудников по выручке и количеству ремонтов
SELECT TOP 10
    s.Id AS StaffId,
    s.Name AS StaffName,
    ISNULL(rent_stats.TotalRents, 0) AS TotalRents,                    -- количество аренд, оформленных сотрудником
    FORMAT(ISNULL(rent_stats.TotalRevenue, 0), 'N2') AS TotalRevenue,  -- общая выручка от аренд
    ISNULL(serv_stats.TotalServices, 0) AS TotalServices,              -- количество проведённых ремонтов
    FORMAT(ISNULL(serv_stats.TotalServiceSum, 0), 'N2') AS TotalServiceSum, -- общая сумма стоимости ремонтов
    FORMAT(
        ISNULL(rent_stats.TotalRevenue, 0) + ISNULL(serv_stats.TotalServiceSum, 0),
        'N2'
    ) AS CombinedTotal                                                  -- суммарный вклад сотрудника
FROM Staff s
LEFT JOIN (
    SELECT 
        StaffId,
        COUNT(*) AS TotalRents,
        SUM(b.RentPrice * rb.Time) AS TotalRevenue
    FROM RentBook rb
    INNER JOIN Bicycle b ON rb.BicycleId = b.Id
    WHERE rb.Paid = 1
    GROUP BY StaffId
) rent_stats ON s.Id = rent_stats.StaffId
LEFT JOIN (
    SELECT 
        StaffId,
        COUNT(*) AS TotalServices,
        SUM(Price) AS TotalServiceSum
    FROM ServiceBook
    GROUP BY StaffId
) serv_stats ON s.Id = serv_stats.StaffId
ORDER BY (ISNULL(rent_stats.TotalRevenue, 0) + ISNULL(serv_stats.TotalServiceSum, 0)) DESC;
