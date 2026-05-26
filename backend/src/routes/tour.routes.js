const express = require("express");
const mongoose = require("mongoose");
const Tour = require("../models/tour.model");

const router = express.Router();

const requiredFields = ["imageUrl", "title", "date", "price", "days"];

const validateRequiredFields = (payload) => {
  const missingFields = requiredFields.filter((field) => {
    const value = payload[field];
    return typeof value !== "string" || value.trim().length === 0;
  });

  return missingFields;
};

router.get("/", async (_req, res) => {
  try {
    const tours = await Tour.find().sort({ createdAt: -1 });
    return res.status(200).json(tours);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach tour that bai.",
      error: error.message,
    });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id tour khong hop le." });
    }

    const tour = await Tour.findById(id);
    if (!tour) {
      return res.status(404).json({ message: "Khong tim thay tour." });
    }

    return res.status(200).json(tour);
  } catch (error) {
    return res.status(500).json({
      message: "Lay chi tiet tour that bai.",
      error: error.message,
    });
  }
});

router.post("/", async (req, res) => {
  try {
    const missingFields = validateRequiredFields(req.body);
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu tao tour khong hop le.",
        missingFields,
      });
    }

    const createdTour = await Tour.create({
      imageUrl: req.body.imageUrl.trim(),
      title: req.body.title.trim(),
      date: req.body.date.trim(),
      price: req.body.price.trim(),
      days: req.body.days.trim(),
    });

    return res.status(201).json(createdTour);
  } catch (error) {
    return res.status(500).json({
      message: "Tao tour that bai.",
      error: error.message,
    });
  }
});

router.patch("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id tour khong hop le." });
    }

    const updatableFields = ["imageUrl", "title", "date", "price", "days"];
    const payload = {};

    for (const field of updatableFields) {
      if (req.body[field] != null) {
        if (
          typeof req.body[field] !== "string" ||
          req.body[field].trim().length === 0
        ) {
          return res.status(400).json({
            message: `Truong ${field} khong hop le.`,
          });
        }
        payload[field] = req.body[field].trim();
      }
    }

    if (Object.keys(payload).length === 0) {
      return res.status(400).json({
        message: "Khong co truong hop le de cap nhat.",
      });
    }

    const updatedTour = await Tour.findByIdAndUpdate(id, payload, {
      new: true,
      runValidators: true,
    });

    if (!updatedTour) {
      return res.status(404).json({ message: "Khong tim thay tour." });
    }

    return res.status(200).json(updatedTour);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat tour that bai.",
      error: error.message,
    });
  }
});

router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id tour khong hop le." });
    }

    const deletedTour = await Tour.findByIdAndDelete(id);
    if (!deletedTour) {
      return res.status(404).json({ message: "Khong tim thay tour." });
    }

    return res.status(200).json({
      message: "Xoa tour thanh cong.",
      data: deletedTour,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Xoa tour that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
