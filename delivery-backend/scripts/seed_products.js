import db from '../config/db.js';

const products = [
    { name: 'CAAFI', price: 0.5, image_url: 'images/1.jpg' },
    { name: 'Daasani', price: 1.0, image_url: 'images/2.jpg' },
    { name: 'Big Water', price: 2.0, image_url: 'images/8.jpg' },
    { name: '1 Liter', price: 0.5, image_url: 'images/1.jpg' },
    { name: '10 Liter', price: 55.0, image_url: 'images/4.png' },
    { name: 'Jima', price: 7.0, image_url: 'images/5.png' }
];

async function seed() {
    try {
        console.log("Cleaning products table...");
        await db.query("DELETE FROM products");
        await db.query("ALTER TABLE products AUTO_INCREMENT = 1");

        console.log("Seeding products...");
        for (const p of products) {
            await db.query(
                "INSERT INTO products (name, price, image_url) VALUES (?, ?, ?)",
                [p.name, p.price, p.image_url]
            );
            console.log(`Added: ${p.name}`);
        }

        console.log("Seeding complete!");
    } catch (error) {
        console.error("Seeding failed:", error.message);
    } finally {
        process.exit();
    }
}

seed();
