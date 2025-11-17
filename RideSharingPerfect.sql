-- ======================================================
-- ENHANCED COLLEGE RIDE SHARING DATABASE PROJECT
-- Features: Advanced Functions, Procedures, Triggers, Views
-- Author: Enhanced for College Project
-- ======================================================

CREATE DATABASE IF NOT EXISTS CollegeRideShare2;
USE CollegeRideShare2;

-- Clean previous version
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS RideHistory;
DROP TABLE IF EXISTS Rating;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Ride;
DROP TABLE IF EXISTS Driver;
DROP TABLE IF EXISTS Vehicle;
DROP TABLE IF EXISTS Passenger;
DROP TABLE IF EXISTS College;
SET FOREIGN_KEY_CHECKS = 1;

-- ======================================================
-- TABLES (DDL) - Enhanced Structure
-- ======================================================

CREATE TABLE College (
    CollegeID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    City VARCHAR(100),
    State VARCHAR(100),
    ZipCode VARCHAR(10),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Passenger (
    PassengerID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE,
    Email VARCHAR(100) UNIQUE,
    StudentID VARCHAR(20),
    CollegeID INT,
    WalletBalance DECIMAL(10,2) DEFAULT 0.00,
    TotalRides INT DEFAULT 0,
    Rating DECIMAL(3,2) DEFAULT 5.00,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (CollegeID) REFERENCES College(CollegeID)
);

CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    Model VARCHAR(50),
    PlateNumber VARCHAR(20) UNIQUE,
    Capacity INT,
    VehicleType ENUM('Sedan','SUV','Hatchback','Van') DEFAULT 'Sedan',
    Year INT,
    Color VARCHAR(30),
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Driver (
    DriverID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE,
    Email VARCHAR(100) UNIQUE,
    LicenseNumber VARCHAR(30) UNIQUE,
    VehicleID INT,
    CollegeID INT,
    DriverType ENUM('Student','Staff','External'),
    TotalRides INT DEFAULT 0,
    Rating DECIMAL(3,2) DEFAULT 5.00,
    Earnings DECIMAL(10,2) DEFAULT 0.00,
    IsAvailable BOOLEAN DEFAULT TRUE,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID),
    FOREIGN KEY (CollegeID) REFERENCES College(CollegeID)
);

CREATE TABLE Ride (
    RideID INT AUTO_INCREMENT PRIMARY KEY,
    PassengerID INT,
    DriverID INT,
    PickupLocation VARCHAR(100),
    DropoffLocation VARCHAR(100),
    Distance DECIMAL(6,2) DEFAULT 0.00,
    RideTime DATETIME,
    ActualStartTime DATETIME,
    ActualEndTime DATETIME,
    Fare DECIMAL(10,2),
    Status ENUM('Scheduled','Ongoing','Completed','Cancelled','Paid') DEFAULT 'Scheduled',
    RideType ENUM('Intercollege','Intracollege'),
    AvailableSeats INT,
    BookedSeats INT DEFAULT 0,
    Shareable ENUM('Yes','No') DEFAULT 'Yes',
    CancellationReason VARCHAR(200),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID),
    FOREIGN KEY (DriverID) REFERENCES Driver(DriverID),
    INDEX idx_status (Status),
    INDEX idx_ridetime (RideTime)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    RideID INT,
    Amount DECIMAL(10,2),
    Mode ENUM('Cash','UPI','Card','Wallet'),
    Status ENUM('Pending','Completed','Failed','Refunded'),
    TransactionID VARCHAR(50),
    Timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (RideID) REFERENCES Ride(RideID),
    INDEX idx_status (Status)
);

CREATE TABLE Rating (
    RatingID INT AUTO_INCREMENT PRIMARY KEY,
    RideID INT,
    RatedBy ENUM('Passenger','Driver'),
    RatedTo INT,
    Score DECIMAL(2,1) CHECK (Score BETWEEN 1.0 AND 5.0),
    Review TEXT,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (RideID) REFERENCES Ride(RideID)
);

CREATE TABLE RideHistory (
    HistoryID INT AUTO_INCREMENT PRIMARY KEY,
    RideID INT,
    Action VARCHAR(50),
    OldStatus VARCHAR(20),
    NewStatus VARCHAR(20),
    ChangedBy VARCHAR(50),
    Timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (RideID) REFERENCES Ride(RideID)
);

-- ======================================================
-- SAMPLE DATA (DML)
-- ======================================================

-- Colleges
INSERT INTO College (Name, City, State, ZipCode) VALUES 
('PES University', 'Bangalore', 'Karnataka', '560085'),
('RV College of Engineering', 'Bangalore', 'Karnataka', '560059'),
('BMS College of Engineering', 'Bangalore', 'Karnataka', '560019'),
('Christ University', 'Bangalore', 'Karnataka', '560029');

-- Passengers
INSERT INTO Passenger (Name, Phone, Email, StudentID, CollegeID, WalletBalance) VALUES
('Rajath G', '9876543210', 'rajath@pes.edu', 'PES001', 1, 500.00),
('Pranav US', '9876501234', 'pranav@pes.edu', 'PES002', 1, 300.00),
('Sneha R', '9123456780', 'sneha@rvce.edu', 'RVCE001', 2, 450.00),
('Amit K', '9988776655', 'amit@bmsce.edu', 'BMSCE001', 3, 200.00),
('Priya M', '9876123456', 'priya@christ.edu', 'CHR001', 4, 600.00);

-- Vehicles
INSERT INTO Vehicle (Model, PlateNumber, Capacity, VehicleType, Year, Color) VALUES
('Maruti Swift', 'KA01AB1234', 4, 'Hatchback', 2022, 'White'),
('Hyundai i20', 'KA02XY5678', 4, 'Hatchback', 2023, 'Blue'),
('Honda City', 'KA03PQ2468', 5, 'Sedan', 2021, 'Silver'),
('Toyota Innova', 'KA04MN8642', 7, 'Van', 2020, 'Grey'),
('Hyundai Creta', 'KA05RS7531', 5, 'SUV', 2023, 'Red');

-- Drivers
INSERT INTO Driver (Name, Phone, Email, LicenseNumber, VehicleID, CollegeID, DriverType) VALUES
('Arjun S', '9998887776', 'arjun@pes.edu', 'LIC12345', 1, 1, 'Student'),
('Megha T', '9995554443', 'megha@rvce.edu', 'LIC67890', 2, 2, 'Staff'),
('Ravi K', '9887766554', 'ravi@driver.com', 'LIC24680', 3, NULL, 'External'),
('Kiran P', '9776655443', 'kiran@bmsce.edu', 'LIC13579', 4, 3, 'Staff'),
('Deepak N', '9665544332', 'deepak@driver.com', 'LIC98765', 5, NULL, 'External');

-- Rides
INSERT INTO Ride (PassengerID, DriverID, PickupLocation, DropoffLocation, Distance, RideTime, Fare, Status, RideType, AvailableSeats, Shareable) VALUES
(1, 1, 'PES Hostel', 'Electronic City', 15.5, '2025-10-12 08:00:00', 180.00, 'Completed', 'Intracollege', 3, 'Yes'),
(2, 2, 'RVCE Main Gate', 'Majestic', 12.0, '2025-10-12 09:00:00', 150.00, 'Completed', 'Intercollege', 3, 'Yes'),
(3, 3, 'BMSCE', 'Koramangala', 8.5, '2025-10-13 10:30:00', 120.00, 'Scheduled', 'Intercollege', 4, 'Yes'),
(4, 4, 'Christ University', 'Indiranagar', 10.0, '2025-10-14 14:00:00', 140.00, 'Scheduled', 'Intracollege', 6, 'Yes'),
(1, 5, 'PES University', 'Airport', 25.0, '2025-10-15 06:00:00', 350.00, 'Scheduled', 'Intercollege', 4, 'No');

-- Payments
INSERT INTO Payment (RideID, Amount, Mode, Status, TransactionID) VALUES
(1, 180.00, 'UPI', 'Completed', 'TXN001234567'),
(2, 150.00, 'Wallet', 'Completed', 'TXN001234568');

-- ======================================================
-- FUNCTIONS
-- ======================================================

-- 1. Calculate fare per passenger (enhanced)
DROP FUNCTION IF EXISTS calculate_fare_per_passenger;
DELIMITER $$
CREATE FUNCTION calculate_fare_per_passenger(p_rideID INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_fare DECIMAL(10,2);
    DECLARE v_shareable ENUM('Yes','No');
    DECLARE v_booked INT;
    
    SELECT Fare, Shareable, BookedSeats 
    INTO v_fare, v_shareable, v_booked
    FROM Ride WHERE RideID = p_rideID;
    
    IF v_fare IS NULL THEN
        RETURN 0.00;
    END IF;
    
    IF v_shareable = 'Yes' AND v_booked > 0 THEN
        RETURN ROUND(v_fare / (v_booked + 1), 2);
    ELSE
        RETURN v_fare;
    END IF;
END$$
DELIMITER ;

-- 2. Calculate distance-based fare
DROP FUNCTION IF EXISTS calculate_fare_by_distance;
DELIMITER $$
CREATE FUNCTION calculate_fare_by_distance(p_distance DECIMAL(6,2), p_vehicleType VARCHAR(20))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_baseRate DECIMAL(6,2);
    DECLARE v_baseFare DECIMAL(10,2) DEFAULT 50.00;
    
    SET v_baseRate = CASE p_vehicleType
        WHEN 'Hatchback' THEN 10.00
        WHEN 'Sedan' THEN 12.00
        WHEN 'SUV' THEN 15.00
        WHEN 'Van' THEN 18.00
        ELSE 10.00
    END;
    
    RETURN v_baseFare + (p_distance * v_baseRate);
END$$
DELIMITER ;

-- 3. Get driver rating
DROP FUNCTION IF EXISTS get_driver_rating;
DELIMITER $$
CREATE FUNCTION get_driver_rating(p_driverID INT)
RETURNS DECIMAL(3,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_rating DECIMAL(3,2);
    SELECT Rating INTO v_rating FROM Driver WHERE DriverID = p_driverID;
    RETURN IFNULL(v_rating, 5.00);
END$$
DELIMITER ;

-- 4. Check ride availability
DROP FUNCTION IF EXISTS check_seats_available;
DELIMITER $$
CREATE FUNCTION check_seats_available(p_rideID INT)
RETURNS BOOLEAN
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_available INT;
    DECLARE v_booked INT;
    
    SELECT AvailableSeats, BookedSeats 
    INTO v_available, v_booked
    FROM Ride WHERE RideID = p_rideID;
    
    RETURN (v_available - v_booked) > 0;
END$$
DELIMITER ;

-- 5. Calculate driver earnings
DROP FUNCTION IF EXISTS get_driver_total_earnings;
DELIMITER $$
CREATE FUNCTION get_driver_total_earnings(p_driverID INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_earnings DECIMAL(10,2);
    
    SELECT IFNULL(SUM(r.Fare), 0.00) INTO v_earnings
    FROM Ride r
    WHERE r.DriverID = p_driverID 
    AND r.Status = 'Completed';
    
    RETURN v_earnings;
END$$
DELIMITER ;

-- ======================================================
-- STORED PROCEDURES
-- ======================================================

-- 1. Create ride with auto-fare calculation
DROP PROCEDURE IF EXISTS create_ride_advanced;
DELIMITER $$
CREATE PROCEDURE create_ride_advanced(
    IN p_passengerID INT,
    IN p_driverID INT,
    IN p_pickup VARCHAR(100),
    IN p_dropoff VARCHAR(100),
    IN p_distance DECIMAL(6,2),
    IN p_ridetime DATETIME,
    IN p_rideType VARCHAR(20),
    IN p_shareable CHAR(3)
)
BEGIN
    DECLARE v_vehicleID INT;
    DECLARE v_capacity INT;
    DECLARE v_vehicleType VARCHAR(20);
    DECLARE v_fare DECIMAL(10,2);
    DECLARE v_isAvailable BOOLEAN;
    
    -- Check driver availability
    SELECT VehicleID, IsAvailable 
    INTO v_vehicleID, v_isAvailable 
    FROM Driver WHERE DriverID = p_driverID;
    
    IF v_vehicleID IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Invalid driver or no vehicle assigned';
    END IF;
    
    IF v_isAvailable = FALSE THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Driver is not available';
    END IF;
    
    -- Get vehicle details
    SELECT Capacity, VehicleType 
    INTO v_capacity, v_vehicleType
    FROM Vehicle WHERE VehicleID = v_vehicleID;
    
    -- Calculate fare based on distance
    SET v_fare = calculate_fare_by_distance(p_distance, v_vehicleType);
    
    -- Insert ride
    INSERT INTO Ride (
        PassengerID, DriverID, PickupLocation, DropoffLocation, 
        Distance, RideTime, Fare, Status, RideType, 
        AvailableSeats, Shareable
    )
    VALUES (
        p_passengerID, p_driverID, p_pickup, p_dropoff, 
        p_distance, p_ridetime, v_fare, 'Scheduled', p_rideType, 
        v_capacity, p_shareable
    );
    
    SELECT LAST_INSERT_ID() AS NewRideID, v_fare AS CalculatedFare;
END$$
DELIMITER ;

-- 2. Book seat with validation
DROP PROCEDURE IF EXISTS book_ride_seat;
DELIMITER $$
CREATE PROCEDURE book_ride_seat(
    IN p_rideID INT,
    IN p_passengerID INT
)
BEGIN
    DECLARE v_available INT;
    DECLARE v_booked INT;
    DECLARE v_status VARCHAR(20);
    
    -- Lock the row for update
    SELECT AvailableSeats, BookedSeats, Status 
    INTO v_available, v_booked, v_status
    FROM Ride 
    WHERE RideID = p_rideID 
    FOR UPDATE;
    
    -- Validations
    IF v_status NOT IN ('Scheduled', 'Ongoing') THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Ride is not available for booking';
    END IF;
    
    IF (v_available - v_booked) <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No available seats';
    END IF;
    
    -- Update booked seats
    UPDATE Ride 
    SET BookedSeats = BookedSeats + 1 
    WHERE RideID = p_rideID;
    
    SELECT 'Seat booked successfully' AS Message,
           (v_available - v_booked - 1) AS RemainingSeats;
END$$
DELIMITER ;

-- 3. Process payment with wallet support
DROP PROCEDURE IF EXISTS process_payment;
DELIMITER $$
CREATE PROCEDURE process_payment(
    IN p_rideID INT,
    IN p_mode VARCHAR(10),
    IN p_transactionID VARCHAR(50)
)
BEGIN
    DECLARE v_fare DECIMAL(10,2);
    DECLARE v_passengerID INT;
    DECLARE v_walletBalance DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);
    
    -- Get ride details
    SELECT Fare, PassengerID, Status 
    INTO v_fare, v_passengerID, v_status
    FROM Ride WHERE RideID = p_rideID;
    
    IF v_fare IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Ride not found';
    END IF;
    
    IF v_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot pay for cancelled ride';
    END IF;
    
    -- Wallet payment validation
    IF p_mode = 'Wallet' THEN
        SELECT WalletBalance INTO v_walletBalance 
        FROM Passenger WHERE PassengerID = v_passengerID;
        
        IF v_walletBalance < v_fare THEN
            SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Insufficient wallet balance';
        END IF;
        
        -- Deduct from wallet
        UPDATE Passenger 
        SET WalletBalance = WalletBalance - v_fare 
        WHERE PassengerID = v_passengerID;
    END IF;
    
    -- Insert payment record
    INSERT INTO Payment (RideID, Amount, Mode, Status, TransactionID)
    VALUES (p_rideID, v_fare, p_mode, 'Completed', p_transactionID);
    
    -- Update ride status
    UPDATE Ride SET Status = 'Paid' WHERE RideID = p_rideID;
    
    SELECT 'Payment processed successfully' AS Message,
           v_fare AS AmountPaid;
END$$
DELIMITER ;

-- 4. Complete ride and update stats
DROP PROCEDURE IF EXISTS complete_ride_advanced;
DELIMITER $$
CREATE PROCEDURE complete_ride_advanced(IN p_rideID INT)
BEGIN
    DECLARE v_driverID INT;
    DECLARE v_passengerID INT;
    DECLARE v_fare DECIMAL(10,2);
    
    -- Get ride details
    SELECT DriverID, PassengerID, Fare 
    INTO v_driverID, v_passengerID, v_fare
    FROM Ride WHERE RideID = p_rideID;
    
    -- Update ride status
    UPDATE Ride 
    SET Status = 'Completed', 
        ActualEndTime = NOW() 
    WHERE RideID = p_rideID;
    
    -- Update driver stats
    UPDATE Driver 
    SET TotalRides = TotalRides + 1,
        Earnings = Earnings + v_fare
    WHERE DriverID = v_driverID;
    
    -- Update passenger stats
    UPDATE Passenger 
    SET TotalRides = TotalRides + 1 
    WHERE PassengerID = v_passengerID;
    
    SELECT 'Ride completed successfully' AS Message;
END$$
DELIMITER ;

-- 5. Cancel ride with reason
DROP PROCEDURE IF EXISTS cancel_ride_advanced;
DELIMITER $$
CREATE PROCEDURE cancel_ride_advanced(
    IN p_rideID INT,
    IN p_reason VARCHAR(200)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_paymentStatus VARCHAR(20);
    DECLARE v_passengerID INT;
    DECLARE v_amount DECIMAL(10,2);
    
    SELECT Status INTO v_status FROM Ride WHERE RideID = p_rideID;
    
    IF v_status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot cancel completed ride';
    END IF;
    
    -- Check if payment exists
    SELECT Status, Amount INTO v_paymentStatus, v_amount
    FROM Payment WHERE RideID = p_rideID LIMIT 1;
    
    -- Refund if paid
    IF v_paymentStatus = 'Completed' THEN
        SELECT PassengerID INTO v_passengerID 
        FROM Ride WHERE RideID = p_rideID;
        
        UPDATE Passenger 
        SET WalletBalance = WalletBalance + v_amount 
        WHERE PassengerID = v_passengerID;
        
        UPDATE Payment 
        SET Status = 'Refunded' 
        WHERE RideID = p_rideID;
    END IF;
    
    -- Update ride
    UPDATE Ride 
    SET Status = 'Cancelled',
        CancellationReason = p_reason
    WHERE RideID = p_rideID;
    
    SELECT 'Ride cancelled successfully' AS Message;
END$$
DELIMITER ;

-- 6. Add rating
DROP PROCEDURE IF EXISTS add_rating;
DELIMITER $$
CREATE PROCEDURE add_rating(
    IN p_rideID INT,
    IN p_ratedBy VARCHAR(20),
    IN p_ratedTo INT,
    IN p_score DECIMAL(2,1),
    IN p_review TEXT
)
BEGIN
    DECLARE v_avgRating DECIMAL(3,2);
    
    -- Insert rating
    INSERT INTO Rating (RideID, RatedBy, RatedTo, Score, Review)
    VALUES (p_rideID, p_ratedBy, p_ratedTo, p_score, p_review);
    
    -- Update average rating
    IF p_ratedBy = 'Passenger' THEN
        SELECT AVG(Score) INTO v_avgRating
        FROM Rating WHERE RatedTo = p_ratedTo AND RatedBy = 'Passenger';
        
        UPDATE Driver SET Rating = v_avgRating WHERE DriverID = p_ratedTo;
    ELSE
        SELECT AVG(Score) INTO v_avgRating
        FROM Rating WHERE RatedTo = p_ratedTo AND RatedBy = 'Driver';
        
        UPDATE Passenger SET Rating = v_avgRating WHERE PassengerID = p_ratedTo;
    END IF;
    
    SELECT 'Rating added successfully' AS Message, v_avgRating AS NewAvgRating;
END$$
DELIMITER ;

-- 7. Get available rides
DROP PROCEDURE IF EXISTS get_available_rides;
DELIMITER $$
CREATE PROCEDURE get_available_rides(
    IN p_pickup VARCHAR(100),
    IN p_dropoff VARCHAR(100)
)
BEGIN
    SELECT 
        r.RideID,
        r.PickupLocation,
        r.DropoffLocation,
        r.RideTime,
        r.Fare,
        (r.AvailableSeats - r.BookedSeats) AS SeatsAvailable,
        d.Name AS DriverName,
        d.Rating AS DriverRating,
        v.Model AS VehicleModel,
        v.PlateNumber
    FROM Ride r
    JOIN Driver d ON r.DriverID = d.DriverID
    JOIN Vehicle v ON d.VehicleID = v.VehicleID
    WHERE r.Status = 'Scheduled'
    AND r.Shareable = 'Yes'
    AND (r.AvailableSeats - r.BookedSeats) > 0
    AND r.PickupLocation LIKE CONCAT('%', p_pickup, '%')
    AND r.DropoffLocation LIKE CONCAT('%', p_dropoff, '%')
    ORDER BY r.RideTime, r.Fare;
END$$
DELIMITER ;

-- 8. Add money to wallet
DROP PROCEDURE IF EXISTS add_to_wallet;
DELIMITER $$
CREATE PROCEDURE add_to_wallet(
    IN p_passengerID INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Amount must be positive';
    END IF;
    
    UPDATE Passenger 
    SET WalletBalance = WalletBalance + p_amount 
    WHERE PassengerID = p_passengerID;
    
    SELECT 
        'Amount added successfully' AS Message,
        WalletBalance AS NewBalance
    FROM Passenger WHERE PassengerID = p_passengerID;
END$$
DELIMITER ;

-- ======================================================
-- TRIGGERS
-- ======================================================

-- 1. Validate payment amount
DROP TRIGGER IF EXISTS before_payment_insert;
DELIMITER $$
CREATE TRIGGER before_payment_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_fare DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);
    
    SELECT Fare, Status INTO v_fare, v_status 
    FROM Ride WHERE RideID = NEW.RideID;
    
    IF v_fare IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot pay for non-existent ride';
    END IF;
    
    IF v_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot pay for cancelled ride';
    END IF;
    
    IF NEW.Amount != v_fare THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Payment amount must match ride fare';
    END IF;
END$$
DELIMITER ;

-- 2. Log ride status changes
DROP TRIGGER IF EXISTS after_ride_update;
DELIMITER $$
CREATE TRIGGER after_ride_update
AFTER UPDATE ON Ride
FOR EACH ROW
BEGIN
    IF OLD.Status != NEW.Status THEN
        INSERT INTO RideHistory (RideID, Action, OldStatus, NewStatus, ChangedBy)
        VALUES (NEW.RideID, 'Status Change', OLD.Status, NEW.Status, USER());
    END IF;
END$$
DELIMITER ;

-- 3. Update driver availability
DROP TRIGGER IF EXISTS after_ride_insert;
DELIMITER $$
CREATE TRIGGER after_ride_insert
AFTER INSERT ON Ride
FOR EACH ROW
BEGIN
    UPDATE Driver 
    SET IsAvailable = FALSE 
    WHERE DriverID = NEW.DriverID;
END$$
DELIMITER ;

-- 4. Validate ride time
DROP TRIGGER IF EXISTS before_ride_insert;
DELIMITER $$
CREATE TRIGGER before_ride_insert
BEFORE INSERT ON Ride
FOR EACH ROW
BEGIN
    IF NEW.RideTime < NOW() THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Ride time cannot be in the past';
    END IF;
    
    IF NEW.Distance < 0 THEN
        SET NEW.Distance = 0;
    END IF;
END$$
DELIMITER ;

-- 5. Auto-update driver earnings
DROP TRIGGER IF EXISTS after_ride_complete;
DELIMITER $$
CREATE TRIGGER after_ride_complete
AFTER UPDATE ON Ride
FOR EACH ROW
BEGIN
    IF OLD.Status != 'Completed' AND NEW.Status = 'Completed' THEN
        UPDATE Driver 
        SET IsAvailable = TRUE 
        WHERE DriverID = NEW.DriverID;
    END IF;
END$$
DELIMITER ;

-- ======================================================
-- VIEWS FOR REPORTING
-- ======================================================

	-- View: Active rides
	CREATE OR REPLACE VIEW active_rides AS
	SELECT 
		r.RideID,
		p.Name AS PassengerName,
		d.Name AS DriverName,
		r.PickupLocation,
		r.DropoffLocation,
		r.RideTime,
		r.Fare,
		r.Status,
		(r.AvailableSeats - r.BookedSeats) AS SeatsRemaining
	FROM Ride r
	JOIN Passenger p ON r.PassengerID = p.PassengerID
	JOIN Driver d ON r.DriverID = d.DriverID
	WHERE r.Status IN ('Scheduled', 'Ongoing');

-- View: Driver statistics
CREATE OR REPLACE VIEW driver_stats AS
SELECT 
    d.DriverID,
    d.Name,
    d.DriverType,
    d.TotalRides,
    d.Earnings,
    d.Rating,
    v.Model AS VehicleModel,
    c.Name AS College
FROM Driver d
LEFT JOIN Vehicle v ON d.VehicleID = v.VehicleID
LEFT JOIN College c ON d.CollegeID = c.CollegeID;

-- View: Passenger statistics
CREATE OR REPLACE VIEW passenger_stats AS
SELECT 
    p.PassengerID,
    p.Name,
    p.TotalRides,
    p.WalletBalance,
    p.Rating,
    c.Name AS College,
    IFNULL(SUM(pay.Amount), 0) AS TotalSpent
FROM Passenger p
LEFT JOIN College c ON p.CollegeID = c.CollegeID
LEFT JOIN Ride r ON p.PassengerID = r.PassengerID
LEFT JOIN Payment pay ON r.RideID = pay.RideID
WHERE pay.Status = 'Completed'
GROUP BY p.PassengerID;

-- View: Payment summary
CREATE OR REPLACE VIEW payment_summary AS
SELECT 
    p.PaymentID,
    r.RideID,
    pas.Name AS PassengerName,
    p.Amount,
    p.Mode,
    p.Status,
    p.Timestamp
FROM Payment p
JOIN Ride r ON p.RideID = r.RideID
JOIN Passenger pas ON r.PassengerID = pas.PassengerID
ORDER BY p.Timestamp DESC;

-- ======================================================
-- TEST COMMANDS & DEMONSTRATIONS
-- ======================================================

-- Show all tables
SHOW TABLES;

-- View basic data
SELECT 'COLLEGES' AS Section;
SELECT * FROM College;

SELECT 'PASSENGERS' AS Section;
SELECT * FROM Passenger;

SELECT 'DRIVERS' AS Section;
SELECT * FROM Driver;

SELECT 'VEHICLES' AS Section;
SELECT * FROM Vehicle;

SELECT 'EXISTING RIDES' AS Section;
SELECT * FROM Ride;

-- ======================================================
-- FUNCTION TESTS
-- ======================================================

SELECT '========== FUNCTION TESTS ==========' AS Test;

-- Test 1: Calculate fare per passenger
SELECT 'Test 1: Fare per passenger for shared rides' AS TestName;
SELECT 
    RideID, 
    Fare, 
    Shareable,
    BookedSeats,
    calculate_fare_per_passenger(RideID) AS FarePerPassenger
FROM Ride
WHERE Shareable = 'Yes';

-- Test 2: Calculate fare by distance
SELECT 'Test 2: Distance-based fare calculation' AS TestName;
SELECT 
    'Hatchback' AS VehicleType,
    10 AS Distance_KM,
    calculate_fare_by_distance(10, 'Hatchback') AS CalculatedFare
UNION ALL
SELECT 'Sedan', 15, calculate_fare_by_distance(15, 'Sedan')
UNION ALL
SELECT 'SUV', 20, calculate_fare_by_distance(20, 'SUV')
UNION ALL
SELECT 'Van', 25, calculate_fare_by_distance(25, 'Van');

-- Test 3: Check driver ratings
SELECT 'Test 3: Driver ratings' AS TestName;
SELECT 
    DriverID,
    Name,
    get_driver_rating(DriverID) AS Rating
FROM Driver;

-- Test 4: Check seat availability
SELECT 'Test 4: Seat availability check' AS TestName;
SELECT 
    RideID,
    AvailableSeats,
    BookedSeats,
    (AvailableSeats - BookedSeats) AS RemainingSeats,
    check_seats_available(RideID) AS IsAvailable
FROM Ride
WHERE Status = 'Scheduled';

-- Test 5: Driver earnings
SELECT 'Test 5: Driver total earnings' AS TestName;
SELECT 
    DriverID,
    Name,
    Earnings AS RecordedEarnings,
    get_driver_total_earnings(DriverID) AS CalculatedEarnings
FROM Driver;

-- ======================================================
-- PROCEDURE TESTS
-- ======================================================

SELECT '========== PROCEDURE TESTS ==========' AS Test;

-- Test 1: Create new ride with auto-fare calculation
SELECT 'Test 1: Creating new ride with auto-fare' AS TestName;
CALL create_ride_advanced(
    1,                              -- PassengerID
    1,                              -- DriverID
    'PES Main Gate',                -- Pickup
    'Whitefield',                   -- Dropoff
    18.5,                           -- Distance in KM
    '2025-11-01 09:00:00',          -- Ride time
    'Intercollege',                 -- Ride type
    'Yes'                           -- Shareable
);

-- Test 2: Add money to wallet
SELECT 'Test 2: Adding money to passenger wallet' AS TestName;
CALL add_to_wallet(1, 500.00);

-- Test 3: Book a seat
SELECT 'Test 3: Booking a seat on scheduled ride' AS TestName;
CALL book_ride_seat(3, 2);

-- Test 4: Process payment with wallet
SELECT 'Test 4: Processing payment via wallet' AS TestName;
CALL process_payment(3, 'Wallet', 'TXN123456789');

-- Test 5: Get available rides
	SELECT 'Test 5: Finding available rides' AS TestName;
	CALL get_available_rides('Christ University', 'Indiranagar');


-- Test 6: Complete a ride
SELECT 'Test 6: Completing a ride' AS TestName;
CALL complete_ride_advanced(4);

SELECT RideID, PickupLocation, DropoffLocation, Status, Shareable, AvailableSeats, BookedSeats
FROM Ride;

-- Test 7: Add rating to driver
SELECT 'Test 7: Adding rating to driver' AS TestName;
CALL add_rating(1, 'Passenger', 1, 4.5, 'Great ride, safe driving!');

-- Test 8: Cancel a ride with reason
SELECT 'Test 8: Cancelling a scheduled ride' AS TestName;
CALL cancel_ride_advanced(5, 'Passenger unavailable');

-- ======================================================
-- VIEW TESTS
-- ======================================================

SELECT '========== VIEW TESTS ==========' AS Test;

-- Test 1: Active rides
SELECT 'Test 1: Active Rides View' AS TestName;
SELECT * FROM active_rides;

-- Test 2: Driver statistics
SELECT 'Test 2: Driver Statistics View' AS TestName;
SELECT * FROM driver_stats;

-- Test 3: Passenger statistics
SELECT 'Test 3: Passenger Statistics View' AS TestName;
SELECT * FROM passenger_stats;

-- Test 4: Payment summary
SELECT 'Test 4: Payment Summary View' AS TestName;
SELECT * FROM payment_summary LIMIT 10;

-- ======================================================
-- ADVANCED QUERIES FOR ANALYSIS
-- ======================================================

SELECT '========== ADVANCED ANALYTICS ==========' AS Test;

-- Query 1: Most popular routes
SELECT 'Query 1: Most Popular Routes' AS QueryName;
SELECT 
    CONCAT(PickupLocation, ' → ', DropoffLocation) AS Route,
    COUNT(*) AS TotalRides,
    AVG(Fare) AS AvgFare,
    SUM(Fare) AS TotalRevenue
FROM Ride
WHERE Status = 'Completed'
GROUP BY PickupLocation, DropoffLocation
ORDER BY TotalRides DESC
LIMIT 5;

-- Query 2: Top drivers by earnings
SELECT 'Query 2: Top Drivers by Earnings' AS QueryName;
SELECT 
    d.Name,
    d.DriverType,
    d.TotalRides,
    d.Earnings,
    d.Rating,
    ROUND(d.Earnings / NULLIF(d.TotalRides, 0), 2) AS AvgEarningsPerRide
FROM Driver d
WHERE d.TotalRides > 0
ORDER BY d.Earnings DESC
LIMIT 5;

-- Query 3: Passenger spending analysis
SELECT 'Query 3: Top Spending Passengers' AS QueryName;
SELECT 
    p.Name,
    p.TotalRides,
    p.WalletBalance,
    IFNULL(SUM(pay.Amount), 0) AS TotalSpent,
    ROUND(IFNULL(SUM(pay.Amount) / NULLIF(p.TotalRides, 0), 0), 2) AS AvgSpentPerRide
FROM Passenger p
LEFT JOIN Ride r ON p.PassengerID = r.PassengerID
LEFT JOIN Payment pay ON r.RideID = pay.RideID
WHERE pay.Status = 'Completed'
GROUP BY p.PassengerID
ORDER BY TotalSpent DESC
LIMIT 5;

-- Query 4: Peak time analysis
SELECT 'Query 4: Rides by Time of Day' AS QueryName;
SELECT 
    CASE 
        WHEN HOUR(RideTime) BETWEEN 6 AND 9 THEN 'Morning (6-9 AM)'
        WHEN HOUR(RideTime) BETWEEN 10 AND 12 THEN 'Late Morning (10-12 PM)'
        WHEN HOUR(RideTime) BETWEEN 13 AND 16 THEN 'Afternoon (1-4 PM)'
        WHEN HOUR(RideTime) BETWEEN 17 AND 20 THEN 'Evening (5-8 PM)'
        ELSE 'Night (9 PM - 5 AM)'
    END AS TimeSlot,
    COUNT(*) AS TotalRides,
    AVG(Fare) AS AvgFare
FROM Ride
GROUP BY TimeSlot
ORDER BY TotalRides DESC;

-- Query 5: Ride type distribution
SELECT 'Query 5: Ride Type Distribution' AS QueryName;
SELECT 
    RideType,
    COUNT(*) AS TotalRides,
    SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedRides,
    SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledRides,
    ROUND(AVG(Fare), 2) AS AvgFare,
    ROUND(AVG(Distance), 2) AS AvgDistance
FROM Ride
GROUP BY RideType;

-- Query 6: Payment mode preferences
SELECT 'Query 6: Payment Mode Analysis' AS QueryName;
SELECT 
    Mode,
    COUNT(*) AS Transactions,
    SUM(Amount) AS TotalAmount,
    ROUND(AVG(Amount), 2) AS AvgAmount,
    CONCAT(ROUND((COUNT() * 100.0 / (SELECT COUNT() FROM Payment)), 2), '%') AS Percentage
FROM Payment
GROUP BY Mode
ORDER BY Transactions DESC;

-- Query 7: College-wise ride statistics
SELECT 'Query 7: College-wise Statistics' AS QueryName;
SELECT 
    c.Name AS College,
    COUNT(DISTINCT p.PassengerID) AS TotalPassengers,
    COUNT(DISTINCT d.DriverID) AS TotalDrivers,
    COUNT(r.RideID) AS TotalRides,
    IFNULL(SUM(r.Fare), 0) AS TotalRevenue
FROM College c
LEFT JOIN Passenger p ON c.CollegeID = p.CollegeID
LEFT JOIN Driver d ON c.CollegeID = d.CollegeID
LEFT JOIN Ride r ON (p.PassengerID = r.PassengerID OR d.DriverID = r.DriverID)
GROUP BY c.CollegeID
ORDER BY TotalRides DESC;

-- Query 8: Ride history log
SELECT 'Query 8: Recent Ride Status Changes' AS QueryName;
SELECT 
    rh.HistoryID,
    rh.RideID,
    rh.Action,
    rh.OldStatus,
    rh.NewStatus,
    rh.Timestamp
FROM RideHistory rh
ORDER BY rh.Timestamp DESC
LIMIT 10;

-- ======================================================
-- VERIFICATION QUERIES
-- ======================================================

SELECT '========== VERIFICATION QUERIES ==========' AS Test;

-- Final state of all rides
SELECT 'Final Rides Table State' AS QueryName;
SELECT 
    RideID,
    PassengerID,
    DriverID,
    PickupLocation,
    DropoffLocation,
    Fare,
    Status,
    AvailableSeats,
    BookedSeats,
    (AvailableSeats - BookedSeats) AS RemainingSeats
FROM Ride
ORDER BY RideID;

-- Final passenger wallet balances
SELECT 'Final Passenger Wallet Balances' AS QueryName;
SELECT 
    PassengerID,
    Name,
    WalletBalance,
    TotalRides,
    Rating
FROM Passenger
ORDER BY PassengerID;

-- Final driver earnings
SELECT 'Final Driver Earnings' AS QueryName;
SELECT 
    DriverID,
    Name,
    TotalRides,
    Earnings,
    Rating,
    IsAvailable
FROM Driver
ORDER BY DriverID;

-- All payments
SELECT 'All Payments' AS QueryName;
SELECT 
    PaymentID,
    RideID,
    Amount,
    Mode,
    Status,
    Timestamp
FROM Payment
ORDER BY PaymentID;




SELECT '========== TESTS COMPLETED ==========' AS Completion;
SELECT 'Database setup complete! All functions, procedures, and triggers are ready to use.' AS Message



