import express from "express";
import { register, login, updateProfile } from "../controllers/authController.js";
import upload from "../middleware/upload.js";

const router = express.Router();

router.post("/register", register);
router.post("/login", login);
router.put("/profile", upload.single('profile_image'), updateProfile);

export default router;