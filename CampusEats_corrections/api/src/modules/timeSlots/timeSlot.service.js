import TimeSlot from "../../models/timeSlot.models.js";
import { pick, badRequest, SLOT_TIME_PATTERN } from "../../utils/validation.js";


export async function createSlot(data){
    const input = pick(data, ["date", "startTime", "endTime", "capacity", "isOpen"]);
    if (Number.isNaN(new Date(input.date).getTime())) {
        throw badRequest("Date de créneau invalide.");
    }
    for (const field of ["startTime", "endTime"]) {
        if (typeof input[field] !== "string" || !SLOT_TIME_PATTERN.test(input[field])) {
            throw badRequest(`${field} invalide : utilisez le format HHhMM (ex. 11h30).`);
        }
    }
    if (!Number.isInteger(input.capacity) || input.capacity < 1) {
        throw badRequest("La capacité doit être un entier supérieur ou égal à 1.");
    }
    return TimeSlot.create(input);
}

export async function listOpenSlots(date, { skip = 0, limit = 50 } = {}){
    const filter = {isOpen:true, $expr: {$lt:["$reserved", "$capacity"]}};
    if (date){
        const start = new Date(date);
        const end = new Date(start);
        end.setDate(end.getDate() + 1);
        filter.date={$gte: start, $lt: end};
    }
    const [items, total] = await Promise.all([
        TimeSlot.find(filter).sort({date: 1, startTime:1}).skip(skip).limit(limit),
        TimeSlot.countDocuments(filter)
    ]);
    return { items, total };
};

export async function closeSlot(id){
    const slot = await TimeSlot.findByIdAndUpdate(id, {isOpen:false},{new:true});
    if(!slot){
        const error =new Error("Créneau introuvable.");
        error.statusCode =404;
        throw error;
    }
    return slot;
}