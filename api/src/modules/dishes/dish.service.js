import Dish from "../../models/dish.models.js"

//fonction de creations des plats
export async function createDish(data){
    return Dish.create(data)
}

export async function listAvailableDishes(){
    return Dish.find({isAvailable:true}).sort({name: 1});
}

export async function updateDish(id, data){
    const dish =await Dish.findByIdAndUpdate(id, data,{new: true, runValidators:true});
    if(!dish){
        const error = new Error("Plat introuvable");
        error.statusCode =401;
        throw error;
    };
    return dish;
}
