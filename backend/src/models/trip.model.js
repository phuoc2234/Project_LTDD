const mongoose = require("mongoose");

const tripSchema = new mongoose.Schema(
  {
    tripName: { type: String, required: true, trim: true },
    location: { type: String, required: true, trim: true },
    date: { type: String, required: true, trim: true },
    timeFrom: { type: String, required: true, trim: true },
    timeTo: { type: String, required: true, trim: true },
    travelers: { type: Number, required: true, min: 1 },
    fee: { type: String, required: true, trim: true },
    language: { type: String, required: true, trim: true },
    guideName: { type: String, required: true, trim: true },
    avatar: { type: String, required: true, trim: true },
    imageUrl: { type: String, required: true, trim: true },
    attractions: [{ type: String, trim: true }],
    status: {
      type: String,
      required: true,
      trim: true,
      enum: ["waiting", "offers", "confirmed", "finished"],
      default: "waiting",
    },
    paidPercent: { type: Number, min: 0, max: 100, default: 0 },
    offers: [
      {
        guideName: { type: String, trim: true },
        avatar: { type: String, trim: true },
        rating: { type: Number, min: 0, max: 5, default: 5 },
        reviews: { type: Number, min: 0, default: 0 },
        feePerHour: { type: String, trim: true },
        note: { type: String, trim: true },
        selected: { type: Boolean, default: false },
      },
    ],
    category: {
      type: String,
      required: true,
      trim: true,
      enum: ["current", "next", "past", "wish"],
    },
  },
  {
    versionKey: false,
    timestamps: true,
  }
);

module.exports = mongoose.model("Trip", tripSchema);
