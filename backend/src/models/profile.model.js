const mongoose = require("mongoose");

const photoSchema = new mongoose.Schema(
  {
    imageUrl: { type: String, required: true, trim: true },
  },
  { _id: true }
);

const journeySchema = new mongoose.Schema(
  {
    title: { type: String, required: true, trim: true },
    location: { type: String, required: true, trim: true },
    date: { type: String, required: true, trim: true },
    imageUrl: { type: String, required: true, trim: true },
    likes: { type: Number, default: 0, min: 0 },
  },
  { _id: true }
);

const profileSchema = new mongoose.Schema(
  {
    fullName: { type: String, required: true, trim: true },
    email: { type: String, required: true, trim: true, lowercase: true, unique: true },
    role: { type: String, default: "Traveler", trim: true },
    avatarUrl: { type: String, required: true, trim: true },
    coverUrl: { type: String, required: true, trim: true },
    notificationsEnabled: { type: Boolean, default: true },
    languages: [{ type: String, trim: true }],
    photos: [photoSchema],
    journeys: [journeySchema],
  },
  {
    versionKey: false,
    timestamps: true,
  }
);

module.exports = mongoose.model("Profile", profileSchema);
