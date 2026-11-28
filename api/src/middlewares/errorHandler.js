export function notFound(req, res){
    res.status(404).json({
        success:false,
        message: `Route introuvable ${req.method} ${req.originalUrl}`
    });
}

export function errorHandler(err, req, res, next){
    if (err.statusCode && err.statusCode < 500) {
        console.warn(`[${req.method} ${req.originalUrl}] ${err.statusCode} - ${err.message}`);
    } else {
        console.error(`[${req.method} ${req.originalUrl}] 500 Internal Error:`, err);
    }

    if(err.code === 11000){
        return res.status(409).json({
            success: false,
            message: "Cette valeur existe déjà."
        });
    }
    if (err.name === 'CastError') {
        return res.status(400).json({
            success: false,
            message: "Identifiant ou paramètre de requête invalide."
        });
    }
    if (err.name === 'ValidationError') {
        const messages = Object.values(err.errors || {}).map(e => e.message).join(', ');
        return res.status(400).json({
            success: false,
            message: messages || "Erreur de validation des données."
        });
    }

    const statusCode = err.statusCode || 500;
    const message = statusCode === 500 && process.env.NODE_ENV === 'production'
        ? "Erreur interne du serveur."
        : (err.message || "Erreur interne du serveur.");

    res.status(statusCode).json({
        success: false,
        message
    });
};

