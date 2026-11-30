import "./config/load-env.js";
import app from "./app.js";
import { connectDB } from "./config/db.js";
const PORT = process.env.PORT || 3000;

await connectDB();

app.listen(PORT, ()=>{
    console.log(`Serveur lancé sur http://localhost:${PORT}`);
});
