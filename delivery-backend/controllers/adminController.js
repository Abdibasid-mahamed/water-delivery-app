import db from "../config/db.js";

// ==================== ORDER MANAGEMENT ====================

// Get all orders with optional filters
export const getAllOrders = async (req, res) => {
    try {
        const { status, startDate, endDate } = req.query;

        let query = `
      SELECT 
        o.id, 
        o.user_id, 
        o.product_id, 
        o.quantity, 
        o.total_price, 
        o.status, 
        o.created_at,
        u.fullname as user_name,
        u.email as user_email,
        u.phone as user_phone,
        p.name as product_name,
        p.price as product_price,
        p.image_url as product_image
      FROM orders o
      JOIN users u ON o.user_id = u.id
      JOIN products p ON o.product_id = p.id
      WHERE 1=1
    `;

        const params = [];

        if (status) {
            query += " AND o.status = ?";
            params.push(status);
        }

        if (startDate) {
            query += " AND DATE(o.created_at) >= ?";
            params.push(startDate);
        }

        if (endDate) {
            query += " AND DATE(o.created_at) <= ?";
            params.push(endDate);
        }

        if (req.query.userId) {
            query += " AND o.user_id = ?";
            params.push(req.query.userId);
        }

        query += " ORDER BY o.created_at DESC";

        const [orders] = await db.query(query, params);
        res.json(orders);
    } catch (error) {
        console.error("Get All Orders Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// Update order status
export const updateOrderStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;

        if (!['Pending', 'Delivered'].includes(status)) {
            return res.status(400).json({ error: 'Invalid status. Must be Pending or Delivered' });
        }

        await db.query(
            "UPDATE orders SET status = ? WHERE id = ?",
            [status, id]
        );

        res.json({ message: "Order status updated successfully", status });
    } catch (error) {
        console.error("Update Order Status Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// ==================== PRODUCT MANAGEMENT ====================

// Create new product
export const createProduct = async (req, res) => {
    try {
        if (!req.body) {
            console.error("Create Product Error: req.body is undefined. Check middleware.");
            return res.status(500).json({ error: "Server configuration error: body not parsed." });
        }
        const { name, price } = req.body;
        let image_url = req.body.image_url;

        // If a file was uploaded, use its path
        if (req.file) {
            image_url = `uploads/${req.file.filename}`;
        }

        if (!name || typeof name !== 'string' || name.trim() === '') {
            return res.status(400).json({ error: 'Name is required' });
        }

        const numericPrice = parseFloat(price);
        if (isNaN(numericPrice)) {
            return res.status(400).json({ error: 'Valid price is required' });
        }

        const result = await db.query(
            "INSERT INTO products (name, price, image_url) VALUES (?, ?, ?)",
            [name, numericPrice, image_url || null]
        );

        res.status(201).json({
            message: "Product created successfully",
            productId: result[0].insertId
        });
    } catch (error) {
        console.error("Create Product Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// Update product
export const updateProduct = async (req, res) => {
    try {
        const { id } = req.params;
        if (!req.body) {
            console.error("Update Product Error: req.body is undefined. Check middleware.");
            return res.status(500).json({ error: "Server configuration error: body not parsed." });
        }
        const { name, price } = req.body;
        let image_url = req.body.image_url;

        // If a file was uploaded, use its path
        if (req.file) {
            image_url = `uploads/${req.file.filename}`;
        }

        const updates = [];
        const params = [];

        if (name) {
            updates.push("name = ?");
            params.push(name);
        }

        if (price !== undefined && price !== null) {
            const numericPrice = parseFloat(price);
            if (isNaN(numericPrice)) {
                return res.status(400).json({ error: 'Valid price is required' });
            }
            updates.push("price = ?");
            params.push(numericPrice);
        }

        if (image_url !== undefined) {
            updates.push("image_url = ?");
            params.push(image_url);
        }

        if (updates.length === 0) {
            return res.status(400).json({ error: 'No fields to update' });
        }

        params.push(id);

        await db.query(
            `UPDATE products SET ${updates.join(', ')} WHERE id = ?`,
            params
        );

        res.json({ message: "Product updated successfully" });
    } catch (error) {
        console.error("Update Product Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// Delete product
export const deleteProduct = async (req, res) => {
    try {
        const { id } = req.params;

        // Check if product exists in any orders
        const [orders] = await db.query(
            "SELECT COUNT(*) as count FROM orders WHERE product_id = ?",
            [id]
        );

        if (orders[0].count > 0) {
            return res.status(400).json({
                error: 'Cannot delete product with existing orders. Consider marking it as unavailable instead.'
            });
        }

        await db.query("DELETE FROM products WHERE id = ?", [id]);

        res.json({ message: "Product deleted successfully" });
    } catch (error) {
        console.error("Delete Product Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// ==================== USER MANAGEMENT ====================

// Get all users
export const getAllUsers = async (req, res) => {
    try {
        const [users] = await db.query(
            "SELECT id, fullname, email, phone, address, role, created_at FROM users ORDER BY created_at DESC"
        );

        res.json({ data: users });
    } catch (error) {
        console.error("Get All Users Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// Delete user
export const deleteUser = async (req, res) => {
    try {
        const { id } = req.params;

        // Prevent admin from deleting themselves
        if (req.user.id == id) {
            return res.status(400).json({ error: "You cannot delete your own account." });
        }

        // Fetch user to check role
        const [users] = await db.query("SELECT role FROM users WHERE id = ?", [id]);
        if (users.length === 0) {
            return res.status(404).json({ error: "User not found." });
        }

        if (users[0].role === 'admin') {
            return res.status(403).json({ error: "Admin users cannot be deleted." });
        }

        await db.query("DELETE FROM users WHERE id = ?", [id]);

        res.json({ message: "User deleted successfully" });
    } catch (error) {
        console.error("Delete User Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};

// ==================== ANALYTICS ====================

// Get dashboard analytics
export const getAnalytics = async (req, res) => {
    try {
        // Total revenue
        const [revenueResult] = await db.query(
            "SELECT COALESCE(SUM(total_price), 0) as total_revenue FROM orders"
        );

        // Order counts by status
        const [orderStats] = await db.query(
            "SELECT status, COUNT(*) as count FROM orders GROUP BY status"
        );

        // Total users
        const [userCount] = await db.query(
            "SELECT COUNT(*) as count FROM users WHERE role = 'user'"
        );

        // Popular products
        const [popularProducts] = await db.query(`
      SELECT 
        p.id,
        p.name,
        p.price,
        p.image_url,
        COUNT(o.id) as order_count,
        SUM(o.quantity) as total_quantity,
        SUM(o.total_price) as total_revenue
      FROM products p
      LEFT JOIN orders o ON p.id = o.product_id
      GROUP BY p.id
      ORDER BY order_count DESC
      LIMIT 5
    `);

        // Recent orders (last 7 days)
        const [recentOrders] = await db.query(`
      SELECT DATE(created_at) as date, COUNT(*) as count
      FROM orders
      WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
      GROUP BY DATE(created_at)
      ORDER BY date ASC
    `);

        res.json({
            totalRevenue: revenueResult[0].total_revenue,
            orderStats: orderStats,
            totalUsers: userCount[0].count,
            popularProducts: popularProducts,
            recentOrders: recentOrders
        });
    } catch (error) {
        console.error("Get Analytics Error:", error.message);
        res.status(500).json({ error: error.message });
    }
};
