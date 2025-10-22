-- Рейтинг популярности велосипедов по времени аренды

USE YS1DB;
GO

SELECT TOP 10
    b.Id AS BicycleId,
    b.Brand,
    COUNT(rb.Id) AS RentCount,
    FORMAT(AVG(rb.Time), 'N2') AS AvgRentTime,       -- средняя продолжительность аренды (в часах)
    FORMAT(SUM(b.RentPrice * rb.Time), 'N2') AS TotalRevenue,  -- суммарная выручка от аренды
    CONCAT(
        FORMAT(
            CAST(COUNT(rb.Id) * 100.0 / NULLIF((SELECT COUNT(*) FROM RentBook), 0) AS DECIMAL(5,2)),
            'N2'
        ), '%'
    ) AS PopularityPercent                          -- доля от всех аренд
FROM Bicycle b
LEFT JOIN RentBook rb ON b.Id = rb.BicycleId
GROUP BY b.Id, b.Brand
ORDER BY AvgRentTime DESC
--, TotalRevenue DESC
;
