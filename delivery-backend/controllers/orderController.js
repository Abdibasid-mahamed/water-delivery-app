// 1. SAXITANKA IMPORT-KA: Ka soo dhoofso db faylka config, kuna dar .js
import db from "../config/db.js";

export const createOrder = async (req, res) => {
  const { user_id, product_id, quantity, total_price } = req.body;

  try {
    // 2. MAADAAMA UU DB-GU YAHAY PROMISE, ISTICMAAL AWAIT
    await db.query(
      "INSERT INTO orders (user_id, product_id, quantity, total_price) VALUES (?, ?, ?, ?)",
      [user_id, product_id, quantity, total_price]
    );
    res.json({ message: "Order created successfully" });
  } catch (err) {
    // 3. QABASHADA ERROR-KA
    console.error("Order Creation Error:", err.message);
    res.status(500).json({ error: err.message });
  }
};

export const getOrdersByUser = async (req, res) => {
  const userId = req.params.userId;

  try {
    const [results] = await db.query(
      `SELECT o.*, p.name as product_name, p.price, p.image_url as image 
       FROM orders o 
       JOIN products p ON o.product_id = p.id 
       WHERE o.user_id = ?`,
      [userId]
    );
    res.json(results);
  } catch (err) {
    console.error("Get Orders Error:", err.message);
    res.status(500).json({ error: err.message });
  }
};