import { registerUser, loginUser, saveUserFcmToken, removeUserFcmToken } from "../modules/auth/auth.service.js";

export async function register(req, res, next){
    try{
        const user= await registerUser(req.body);
        res.status(201).json({success:true, data:user})
    }
    catch(error){
        next(error)
    };
}

export async function login(req, res, next){
    try{
        const {email, password} = req.body;
        const result = await loginUser(email, password);
        res.status(200).json({success: true , data : result})
    }
    catch(error){
        next(error)
    }
}

export async function saveFcmToken(req, res, next) {
    try {
        const fcmToken = req.body?.fcmToken;
        await saveUserFcmToken(req.user.id, fcmToken);
        res.status(200).json({ success: true, data: { registered: true } });
    } catch (error) {
        next(error);
    }
}

export async function removeFcmToken(req, res, next) {
    try {
        const fcmToken = req.body?.fcmToken;
        await removeUserFcmToken(req.user.id, fcmToken);
        res.status(200).json({ success: true, data: { removed: true } });
    } catch (error) {
        next(error);
    }
}