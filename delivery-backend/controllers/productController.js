
// import db from "./authController.js"
// import db from "../config/db.js"; 


// export const getProducts = (req, res) => {
//   db.query("SELECT * FROM products", (err, results) => {
//     if (err) return res.status(500).json({ error: err.message });
//     res.json(results);
//   });
// };

import db from "../config/db.js"; 


export const getProducts = async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM products");
        res.json(rows);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};