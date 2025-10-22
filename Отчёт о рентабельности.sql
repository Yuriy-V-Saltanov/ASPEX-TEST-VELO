USE YS1DB;
GO

-- Отчёт по рентабельности велосипедов
SELECT 
    b.Id AS BicycleId,
    b.Brand,
    ISNULL(rb_stats.RentCount, 0) AS RentCount,
    FORMAT(ISNULL(rb_stats.TotalRevenue, 0), 'N2') AS TotalRevenue,
    FORMAT(ISNULL(sb_stats.TotalServiceCost, 0), 'N2') AS TotalServiceCost,
    FORMAT(ISNULL(rb_stats.TotalRevenue, 0) - ISNULL(sb_stats.TotalServiceCost, 0), 'N2') AS NetProfit,
    CONCAT(
        FORMAT(
            CASE 
                WHEN ISNULL(rb_stats.TotalRevenue, 0) = 0 THEN 0
                ELSE 
                    (ISNULL(rb_stats.TotalRevenue, 0) - ISNULL(sb_stats.TotalServiceCost, 0)) 
                    * 100.0 / rb_stats.TotalRevenue
            END, 
            'N2'
        ),
        '%'
    ) AS ProfitPercent
FROM Bicycle b
LEFT JOIN (
    SELECT 
        rb.BicycleId,
        COUNT(*) AS RentCount,
        SUM(b.RentPrice * rb.Time) AS TotalRevenue
    FROM RentBook rb
    INNER JOIN Bicycle b ON rb.BicycleId = b.Id
    WHERE rb.Paid = 1
    GROUP BY rb.BicycleId
) rb_stats ON b.Id = rb_stats.BicycleId
LEFT JOIN (
    SELECT 
        BicycleId,
        SUM(Price) AS TotalServiceCost
    FROM ServiceBook
    GROUP BY BicycleId
) sb_stats ON b.Id = sb_stats.BicycleId
ORDER BY 
    CASE 
        WHEN ISNULL(rb_stats.TotalRevenue, 0) = 0 THEN 0
        ELSE 
            (ISNULL(rb_stats.TotalRevenue, 0) - ISNULL(sb_stats.TotalServiceCost, 0)) 
            * 100.0 / rb_stats.TotalRevenue
    END DESC;
