export function badRequest(message) {
    const error = new Error(message);
    error.statusCode = 400;
    return error;
}

/** Ne garde que les champs autorisés : les champs inconnus sont ignorés (protection contre le mass-assignment). */
export function pick(source, allowed) {
    const result = {};
    if (!source || typeof source !== "object") return result;
    for (const key of allowed) {
        if (source[key] !== undefined) result[key] = source[key];
    }
    return result;
}

// Les heures de créneau s'écrivent HHhMM (ex. 11h30) : le délai d'annulation en dépend.
export const SLOT_TIME_PATTERN = /^([01]?\d|2[0-3])h([0-5]\d)$/;
