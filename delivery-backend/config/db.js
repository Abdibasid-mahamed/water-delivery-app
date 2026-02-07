import mysql from "mysql2";
import dotenv from "dotenv";

dotenv.config();

const db = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "123", // Hubi in password-kaaga uu yahay 123
  database: process.env.DB_NAME || "water_delivery"
});

// Hubi xiriirka (Optional)
db.getConnection((err, connection) => {
  if (err) {
    console.error(" Database connection failed:", err.message);
  } else {
    console.log(" Connected to MySQL Database");
    connection.release();
  }
});

export default db.promise();