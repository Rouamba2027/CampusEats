import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import User from "../../models/user.models.js";

export async function registerUser(data){
    const email = data.email.toLowerCase().trim();
    const existing = await User.findOne({email})

    if (existing){
        const error =new Error("Cet email est déja utilisé.")
        error.statusCode =409
        throw error;
    }
    const password = await bcrypt.hash(data.password, 12);
    const user =await User.create({
        firstName : data.firstName,
        lastName : data.lastName,
        email,
        phone: data.phone,
        password,
        role : "student"
    });
    return publicUser(user)
}

export async function loginUser(email, plainPassword){
    const user = await User.findOne({
        email : email.toLowerCase().trim()
    }).select("+password");


    if(!user || !user.is_active){
        const error= new Error("Identifiants invalides.");
        error.statusCode =401;
        throw error;   
    }

    const valid = await bcrypt.compare(plainPassword, user.password);
    if(!valid){
        const error =new Error("Mot de passe incorecte");
        error.statusCode =401;
        throw error
    }
    const token= jwt.sign(
        {
            sub:user._id.toString(), 
            role: user.role
        },
        process.env.jwt_SECRET,
        {expiresIn:process.env.jwt_EXPIRE_IN || "1d"}
    );
    return {user : publicUser(user), token}
}

function publicUser(user){
    return {
        id: user._id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        phone: user.phone,
        role: user.role
        
    };
}
