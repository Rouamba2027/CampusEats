import { TimeSlot } from '../models/TimeSlot.js';
import { ApiError } from '../utils/ApiError.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getSlots = asyncHandler(async (req, res) => {
  const filter = { isActive: true };
  if (req.query.date) {
    const date = new Date(req.query.date);
    if (Number.isNaN(date.getTime())) throw new ApiError(400, 'Date invalide');
    const next = new Date(date);
    next.setDate(next.getDate() + 1);
    filter.date = { $gte: date, $lt: next };
  }
  const slots = await TimeSlot.find(filter).sort({ label: 1 });
  return sendSuccess(res, { message: 'Créneaux disponibles', data: { slots } });
});

export const createSlot = asyncHandler(async (req, res) => {
  const { label, capacity, date, isActive } = req.body;
  if (!label || capacity === undefined) throw new ApiError(400, 'label et capacity sont requis');
  const slot = await TimeSlot.create({ label, capacity, date, isActive });
  return sendSuccess(res, { status: 201, message: 'Créneau créé', data: { slot } });
});

export const updateSlot = asyncHandler(async (req, res) => {
  const slot = await TimeSlot.findByIdAndUpdate(req.params.id, req.body, { new: true, runValidators: true });
  if (!slot) throw new ApiError(404, 'Créneau introuvable');
  return sendSuccess(res, { message: 'Créneau mis à jour', data: { slot } });
});
