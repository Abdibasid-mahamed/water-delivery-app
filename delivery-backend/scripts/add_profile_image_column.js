
import db from "./config/db.js";

async function addColumn() {
    try {
        await db.query("ALTER TABLE users ADD COLUMN profile_image VARCHAR(255) DEFAULT NULL");
        console.log("Column profile_image added successfully");
        process.exit(0);
    } catch (err) {
        if (err.code === 'ER_DUP_FIELDNAME') {
            console.log("Column already exists");
            process.exit(0);
        } else {
            console.error(err);
            process.exit(1);
        }
    }
}

addColumn();
