USE [TravelDestinationGuideDB];
GO

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = N'Admin_781012')
BEGIN
    INSERT INTO Users (FullName, Email, Mobile, Password, Role) 
    VALUES (N'System Admin', N'Admin_781012', N'9999999999', N'ADMIN@781012', N'Admin');
END
ELSE
BEGIN
    UPDATE Users 
    SET FullName = N'System Admin', Mobile = N'9999999999', Role = N'Admin', Password = N'ADMIN@781012' 
    WHERE Email = N'Admin_781012';
END
GO