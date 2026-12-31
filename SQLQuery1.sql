USE [TravelDestinationGuideDB];
GO

-- 1. Purane Routes & Bookings clean karo taaki duplicate na ho
IF OBJECT_ID('dbo.Bookings', 'U') IS NOT NULL DELETE FROM [dbo].[Bookings];
IF OBJECT_ID('dbo.Routes', 'U')   IS NOT NULL DELETE FROM [dbo].[Routes];
GO

-- 2. Har Boarding City + Har Active Destination ke liye 4 Types ki Buses (Volvo, AC Sleeper, AC Seater, Non-AC Seater) insert karo
DECLARE @Cities TABLE (
    CityName NVARCHAR(100),
    MorningPoint NVARCHAR(150),
    EveningPoint NVARCHAR(150),
    BaseFare DECIMAL(10,2)
);

INSERT INTO @Cities (CityName, MorningPoint, EveningPoint, BaseFare)
VALUES
(N'Ahmedabad',   N'Geeta Mandir Central Bus Stand, Ahmedabad',     N'Paldi / C.T.M Express Highway, Ahmedabad', 320.00),
(N'Surat',       N'Central Bus Station, Surat',                    N'Sahara Darwaja / Kamrej, Surat',           480.00),
(N'Vadodara',    N'Central Bus Depot, Vadodara',                   N'Amit Nagar Circle / Pandya Bridge, Vadodara', 340.00),
(N'Rajkot',      N'Shastri Maidan Central Bus Stand, Rajkot',      N'Greenland Chokdi / Indira Circle, Rajkot', 360.00),
(N'Bhavnagar',   N'ST Bus Stand / Nari Chokdi, Bhavnagar',         N'Panwadi Chowk, Bhavnagar',                 420.00),
(N'Jamnagar',    N'GSRTC Bus Port, Jamnagar',                      N'Saat Rasta Circle, Jamnagar',              450.00),
(N'Junagadh',    N'Central Bus Stand, Junagadh',                   N'Kalwa Chowk, Junagadh',                    350.00),
(N'Gandhinagar', N'Pathikashram Bus Depot, Gandhinagar',           N'Gh-0 Circle / Kudasan, Gandhinagar',       330.00),
(N'Anand',       N'New Bus Stand, Anand',                          N'Express Highway Toll Plaza, Anand',        310.00),
(N'Mehsana',     N'Modhera Chokdi Bus Stand, Mehsana',             N'Radhanpur Chokdi, Mehsana',                340.00),
(N'Bhuj',        N'GSRTC Central Bus Port, Bhuj',                  N'Jubilee Circle, Bhuj',                     520.00);

-- TYPE 1: NON-AC SEATER (Morning 06:30 AM - Budget Friendly)
INSERT INTO [dbo].[Routes] ([BusId], [SourceCity], [BoardingPoint], [DestinationId], [DroppingPoint], [DepartureTime], [ArrivalTime], [Duration], [Fare], [IsActive])
SELECT 
    4, -- GSRTC Gurjarnagari Express (Non-AC Seater)
    c.CityName,
    c.MorningPoint,
    d.DestinationId,
    d.DestinationName + N' Main Bus Stop',
    N'06:30 AM',
    N'12:00 PM',
    N'5h 30m',
    c.BaseFare,
    1
FROM @Cities c
CROSS JOIN [dbo].[Destinations] d
WHERE d.IsActive = 1;

-- TYPE 2: AC SEATER (Afternoon 01:30 PM - Comfort)
INSERT INTO [dbo].[Routes] ([BusId], [SourceCity], [BoardingPoint], [DestinationId], [DroppingPoint], [DepartureTime], [ArrivalTime], [Duration], [Fare], [IsActive])
SELECT 
    8, -- GSRTC AC Seater
    c.CityName,
    c.MorningPoint,
    d.DestinationId,
    d.DestinationName + N' Tourist Point',
    N'01:30 PM',
    N'07:00 PM',
    N'5h 30m',
    c.BaseFare + 180.00,
    1
FROM @Cities c
CROSS JOIN [dbo].[Destinations] d
WHERE d.IsActive = 1;

-- TYPE 3: AC SLEEPER (Night 09:30 PM - Overnight Sleeper)
INSERT INTO [dbo].[Routes] ([BusId], [SourceCity], [BoardingPoint], [DestinationId], [DroppingPoint], [DepartureTime], [ArrivalTime], [Duration], [Fare], [IsActive])
SELECT 
    2, -- Patel Tours & Travels (AC Sleeper 2+1)
    c.CityName,
    c.EveningPoint,
    d.DestinationId,
    d.DestinationName + N' Main Gate',
    N'09:30 PM',
    N'04:30 AM',
    N'7h 00m',
    c.BaseFare + 380.00,
    1
FROM @Cities c
CROSS JOIN [dbo].[Destinations] d
WHERE d.IsActive = 1;

-- TYPE 4: VOLVO MULTI-AXLE / SLEEPER (Night 10:45 PM - Luxury Volvo)
INSERT INTO [dbo].[Routes] ([BusId], [SourceCity], [BoardingPoint], [DestinationId], [DroppingPoint], [DepartureTime], [ArrivalTime], [Duration], [Fare], [IsActive])
SELECT 
    5, -- Shrinath Solitaire Volvo (Volvo Multi-Axle AC)
    c.CityName,
    c.EveningPoint,
    d.DestinationId,
    d.DestinationName + N' Main Gate',
    N'10:45 PM',
    N'05:30 AM',
    N'6h 45m',
    c.BaseFare + 520.00,
    1
FROM @Cities c
CROSS JOIN [dbo].[Destinations] d
WHERE d.IsActive = 1;
GO

-- Check total generated routes
SELECT COUNT(*) AS TotalRoutesGenerated FROM [dbo].[Routes];
GO