import mongoose from "mongoose";

export async function connectDB(){
    try{
        const uri = process.env.MONGO_URI || process.env.MONGODB_URI;
        if (!uri) {
            throw new Error("MONGO_URI (ou MONGODB_URI) est absent. Vérifiez le fichier .env ou les variables d'environnement.");
        }
        await mongoose.connect(uri);
        console.log("MongoDb connecté");
    }
    catch(error){
        console.error("Echec de connection mongoDB: ", error.message);
        process.exit(1);
    }
}
