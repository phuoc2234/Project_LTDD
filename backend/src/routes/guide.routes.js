const express = require("express");
const mongoose = require("mongoose");
const Guide = require("../models/guide.model");

const router = express.Router();

const defaultGuides = [
  {
    name: "Tuan Tran",
    location: "Danang, Vietnam",
    reviews: 127,
    cardImage: "assets/images/Tuan.png",
    avatarAsset: "assets/images/Tuan Tran 2.png",
    headerAsset: "assets/images/dragon-bridge-03 2.png",
  },
  {
    name: "Emmy",
    location: "Hanoi, Vietnam",
    reviews: 127,
    cardImage: "assets/images/Emmy.png",
    avatarAsset: "assets/images/Emmy.png",
    headerAsset: "assets/images/hoguom.png",
  },
];

const ensureDefaultGuides = async () => {
  const count = await Guide.countDocuments();
  if (count === 0) {
    await Guide.insertMany(defaultGuides);
  }
};

router.get("/", async (_req, res) => {
  try {
    await ensureDefaultGuides();
    const guides = await Guide.find().sort({ createdAt: -1 });
    return res.status(200).json(guides);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach guides that bai.",
      error: error.message,
    });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id guide khong hop le." });
    }
    const guide = await Guide.findById(id);
    if (!guide) {
      return res.status(404).json({ message: "Khong tim thay guide." });
    }
    return res.status(200).json(guide);
  } catch (error) {
    return res.status(500).json({
      message: "Lay chi tiet guide that bai.",
      error: error.message,
    });
  }
});

router.post("/", async (req, res) => {
  try {
    const payload = req.body || {};
    const requiredFields = [
      "name",
      "location",
      "reviews",
      "cardImage",
      "avatarAsset",
      "headerAsset",
    ];

    const missingFields = requiredFields.filter((field) => {
      if (field === "reviews") {
        return Number.isNaN(Number(payload.reviews));
      }
      return typeof payload[field] !== "string" || payload[field].trim().length === 0;
    });

    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu tao guide khong hop le.",
        missingFields,
      });
    }

    const createdGuide = await Guide.create({
      name: payload.name.trim(),
      location: payload.location.trim(),
      reviews: Number(payload.reviews),
      cardImage: payload.cardImage.trim(),
      avatarAsset: payload.avatarAsset.trim(),
      headerAsset: payload.headerAsset.trim(),
    });

    return res.status(201).json(createdGuide);
  } catch (error) {
    return res.status(500).json({
      message: "Tao guide that bai.",
      error: error.message,
    });
  }
});

router.patch("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id guide khong hop le." });
    }

    const payload = {};
    const updatableStringFields = [
      "name",
      "location",
      "cardImage",
      "avatarAsset",
      "headerAsset",
    ];

    for (const field of updatableStringFields) {
      if (req.body[field] != null) {
        if (typeof req.body[field] !== "string" || req.body[field].trim().length === 0) {
          return res.status(400).json({ message: `Truong ${field} khong hop le.` });
        }
        payload[field] = req.body[field].trim();
      }
    }

    if (req.body.reviews != null) {
      const reviews = Number(req.body.reviews);
      if (Number.isNaN(reviews) || reviews < 0) {
        return res.status(400).json({ message: "Truong reviews khong hop le." });
      }
      payload.reviews = reviews;
    }

    if (Object.keys(payload).length === 0) {
      return res.status(400).json({ message: "Khong co truong hop le de cap nhat." });
    }

    const updatedGuide = await Guide.findByIdAndUpdate(id, payload, {
      new: true,
      runValidators: true,
    });

    if (!updatedGuide) {
      return res.status(404).json({ message: "Khong tim thay guide." });
    }

    return res.status(200).json(updatedGuide);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat guide that bai.",
      error: error.message,
    });
  }
});

router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id guide khong hop le." });
    }

    const deletedGuide = await Guide.findByIdAndDelete(id);
    if (!deletedGuide) {
      return res.status(404).json({ message: "Khong tim thay guide." });
    }

    return res.status(200).json({
      message: "Xoa guide thanh cong.",
      data: deletedGuide,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Xoa guide that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
