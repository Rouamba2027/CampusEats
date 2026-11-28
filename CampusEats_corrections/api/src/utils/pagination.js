export const DEFAULT_LIMIT = 50;
export const MAX_LIMIT = 100;

/**
 * Lit ?page=&limit= dans la requête.
 * La taille de page est plafonnée à MAX_LIMIT ; les valeurs invalides retombent sur les défauts.
 */
export function parsePagination(query = {}) {
    const page = Math.max(1, Number.parseInt(query.page, 10) || 1);
    const requested = Number.parseInt(query.limit, 10) || DEFAULT_LIMIT;
    const limit = Math.min(Math.max(1, requested), MAX_LIMIT);
    return { page, limit, skip: (page - 1) * limit };
}

export function buildMeta({ page, limit }, total) {
    return { page, limit, total, totalPages: Math.max(1, Math.ceil(total / limit)) };
}

export function escapeRegex(text) {
    return String(text).replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
