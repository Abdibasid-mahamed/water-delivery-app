import express from "express";
import { verifyAdmin } from "../middleware/adminMiddleware.js";
import {
    getAllOrders,
    updateOrderStatus,
    createProduct,
    updateProduct,
    deleteProduct,
    getAllUsers,
    deleteUser,
    getAnalytics
} from "../controllers/adminController.js";
import upload from "../middleware/upload.js";

const router = express.Router();

// All routes require admin authentication
router.use(verifyAdmin);

// ==================== ORDER ROUTES ====================
router.get("/orders", getAllOrders);
router.put("/orders/:id/status", updateOrderStatus);

// ==================== PRODUCT ROUTES ====================
router.post("/products", upload.single('image'), createProduct);
router.put("/products/:id", upload.single('image'), updateProduct);
router.delete("/products/:id", deleteProduct);

// ==================== USER ROUTES ====================
router.get("/users", getAllUsers);
router.delete("/users/:id", deleteUser);

// ==================== ANALYTICS ROUTES ====================
router.get("/analytics", getAnalytics);

export default router;
