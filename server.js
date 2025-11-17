const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());
app.use(express.static('.'));

// ======================================================
// DATABASE CONNECTION (No changes)
// ======================================================
const dbConfig = {
  host: '127.0.0.1',
  user: 'root',
  password: 'Pranav2107*',
  database: 'CollegeRideShare2'
};

// Error helper
const sendDbError = (res, error) => {
  console.error('Database Error:', error.message);
  if (error.code === 'ER_DUP_ENTRY') {
    return res.status(400).json({ error: 'This phone number or email is already registered.' });
  }
  if (error.sqlState === '45000') {
    return res.status(400).json({ error: error.message });
  }
  return res.status(500).json({ error: 'Database server error' });
};

// ======================================================
// RIDE APIS (Find, Create, Book, Complete) (No changes)
// ======================================================

// 1. API: FIND RIDES
app.get('/api/rides', async (req, res) => {
  const { pickup, dropoff } = req.query;
  if (!pickup || !dropoff) {
    return res.status(400).json({ error: 'Pickup and Dropoff locations are required.' });
  }
  try {
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = 'CALL get_available_rides(?, ?)';
    const [results] = await connection.execute(sqlQuery, [pickup, dropoff]);
    await connection.end();
    res.json(results[0]);
  } catch (error) {
    sendDbError(res, error);
  }
});

// 2. API: CREATE RIDE
app.post('/api/rides', async (req, res) => {
  try {
    const { passengerId, driverId, pickup, dropoff, distance, ridetime, rideType, shareable } = req.body;
    if (!passengerId || !driverId || !pickup || !dropoff || !distance || !ridetime || !rideType || !shareable) {
      return res.status(400).json({ error: 'All fields are required.' });
    }
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = 'CALL create_ride_advanced(?, ?, ?, ?, ?, ?, ?, ?)';
    const params = [passengerId, driverId, pickup, dropoff, distance, ridetime, rideType, shareable];
    const [results] = await connection.execute(sqlQuery, params);
    await connection.end();
    res.status(201).json(results[0][0]); 
  } catch (error) {
    sendDbError(res, error);
  }
});

// 3. API: BOOK A RIDE
app.post('/api/rides/book', async (req, res) => {
  try {
    const { rideId, passengerId } = req.body;
    if (!rideId || !passengerId) {
      return res.status(400).json({ error: 'Ride ID and Passenger ID are required.' });
    }
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = 'CALL book_ride_seat(?, ?)';
    const [results] = await connection.execute(sqlQuery, [rideId, passengerId]);
    await connection.end();
    res.json(results[0][0]);
  } catch (error) {
    sendDbError(res, error);
  }
});

// 4. API: COMPLETE A RIDE
app.post('/api/rides/complete', async (req, res) => {
  try {
    const { rideId } = req.body;
    if (!rideId) {
      return res.status(400).json({ error: 'Ride ID is required.' });
    }
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = 'CALL complete_ride_advanced(?)';
    const [results] = await connection.execute(sqlQuery, [rideId]);
    await connection.end();
    res.json(results[0][0]);
  } catch (error) {
    sendDbError(res, error);
  }
});

// ======================================================
// DRIVER & PASSENGER APIS (History, Rating) (No changes)
// ======================================================

// 5. API: DRIVER DASHBOARD
app.get('/api/driver/rides', async (req, res) => {
  const { driverId } = req.query;
  if (!driverId) {
    return res.status(400).json({ error: 'Driver ID is required.' });
  }
  try {
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = `
      SELECT r.*, p.Name AS PassengerName 
      FROM Ride r
      JOIN Passenger p ON r.PassengerID = p.PassengerID
      WHERE r.DriverID = ?
      ORDER BY r.RideTime DESC
    `;
    const [rides] = await connection.execute(sqlQuery, [driverId]);
    await connection.end();
    res.json(rides); 
  } catch (error) {
    sendDbError(res, error);
  }
});

// 6. API: GET PASSENGER'S RIDE HISTORY
app.get('/api/passenger/rides', async (req, res) => {
  const { passengerId } = req.query;
  if (!passengerId) {
    return res.status(400).json({ error: 'Passenger ID is required.' });
  }
  try {
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = `
      SELECT r.*, d.Name AS DriverName, 
             (SELECT RatingID FROM Rating rt WHERE rt.RideID = r.RideID AND rt.RatedBy = 'Passenger' LIMIT 1) AS RatingID
      FROM Ride r
      JOIN Driver d ON r.DriverID = d.DriverID
      WHERE r.PassengerID = ?
      ORDER BY r.RideTime DESC
    `;
    const [rides] = await connection.execute(sqlQuery, [passengerId]);
    await connection.end();
    res.json(rides);
  } catch (error) {
    sendDbError(res, error);
  }
});

// 7. API: ADD A RATING
app.post('/api/ratings', async (req, res) => {
  try {
    const { rideId, ratedBy, ratedTo, score, review } = req.body;
    if (!rideId || !ratedBy || !ratedTo || !score) {
      return res.status(400).json({ error: 'RideID, RatedBy, RatedTo, and Score are required.' });
    }
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = 'CALL add_rating(?, ?, ?, ?, ?)';
    const params = [rideId, ratedBy, ratedTo, score, review || ''];
    const [results] = await connection.execute(sqlQuery, params);
    await connection.end();
    res.status(201).json(results[0][0]);
  } catch (error) {
    sendDbError(res, error);
  }
});


// ======================================================
// 8. API: REGISTER AS PASSENGER (Updated)
// ======================================================
app.post('/api/passengers', async (req, res) => {
  try {
    const { name, phone, email, studentId, collegeId } = req.body;
    if (!name || !phone || !email || !collegeId) {
      return res.status(400).json({ error: 'Name, Phone, Email, and College ID are required.' });
    }
    
    // NEW: Phone number validation
    if (!/^\d{10}$/.test(phone)) {
      return res.status(400).json({ error: 'Phone number must be exactly 10 digits.' });
    }
    
    const connection = await mysql.createConnection(dbConfig);
    const sqlQuery = `
      INSERT INTO Passenger (Name, Phone, Email, StudentID, CollegeID, WalletBalance) 
      VALUES (?, ?, ?, ?, ?, 0.00)
    `;
    const params = [name, phone, email, studentId || null, collegeId];
    
    const [results] = await connection.execute(sqlQuery, params);
    await connection.end();
    
    res.status(201).json({ newPassengerId: results.insertId });
    
  } catch (error) {
    sendDbError(res, error);
  }
});

// ======================================================
// 9. API: REGISTER AS DRIVER (Updated)
// ======================================================
app.post('/api/drivers', async (req, res) => {
  try {
    // NEW: Added vehicleId
    const { name, phone, email, licenseNumber, collegeId, driverType, vehicleId } = req.body;
    if (!name || !phone || !email || !licenseNumber || !driverType || !vehicleId) {
      return res.status(400).json({ error: 'All fields are required.' });
    }
    
    // NEW: Phone number validation
    if (!/^\d{10}$/.test(phone)) {
      return res.status(400).json({ error: 'Phone number must be exactly 10 digits.' });
    }
    
    const connection = await mysql.createConnection(dbConfig);
    // NEW: Added VehicleID to the insert
    const sqlQuery = `
      INSERT INTO Driver (Name, Phone, Email, LicenseNumber, VehicleID, CollegeID, DriverType, IsAvailable)
      VALUES (?, ?, ?, ?, ?, ?, ?, TRUE)
    `;
    const params = [name, phone, email, licenseNumber, vehicleId, collegeId || null, driverType];
    
    const [results] = await connection.execute(sqlQuery, params);
    await connection.end();
    
    res.status(201).json({ newDriverId: results.insertId });
    
  } catch (error) {
    sendDbError(res, error);
  }
});


// Start the server
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});