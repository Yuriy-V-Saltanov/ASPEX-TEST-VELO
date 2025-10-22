-- –ейтинг попул€рности брендов
USE YS1DB;
GO

SELECT b.Brand, COUNT(*) AS RentCount
FROM [RentBook] r
JOIN [Bicycle] b ON r.BicycleId = b.Id
GROUP BY b.Brand
ORDER BY RentCount DESC;