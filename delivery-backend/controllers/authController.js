import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import db from "../config/db.js"; // MUHIIM: Halkan ayaan ka soo dhoofsanay database-ka

// Register function oo async ah
export const register = async (req, res) => {
  const { fullname, email, password, phone, address } = req.body;

  try {
    const hash = await bcrypt.hash(password, 10);

    const result = await db.query(
      "INSERT INTO users (fullname, email, password, phone, address) VALUES (?,?,?,?,?)",
      [fullname, email, hash, phone, address]
    );

    // Get the newly created user data
    const [newUserRows] = await db.query("SELECT id, fullname, email, phone, address, role FROM users WHERE id = ?", [result[0].insertId]);
    const newUser = newUserRows[0];

    res.json({
      message: "User registered successfully",
      user: {
        id: newUser.id,
        name: newUser.fullname,
        email: newUser.email,
        phone: newUser.phone,
        address: newUser.address,
        role: newUser.role
      }
    });
  } catch (err) {
    console.error("Register Error:", err.message);
    res.status(500).json({ error: err.message });
  }
};

// Login function
export const login = async (req, res) => {
  const { email, password } = req.body;

  try {
    const [rows] = await db.query("SELECT * FROM users WHERE email = ?", [email]);

    if (rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const user = rows[0];

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({ error: "Invalid password" });
    }

    const token = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET || "secret_key_123",
      { expiresIn: "1h" }
    );

    res.json({
      message: "Login successful",
      token,
      user: {
        id: user.id,
        name: user.fullname,
        email: user.email,
        phone: user.phone,
        address: user.address,
        role: user.role
      }
    });

  } catch (err) {
    console.error("Login Error:", err.message);
    res.status(500).json({ error: err.message });
  }
};



export const updateProfile = async (req, res) => {
  const { id, fullname, phone, address } = req.body;

  if (!id) {
    return res.status(400).json({ error: "User ID is required" });
  }

  try {
    let query = "UPDATE users SET fullname = ?, phone = ?, address = ?";
    let params = [fullname, phone, address];

    if (req.file) {
      query += ", profile_image = ?";
      // Save relative path or full URL. Usually relative path 'uploads/filename'
      // Windows backslashes need to be handled if sending to frontend, but multer gives path with system separators.
      // Better to normalize to forward slashes for URL usage.
      const normalizedPath = req.file.path.replace(/\\/g, "/");
      params.push(normalizedPath);
    }

    query += " WHERE id = ?";
    params.push(id);

    await db.query(query, params);

    const [rows] = await db.query("SELECT * FROM users WHERE id = ?", [id]);
    const user = rows[0];

    res.json({
      message: "Profile updated successfully",
      user: {
        id: user.id,
        name: user.fullname,
        email: user.email,
        phone: user.phone,
        address: user.address,
        role: user.role,
        profile_image: user.profile_image
      }
    });

  } catch (err) {
    console.error("Update Profile Error:", err.message);
    res.status(500).json({ error: err.message });
  }
};