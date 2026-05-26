const mongoose = require("mongoose");

const guideSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    location: { type: String, required: true, trim: true },
    reviews: { type: Number, required: true, min: 0, default: 0 },
    cardImage: { type: String, required: true, trim: true },
    avatarAsset: { type: String, required: true, trim: true },
    headerAsset: { type: String, required: true, trim: true },
  },
  {
    versionKey: false,
    timestamps: true,
  }
);

module.exports = mongoose.model("Guide", guideSchema);
