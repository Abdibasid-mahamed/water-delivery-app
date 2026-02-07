import bcrypt from "bcryptjs";
import db from "./config/db.js";

// Script to create admin user
async function createAdminUser() {
    const adminEmail = "admin@delivery.com";
    const adminPassword = "admin123";
    const adminName = "Admin User";

    try {
        // Check if admin already exists
        const [existingAdmin] = await db.query(
            "SELECT * FROM users WHERE email = ?",
            [adminEmail]
        );

        if (existingAdmin.length > 0) {
            console.log("✅ Admin user already exists!");
            console.log(`📧 Email: ${adminEmail}`);
            process.exit(0);
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(adminPassword, 10);

        // Insert admin user
        await db.query(
            "INSERT INTO users (fullname, email, password, phone, address, role) VALUES (?, ?, ?, ?, ?, ?)",
            [adminName, adminEmail, hashedPassword, "0000000000", "Admin Office", "admin"]
        );

        console.log("✅ Admin user created successfully!");
        console.log(`📧 Email: ${adminEmail}`);
        console.log(`🔑 Password: ${adminPassword}`);
        console.log("\n⚠️  Please change the password after first login!");

        process.exit(0);
    } catch (error) {
        console.error("❌ Error creating admin user:", error.message);
        process.exit(1);
    }
}

createAdminUser();
