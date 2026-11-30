export function notFound(req, res){
    res.status(404).json({
        success:false,
        message: `Route introuvable ${req.method} ${req.originalUrl}`
    });
}

export function errorHandler(err, req, res, next){
    console.error(err);
    if(err.code ===11000){
        return res.status(409).json({
            success: false,
            message:"Cette valeur existe déjà"
        });
    }
    res.status(err.statusCode || 500).json({
        success:false,
        message: err.message || "Erreur interne du serveur"
    });
};
