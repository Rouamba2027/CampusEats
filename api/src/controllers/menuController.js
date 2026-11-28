import { Dish } from '../models/Dish.js';
import { ApiError } from '../utils/ApiError.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

const DAYS = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];

export const getWeeklyMenu = asyncHandler(async (req, res) => {
  const dishes = await Dish.find({ isAvailable: true }).sort({ day: 1, createdAt: 1 });
  const todayIndex = new Date().getDay() - 1;
  const today = todayIndex >= 0 && todayIndex < DAYS.length ? DAYS[todayIndex] : null;
  const menu = DAYS.map((day) => ({
    day,
    isToday: day === today,
    dishes: dishes.filter((d) => d.day === day),
  }));
  return sendSuccess(res, { message: 'Menu de la semaine', data: { menu } });
});

export const getDayMenu = asyncHandler(async (req, res) => {
  const { day } = req.params;
  if (!DAYS.includes(day)) throw new ApiError(400, 'Jour invalide');
  const dishes = await Dish.find({ day, isAvailable: true }).sort({ createdAt: 1 });
  return sendSuccess(res, { message: `Menu du ${day}`, data: { day, dishes } });
});

export const getDishById = asyncHandler(async (req, res) => {
  const dish = await Dish.findById(req.params.id);
  if (!dish) throw new ApiError(404, 'Plat introuvable');
  return sendSuccess(res, { message: 'Détail du plat', data: { dish } });
});

export const createDish = asyncHandler(async (req, res) => {
  const { name, description, priceFcfa, imageUrl, day, isAvailable } = req.body;
  if (!name || priceFcfa === undefined || !day) throw new ApiError(400, 'name, priceFcfa et day sont requis');
  if (!DAYS.includes(day)) throw new ApiError(400, 'Jour invalide');
  const dish = await Dish.create({ name, description, priceFcfa, imageUrl, day, isAvailable });
  return sendSuccess(res, { status: 201, message: 'Plat créé', data: { dish } });
});

export const updateDish = asyncHandler(async (req, res) => {
  const dish = await Dish.findByIdAndUpdate(req.params.id, req.body, { new: true, runValidators: true });
  if (!dish) throw new ApiError(404, 'Plat introuvable');
  return sendSuccess(res, { message: 'Plat mis à jour', data: { dish } });
});

export const deleteDish = asyncHandler(async (req, res) => {
  const dish = await Dish.findByIdAndDelete(req.params.id);
  if (!dish) throw new ApiError(404, 'Plat introuvable');
  return sendSuccess(res, { message: 'Plat supprimé' });
});
