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
        const user = await User.findById(payload.sub);
        if(!user || !user.is_active){
            return res.status(401).json({
                success: false, message: "Compte invalide ou desactivé."
            })
        }
        req.user = {
            id: user._id.toString(),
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

/**
 * Identifie l'utilisateur si un jeton valide est fourni, sans jamais bloquer la requête.
 * Utile pour les routes publiques dont la réponse dépend du rôle.
 */
export async function optionalAuth(req, res, next){
    try{
        const header = req.headers.authorization || "";
        const [scheme , token] = header.split(" ");
        if (scheme === "Bearer" && token){
            const payload = jwt.verify(token, process.env.jwt_SECRET);
            const user = await User.findById(payload.sub);
            if(user && user.is_active){
                req.user = { id: user._id.toString(), role: user.role };
            }
        }
    }
    catch(_error){
        // jeton absent, invalide ou expiré : la requête est traitée comme anonyme
    }
    next();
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