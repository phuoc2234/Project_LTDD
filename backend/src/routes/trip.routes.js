const express = require("express");
const mongoose = require("mongoose");
const Trip = require("../models/trip.model");

const router = express.Router();
const allowedCategories = ["current", "next", "past", "wish"];
const allowedStatus = ["waiting", "offers", "confirmed", "finished"];

const validateTripPayload = (payload, mode = "create") => {
  const requiredFields = [
    "tripName",
    "location",
    "date",
    "timeFrom",
    "timeTo",
    "fee",
    "language",
    "guideName",
    "avatar",
    "imageUrl",
    "category",
    "status",
  ];

  const missingFields = requiredFields.filter((field) => {
    if (mode === "update" && payload[field] == null) {
      return false;
    }

    const value = payload[field];
    return typeof value !== "string" || value.trim().length === 0;
  });

  if (payload.category != null) {
    const category = String(payload.category).trim();
    if (!allowedCategories.includes(category)) {
      missingFields.push("category(invalid)");
    }
  }

  if (payload.status != null) {
    const status = String(payload.status).trim();
    if (!allowedStatus.includes(status)) {
      missingFields.push("status(invalid)");
    }
  }

  if (payload.travelers != null) {
    const travelers = Number(payload.travelers);
    if (!Number.isInteger(travelers) || travelers < 1) {
      missingFields.push("travelers(invalid)");
    }
  } else if (mode === "create") {
    missingFields.push("travelers");
  }

  return missingFields;
};

router.get("/", async (req, res) => {
  try {
    const { category } = req.query;
    if (category && !allowedCategories.includes(String(category))) {
      return res.status(400).json({ message: "category khong hop le." });
    }

    const filter = category ? { category: String(category) } : {};
    const trips = await Trip.find(filter).sort({ createdAt: -1 });
    return res.status(200).json(trips);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach trips that bai.",
      error: error.message,
    });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }

    const trip = await Trip.findById(id);
    if (!trip) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }
    return res.status(200).json(trip);
  } catch (error) {
    return res.status(500).json({
      message: "Lay chi tiet trip that bai.",
      error: error.message,
    });
  }
});

router.post("/", async (req, res) => {
  try {
    const missingFields = validateTripPayload(req.body, "create");
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu tao trip khong hop le.",
        missingFields,
      });
    }

    const created = await Trip.create({
      tripName: req.body.tripName.trim(),
      location: req.body.location.trim(),
      date: req.body.date.trim(),
      timeFrom: req.body.timeFrom.trim(),
      timeTo: req.body.timeTo.trim(),
      travelers: Number(req.body.travelers),
      fee: req.body.fee.trim(),
      language: req.body.language.trim(),
      guideName: req.body.guideName.trim(),
      avatar: req.body.avatar.trim(),
      imageUrl: req.body.imageUrl.trim(),
      attractions: Array.isArray(req.body.attractions)
        ? req.body.attractions.map((item) => String(item).trim()).filter(Boolean)
        : [],
      category: req.body.category.trim(),
      status: req.body.status ? req.body.status.trim() : "waiting",
      paidPercent:
        req.body.paidPercent == null ? 0 : Number(req.body.paidPercent),
      offers: Array.isArray(req.body.offers) ? req.body.offers : [],
    });

    return res.status(201).json(created);
  } catch (error) {
    return res.status(500).json({
      message: "Tao trip that bai.",
      error: error.message,
    });
  }
});

router.patch("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }

    const missingFields = validateTripPayload(req.body, "update");
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu cap nhat trip khong hop le.",
        missingFields,
      });
    }

    const payload = {};
    const textFields = [
      "tripName",
      "location",
      "date",
      "timeFrom",
      "timeTo",
      "fee",
      "language",
      "guideName",
      "avatar",
      "imageUrl",
      "category",
      "status",
    ];
    for (const field of textFields) {
      if (req.body[field] != null) {
        payload[field] = String(req.body[field]).trim();
      }
    }
    if (req.body.travelers != null) {
      payload.travelers = Number(req.body.travelers);
    }
    if (req.body.attractions != null) {
      payload.attractions = Array.isArray(req.body.attractions)
        ? req.body.attractions.map((item) => String(item).trim()).filter(Boolean)
        : [];
    }
    if (req.body.paidPercent != null) {
      payload.paidPercent = Number(req.body.paidPercent);
    }
    if (req.body.offers != null) {
      payload.offers = Array.isArray(req.body.offers) ? req.body.offers : [];
    }

    if (Object.keys(payload).length === 0) {
      return res.status(400).json({ message: "Khong co du lieu hop le de cap nhat." });
    }

    const updated = await Trip.findByIdAndUpdate(id, payload, {
      new: true,
      runValidators: true,
    });
    if (!updated) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }
    return res.status(200).json(updated);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat trip that bai.",
      error: error.message,
    });
  }
});

router.post("/:id/pay", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }
    const percent = Number(req.body?.percent ?? 50);
    if (!Number.isFinite(percent) || percent < 1 || percent > 100) {
      return res.status(400).json({ message: "percent khong hop le." });
    }

    const updated = await Trip.findByIdAndUpdate(
      id,
      { $set: { paidPercent: percent } },
      { new: true, runValidators: true }
    );
    if (!updated) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }
    return res.status(200).json(updated);
  } catch (error) {
    return res.status(500).json({
      message: "Thanh toan trip that bai.",
      error: error.message,
    });
  }
});

router.post("/:id/choose-offer", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }
    const offerIndex = Number(req.body?.offerIndex);
    if (!Number.isInteger(offerIndex) || offerIndex < 0) {
      return res.status(400).json({ message: "offerIndex khong hop le." });
    }

    const trip = await Trip.findById(id);
    if (!trip) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }
    if (!Array.isArray(trip.offers) || offerIndex >= trip.offers.length) {
      return res.status(400).json({ message: "offerIndex vuot qua danh sach offers." });
    }

    trip.offers = trip.offers.map((offer, index) => ({
      guideName: offer.guideName,
      avatar: offer.avatar,
      rating: offer.rating,
      reviews: offer.reviews,
      feePerHour: offer.feePerHour,
      note: offer.note,
      selected: index === offerIndex,
    }));
    trip.status = "confirmed";
    await trip.save();

    return res.status(200).json(trip);
  } catch (error) {
    return res.status(500).json({
      message: "Chon offer that bai.",
      error: error.message,
    });
  }
});

router.post("/:id/mark-finished", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }

    const updated = await Trip.findByIdAndUpdate(
      id,
      { $set: { status: "finished", category: "past" } },
      { new: true, runValidators: true }
    );
    if (!updated) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }

    return res.status(200).json(updated);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat trang thai finished that bai.",
      error: error.message,
    });
  }
});

router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id trip khong hop le." });
    }
    const deleted = await Trip.findByIdAndDelete(id);
    if (!deleted) {
      return res.status(404).json({ message: "Khong tim thay trip." });
    }
    return res.status(200).json({
      message: "Xoa trip thanh cong.",
      data: deleted,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Xoa trip that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
