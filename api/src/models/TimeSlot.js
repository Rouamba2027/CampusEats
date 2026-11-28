import mongoose from 'mongoose';

const timeSlotSchema = new mongoose.Schema(
  {
    label: { type: String, required: true, trim: true },
    capacity: { type: Number, required: true, min: 0 },
    reserved: { type: Number, default: 0, min: 0 },
    date: { type: Date },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true }
);

timeSlotSchema.virtual('remaining').get(function remaining() {
  return Math.max(this.capacity - this.reserved, 0);
});

timeSlotSchema.set('toJSON', { virtuals: true });
timeSlotSchema.set('toObject', { virtuals: true });

export const TimeSlot = mongoose.model('TimeSlot', timeSlotSchema);
