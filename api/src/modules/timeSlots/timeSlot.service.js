import TimeSlot from "../../models/timeSlot.models.js";


export async function createSlot(data){
    return TimeSlot.create(data);
}

export async function listOpenSlots(date){
    const filter = {isOpen:true, $expr: {$lt:["$reserved", "$capacity"]}};
    if (date){
        const start = new Date(date);
        if (Number.isNaN(start.getTime())) {
            const error = new Error("Date de créneau invalide.");
            error.statusCode = 400;
            throw error;
        }
        start.setHours(0, 0, 0, 0);
        const end = new Date(start);
        end.setDate(end.getDate() + 1);
        filter.date={$gte: start, $lt: end};
    }
    return TimeSlot.find(filter).sort({date: 1, startTime:1});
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
