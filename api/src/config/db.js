import mongoose from "mongoose";

export async function connectDB(){
    try{
        await mongoose.connect(process.env.MONGODB_URI);
        console.log("MongoDb connecté");
    }
    catch(error){
        console.error("Echec de connection mongoDB: ", error.message);
        process.exit(1);
    }
}