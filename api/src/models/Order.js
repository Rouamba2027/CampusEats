import mongoose from 'mongoose';

const orderItemSchema = new mongoose.Schema(
  {
    dish: { type: mongoose.Schema.Types.ObjectId, ref: 'Dish', required: true },
    name: { type: String, required: true },
    priceFcfa: { type: Number, required: true },
    quantity: { type: Number, required: true, min: 1 },
  },
  { _id: false }
);

const orderSchema = new mongoose.Schema(
  {
    number: { type: String, required: true, unique: true },
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    items: { type: [orderItemSchema], required: true },
    slot: { type: mongoose.Schema.Types.ObjectId, ref: 'TimeSlot', required: true },
    slotLabel: { type: String, required: true },
    status: {
      type: String,
      enum: ['received', 'preparing', 'ready', 'picked_up', 'cancelled'],
      default: 'received',
    },
    totalFcfa: { type: Number, required: true, min: 0 },
  },
  { timestamps: true }
);

export const Order = mongoose.model('Order', orderSchema);
