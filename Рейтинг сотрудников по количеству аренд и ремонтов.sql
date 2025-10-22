USE YS1DB;
GO

-- Рейтинг сотрудников по количеству аренд и ремонтов
SELECT TOP 10
    s.Id AS StaffId,
    s.Name AS StaffName,
    ISNULL(rent_stats.RentCount, 0) AS RentCount,          -- количество аренд, оформленных сотрудником
    ISNULL(serv_stats.ServiceCount, 0) AS ServiceCount,    -- количество ремонтов, выполненных сотрудником
    ISNULL(rent_stats.RentCount, 0) + ISNULL(serv_stats.ServiceCount, 0) AS TotalActions -- общий показатель активности
FROM Staff s
LEFT JOIN (
    SELECT 
        StaffId,
        COUNT(*) AS RentCount
    FROM RentBook
    GROUP BY StaffId
) rent_stats ON s.Id = rent_stats.StaffId
LEFT JOIN (
    SELECT 
        StaffId,
        COUNT(*) AS ServiceCount
    FROM ServiceBook
    GROUP BY StaffId
) serv_stats ON s.Id = serv_stats.StaffId
ORDER BY 
    (ISNULL(rent_stats.RentCount, 0) + ISNULL(serv_stats.ServiceCount, 0)) DESC,
    s.Name;
