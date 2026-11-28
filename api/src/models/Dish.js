import mongoose from 'mongoose';

const dishSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    description: { type: String, default: '' },
    priceFcfa: { type: Number, required: true, min: 0 },
    imageUrl: { type: String, default: '' },
    day: { type: String, enum: ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'], required: true },
    isAvailable: { type: Boolean, default: true },
  },
  { timestamps: true }
);

export const Dish = mongoose.model('Dish', dishSchema);
