import "./config/load-env.js";
import bcrypt from "bcrypt";
import mongoose from "mongoose";
import User from "./models/user.models.js";
import Dish from "./models/dish.models.js";
import Menu from "./models/menu.models.js";
import TimeSlot from "./models/timeSlot.models.js";

async function seed() {
    try {
        const mongoUri = process.env.MONGO_URI || process.env.MONGODB_URI;
        if (!mongoUri) {
            throw new Error("MONGO_URI (ou MONGODB_URI) est absent.");
        }
        await mongoose.connect(mongoUri);
        console.log("Connected to MongoDB for seeding...");

        // Clear existing collections
        await Promise.all([
            User.deleteMany({}),
            Dish.deleteMany({}),
            Menu.deleteMany({}),
            TimeSlot.deleteMany({})
        ]);
        console.log("Cleared old data.");

        // Users
        const passwordStudent = await bcrypt.hash("password123", 12);
        const passwordStaff = await bcrypt.hash("staff123", 12);
        const passwordAdmin = await bcrypt.hash("admin123", 12);

        const student = await User.create({
            firstName: "Amina",
            lastName: "Diallo",
            email: "amina@campus.edu",
            phone: "+22670000001",
            password: passwordStudent,
            role: "student"
        });

        const staff = await User.create({
            firstName: "M.",
            lastName: "Koné",
            email: "kone@campus.edu",
            phone: "+22670000002",
            identifier: "STAFF001",
            password: passwordStaff,
            role: "staff"
        });

        const admin = await User.create({
            firstName: "Mme",
            lastName: "Traoré",
            email: "admin@campus.edu",
            phone: "+22670000003",
            identifier: "ADMIN001",
            password: passwordAdmin,
            role: "admin"
        });

        console.log("Users created: student, staff, admin.");

        // Dishes
        const dishesData = [
            { name: "Poulet Yassa", description: "Poulet mariné au citron et aux oignons, servi avec du riz.", price: 2500, imageUrl: "https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=800", category: "Plat" },
            { name: "Riz sauce arachide", description: "Riz blanc accompagné d'une sauce arachide onctueuse.", price: 2000, imageUrl: "https://images.unsplash.com/photo-1512058564366-18510be2db19?w=800", category: "Plat" },
            { name: "Attiéké poisson", description: "Attiéké frais avec poisson braisé et légumes.", price: 2500, imageUrl: "https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=800", category: "Plat" },
            { name: "Pâtes bolognaise", description: "Pâtes al dente avec sauce tomate et viande hachée.", price: 1500, imageUrl: "https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800", category: "Plat" },
            { name: "Thiéboudienne", description: "Riz au poisson, légumes et sauce tomate traditionnelle.", price: 2500, imageUrl: "https://images.unsplash.com/photo-1633945274405-b6c8069047b0?w=800", category: "Plat" },
            { name: "Salade César", description: "Salade croquante, poulet grillé, parmesan et croûtons.", price: 1500, imageUrl: "https://images.unsplash.com/photo-1550304943-4f24f54ddde9?w=800", category: "Entrée" },
            { name: "Mafé bœuf", description: "Bœuf tendre dans une sauce arachide, servi avec du riz.", price: 2500, imageUrl: "https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800", category: "Plat" },
            { name: "Omelette garnie", description: "Omelette aux légumes frais, servie avec frites.", price: 1500, imageUrl: "https://images.unsplash.com/photo-1510693206972-df098062cb71?w=800", category: "Plat" },
            { name: "Poisson braisé", description: "Poisson braisé aux épices, accompagnement au choix.", price: 2500, imageUrl: "https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=800", category: "Plat" },
            { name: "Couscous légumes", description: "Couscous léger avec légumes de saison.", price: 1500, imageUrl: "https://images.unsplash.com/photo-1582576163090-09d3b6f8a969?w=800", category: "Plat" }
        ];

        const createdDishes = await Dish.insertMany(dishesData);
        console.log(`Created ${createdDishes.length} dishes.`);

        // Menus for Monday - Friday
        const dayNames = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi"];
        const now = new Date();
        const startOfWeek = new Date(now);
        const dayOfWeek = (now.getDay() + 6) % 7; // 0 is Monday
        startOfWeek.setDate(now.getDate() - dayOfWeek);
        startOfWeek.setHours(0, 0, 0, 0);

        for (let i = 0; i < 5; i++) {
            const menuDate = new Date(startOfWeek);
            menuDate.setDate(startOfWeek.getDate() + i);

            // Pair dishes for this day
            const dayDishes = [createdDishes[i * 2]._id, createdDishes[i * 2 + 1]._id];

            await Menu.create({
                title: `Menu du ${dayNames[i]}`,
                date: menuDate,
                description: `Menu spécial ${dayNames[i]} à la cantine`,
                dishes: dayDishes,
                isPublished: true
            });
        }
        console.log("Weekly menus created and published.");

        // Time slots for today and next 7 days
        const slotRanges = [
            { startTime: "11h00", endTime: "12h00" },
            { startTime: "12h00", endTime: "13h00" },
            { startTime: "13h00", endTime: "14h00" },
            { startTime: "14h00", endTime: "15h00" }
        ];

        for (let d = 0; d < 7; d++) {
            const slotDate = new Date(startOfWeek);
            slotDate.setDate(startOfWeek.getDate() + d);

            for (const range of slotRanges) {
                await TimeSlot.create({
                    date: slotDate,
                    startTime: range.startTime,
                    endTime: range.endTime,
                    capacity: 30,
                    reserved: 5,
                    isOpen: true
                });
            }
        }
        console.log("Time slots created.");

        console.log("Seeding complete successfully!");
        process.exit(0);
    } catch (err) {
        console.error("Seeding error:", err);
        process.exit(1);
    }
}

seed();
