import Menu from "../../models/menu.models.js";


//creation de memu
export async function createMenu(data){
    return Menu.create(data)
}

export async function listPublishedMenus(from, to){
    const filter ={isPublished:true};
    if(from || to){
        filter.date ={};
        if(from) filter.date.$gte =new Date(from);
        if(to) filter.date.$lte =new Date(to);
    }
    return Menu.find(filter).populate("dishes").sort({date: 1});
}

export async function publishedMenu(id){
    const menu = await Menu.findByIdAndUpdate(id, {isPublished:true}, {new: true}).populate("dishes");
    if (!menu){
        const error =new Error("Menu introuvable.");
        error.statusCode =404;
        throw error;
    }
    return menu
}