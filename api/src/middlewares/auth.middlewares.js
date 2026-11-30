import jwt from "jsonwebtoken";
import User from "../models/user.models.js";

export async function protect(req, res, next){
    try{
        const header = req.headers.authorization || "";
        const [scheme , token] = header.split(" ");
        if (scheme !== "Bearer" || !token){
            return res.status(401).json({
                success: false, message: "Authentification requise."
            });
        }
        const payload = jwt.verify(token, process.env.jwt_SECRET);
        const user = await User.findById(payload.sub).select("+tokenVersion");
        if(!user || !user.is_active){
            return res.status(401).json({
                success: false, message: "Compte invalide ou desactivé."
            })
        }
        if ((payload.tokenVersion ?? 0) !== (user.tokenVersion ?? 0)) {
            return res.status(401).json({
                success: false,
                message: "Session révoquée. Veuillez vous reconnecter.",
            });
        }
        req.user = {
            id: user._id.toString(),
            firstName: user.firstName,
            lastName: user.lastName,
            fullName: `${user.firstName || ''} ${user.lastName || ''}`.trim(),
            email: user.email,
            phone: user.phone,
            identifier: user.identifier,
            role: user.role
        };
        next()
    }
    catch(error){
        if (error instanceof jwt.JsonWebTokenError) {
            return res.status(401).json({success: false, message: "Token invalide ou expiré."});
        }
        next(error);
    }

}

export function allowRoles(...roles){
    return (req, res, next)=>{
        if(!req.user || !roles.includes(req.user.role)){
            return res.status(403).json({
                success:false, message:"Accès interdit"
            })
        }
        next();
    }
}
