import mongoose from "mongoose";

const settingsSchema = new mongoose.Schema({
  _id: { type: String, default: "campuseats" },
  restaurantName: { type: String, default: "CampusEats", trim: true },
  address: { type: String, default: "", trim: true },
  phone: { type: String, default: "", trim: true },
  openingTime: { type: String, default: "11:00" },
  closingTime: { type: String, default: "14:00" },
  notificationsEnabled: { type: Boolean, default: true },
  cashPaymentEnabled: { type: Boolean, default: true },
}, { timestamps: true, _id: false });

export default mongoose.model("AdminSettings", settingsSchema);
