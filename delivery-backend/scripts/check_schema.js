
import db from "./config/db.js";

async function checkSchema() {
    try {
        const [rows] = await db.query("DESCRIBE users");
        console.log(rows);
        process.exit();
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkSchema();
