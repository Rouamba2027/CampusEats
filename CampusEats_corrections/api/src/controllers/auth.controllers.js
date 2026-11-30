import { registerUser, loginUser, refreshSession, logoutSession } from "../modules/auth/auth.service.js";
import { saveFcmToken, removeFcmToken } from "../modules/notifications/notification.service.js";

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
        const {email, password} = req.body ?? {};
        const result = await loginUser(email, password);
        res.status(200).json({success: true , data : result})
    }
    catch(error){
        next(error)
    }
}

export async function refresh(req, res, next){
    try{
        const result = await refreshSession(req.body?.refreshToken);
        res.status(200).json({success: true, data: result});
    }
    catch(error){
        next(error);
    }
}

export async function logout(req, res, next){
    try{
        await logoutSession(req.body?.refreshToken, req.body?.fcmToken);
        res.status(200).json({success: true, data: {loggedOut: true}});
    }
    catch(error){
        next(error);
    }
}

export async function registerDeviceToken(req, res, next){
    try{
        await saveFcmToken(req.user.id, req.body?.token);
        res.status(200).json({success: true, data: {registered: true}});
    }
    catch(error){
        next(error);
    }
}

export async function unregisterDeviceToken(req, res, next){
    try{
        await removeFcmToken(req.user.id, req.body?.token);
        res.status(200).json({success: true, data: {removed: true}});
    }
    catch(error){
        next(error);
    }
}
