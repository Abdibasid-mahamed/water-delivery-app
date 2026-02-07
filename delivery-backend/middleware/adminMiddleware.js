import jwt from "jsonwebtoken";

// Middleware to verify admin access
export const verifyAdmin = async (req, res, next) => {
    try {
        // Get token from Authorization header
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({ error: 'No token provided' });
        }

        const token = authHeader.split(' ')[1];

        // Verify token
        const decoded = jwt.verify(token, process.env.JWT_SECRET || "secret_key_123");

        // Check if user has admin role
        if (decoded.role !== 'admin') {
            return res.status(403).json({ error: 'Admin access required' });
        }

        // Attach user info to request
        req.user = decoded;
        req.userId = decoded.id;
        req.userRole = decoded.role;

        next();
    } catch (error) {
        console.error("Admin Middleware Error:", error.message);
        return res.status(401).json({ error: 'Invalid or expired token' });
    }
};
