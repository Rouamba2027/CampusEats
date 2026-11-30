import { registerUser, loginUser, refreshSession, logoutSession, saveUserFcmToken, removeUserFcmToken } from "../modules/auth/auth.service.js";
import { requestPasswordReset, resetPassword } from "../modules/auth/password-reset.service.js";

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

export async function forgotPassword(req, res, next) {
    try {
        const result = await requestPasswordReset(req.body?.email);
        res.status(200).json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}

export async function changeForgottenPassword(req, res, next) {
    try {
        const result = await resetPassword(req.body || {});
        res.status(200).json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}

export async function refresh(req, res, next) {
    try {
        const { refreshToken } = req.body || {};
        const result = await refreshSession(refreshToken);
        res.status(200).json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}

export async function logout(req, res, next) {
    try {
        const { refreshToken, fcmToken } = req.body || {};
        const result = await logoutSession(refreshToken, fcmToken);
        res.status(200).json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}

export async function me(req, res) {
    res.status(200).json({ success: true, data: req.user });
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
