export function getCancellationDeadline(timeSlot) {
    if (!timeSlot?.date || typeof timeSlot.startTime !== "string") return null;

    const slotDate = new Date(timeSlot.date);
    const match = /^([01]?\d|2[0-3])h([0-5]\d)$/.exec(timeSlot.startTime);
    if (Number.isNaN(slotDate.getTime()) || !match) return null;

    slotDate.setHours(Number(match[1]), Number(match[2]), 0, 0);
    return new Date(slotDate.getTime() - 60 * 60 * 1000);
}
