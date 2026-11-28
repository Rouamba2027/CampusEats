import { ApiError } from '../utils/ApiError.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';
import { Dish } from '../models/Dish.js';
import { Order } from '../models/Order.js';
import { TimeSlot } from '../models/TimeSlot.js';

function buildOrderNumber() {
  const now = Date.now().toString().slice(-6);
  const rand = Math.floor(Math.random() * 900 + 100);
  return `#CE2025-${now}${rand}`;
}

function slotStartDate(slotLabel, referenceDate = new Date()) {
  const [start] = slotLabel.split('-');
  const [h, m] = start.replace('h', ':').split(':');
  const date = new Date(referenceDate);
  date.setHours(Number(h || 0), Number(m || 0), 0, 0);
  return date;
}

export const createOrder = asyncHandler(async (req, res) => {
  const { items, slotId } = req.body;
  if (!Array.isArray(items) || items.length === 0) throw new ApiError(400, 'Le panier ne peut pas être vide');
  if (!slotId) throw new ApiError(400, 'slotId est requis');

  const slot = await TimeSlot.findById(slotId);
  if (!slot || !slot.isActive) throw new ApiError(404, 'Créneau introuvable');
  if (slot.remaining <= 0) throw new ApiError(409, 'Ce créneau est complet');

  const dishIds = items.map((i) => i.dishId);
  const dishes = await Dish.find({ _id: { $in: dishIds }, isAvailable: true });
  const dishMap = new Map(dishes.map((d) => [d._id.toString(), d]));

  const orderItems = items.map((item) => {
    const dish = dishMap.get(String(item.dishId));
    if (!dish) throw new ApiError(400, `Plat invalide: ${item.dishId}`);
    const quantity = Number(item.quantity || 1);
    if (quantity < 1) throw new ApiError(400, 'Quantité invalide');
    return {
      dish: dish._id,
      name: dish.name,
      priceFcfa: dish.priceFcfa,
      quantity,
    };
  });

  const totalFcfa = orderItems.reduce((sum, i) => sum + i.priceFcfa * i.quantity, 0);
  slot.reserved += 1;
  await slot.save();

  const order = await Order.create({
    number: buildOrderNumber(),
    user: req.user._id,
    items: orderItems,
    slot: slot._id,
    slotLabel: slot.label,
    status: 'received',
    totalFcfa,
  });

  const populated = await order.populate('slot');
  return sendSuccess(res, { status: 201, message: 'Commande créée', data: { order: populated } });
});

export const getMyOrders = asyncHandler(async (req, res) => {
  const orders = await Order.find({ user: req.user._id }).populate('slot').sort({ createdAt: -1 });
  return sendSuccess(res, { message: 'Mes commandes', data: { orders } });
});

export const getAllOrders = asyncHandler(async (req, res) => {
  const filter = {};
  if (req.query.status) filter.status = req.query.status;
  if (req.query.slot) filter.slot = req.query.slot;
  const orders = await Order.find(filter).populate('user', 'fullName email role identifier').populate('slot').sort({ createdAt: -1 });
  return sendSuccess(res, { message: 'Commandes', data: { orders } });
});

export const getOrderById = asyncHandler(async (req, res) => {
  const order = await Order.findById(req.params.id).populate('user', 'fullName email role').populate('slot');
  if (!order) throw new ApiError(404, 'Commande introuvable');
  const isOwner = order.user._id.toString() === req.user._id.toString();
  const isStaff = ['staff', 'admin'].includes(req.user.role);
  if (!isOwner && !isStaff) throw new ApiError(403, 'Accès refusé');
  return sendSuccess(res, { message: 'Détail commande', data: { order } });
});

export const cancelOrder = asyncHandler(async (req, res) => {
  const order = await Order.findById(req.params.id).populate('slot');
  if (!order) throw new ApiError(404, 'Commande introuvable');
  const isOwner = order.user.toString() === req.user._id.toString();
  const isStaff = ['staff', 'admin'].includes(req.user.role);
  if (!isOwner && !isStaff) throw new ApiError(403, 'Accès refusé');
  if (['cancelled', 'picked_up', 'ready'].includes(order.status)) {
    throw new ApiError(409, 'Cette commande ne peut plus être annulée');
  }
  const start = slotStartDate(order.slotLabel, order.createdAt);
  if (new Date() > new Date(start.getTime() - 60 * 60 * 1000)) {
    throw new ApiError(409, 'Annulation impossible à moins d\'1 h du créneau');
  }
  order.status = 'cancelled';
  await order.save();
  await TimeSlot.findByIdAndUpdate(order.slot._id || order.slot, { $inc: { reserved: -1 } });
  return sendSuccess(res, { message: 'Commande annulée', data: { order } });
});

export const updateOrderStatus = asyncHandler(async (req, res) => {
  const { status } = req.body;
  const allowed = ['received', 'preparing', 'ready', 'picked_up', 'cancelled'];
  if (!allowed.includes(status)) throw new ApiError(400, 'Statut invalide');
  const order = await Order.findById(req.params.id);
  if (!order) throw new ApiError(404, 'Commande introuvable');
  order.status = status;
  await order.save();
  return sendSuccess(res, { message: 'Statut mis à jour', data: { order } });
});
