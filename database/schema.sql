IF DB_ID(N'OtelRezervasyon') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE OtelRezervasyon');
END
GO

USE OtelRezervasyon;
GO
