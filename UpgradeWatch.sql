SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF OBJECT_ID('dbo.WatchReviews','U') IS NULL
CREATE TABLE dbo.WatchReviews(
 ProductId int NOT NULL,
 Username varchar(50) NOT NULL,
 Stars tinyint NOT NULL CHECK(Stars BETWEEN 1 AND 5),
 Body nvarchar(1000) NOT NULL,
 Updated datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
 PRIMARY KEY(ProductId,Username)
);
IF OBJECT_ID('dbo.WatchRecovery','U') IS NULL
CREATE TABLE dbo.WatchRecovery(
 Username varchar(50) PRIMARY KEY,
 TokenHash binary(32) NOT NULL UNIQUE,
 Issued datetime2 NOT NULL,
 Mail nvarchar(320) NOT NULL,
 PasswordStamp varbinary(32) NOT NULL
);
COMMIT;
