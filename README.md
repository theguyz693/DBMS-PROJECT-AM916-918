# 🚗 College Ride Sharing System
A full-stack mini-project designed for DBMS course requirements.  
This system enables passengers and drivers from different colleges to coordinate rides, manage bookings, handle payments, and maintain ride history — all backed by a fully implemented SQL database with procedures, triggers, and functions.

---

## 🧠 **Project Overview**
The College Ride Sharing System is a platform where:

- **Passengers** can search rides, create rides, book seats, and view history.
- **Drivers** can view assigned rides, complete rides, and create new ones.
- **Admins/Backend** uses SQL procedures, triggers, and functions for:
  - Booking validation  
  - Fare calculation  
  - Ride status auditing  
  - Preventing overbooking (via transactions + row locking)

This project demonstrates relational modeling, real-world constraints, transaction safety, and a fully interactive frontend connected to a backend API.

---

## 📌 **Key Features**
### **Passenger**
- 🔍 Search available rides  
- ➕ Create a new ride  
- 💺 Book seats  
- ⭐ Rate drivers and rides  
- 📜 View ride history  

### **Driver**
- 📊 Dashboard for assigned rides  
- 🔧 Create rides for passengers  
- ✔ Complete rides  

### **Database Features**
- Complete **ER Diagram + Relation Schema**  
- 10+ tables  
- 10+ stored procedures  
- 6+ functions  
- 4+ triggers  
- Views for analytics (driver stats, payments, active rides)  
- Transaction-safe operations (`FOR UPDATE`, `COMMIT/ROLLBACK`)

---

## 🧰 **Tech Stack**

### **Frontend**
- HTML5, CSS3, JavaScript  
- Fully responsive modern UI  
- Modular tab-based interface  

### **Backend**
- Node.js + Express  
- REST API endpoints  
- Connects to MySQL using mysql2  

### **Database**
- MySQL  
- Full DDL + DML  
- Procedures, Functions, Triggers, Views  
- Ride history audit table  

---

## 🛠 **How to Run Locally**

### **1. Clone the repo**
```bash
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>
 npm install
 node server.js
 oopen -> index.html
