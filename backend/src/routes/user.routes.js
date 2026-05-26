const crypto = require("crypto");
const express = require("express");
const mongoose = require("mongoose");
const User = require("../models/user.model");

const router = express.Router();
const allowedRoles = ["traveler", "guide", "admin"];

const toUserResponse = (userDoc) => ({
  _id: userDoc._id,
  fullName: userDoc.fullName,
  email: userDoc.email,
  role: userDoc.role,
  createdAt: userDoc.createdAt,
  updatedAt: userDoc.updatedAt,
});

router.get("/", async (_req, res) => {
  try {
    const users = await User.find().sort({ createdAt: -1 });
    return res.status(200).json(users.map(toUserResponse));
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach user that bai.",
      error: error.message,
    });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id user khong hop le." });
    }

    const user = await User.findById(id);
    if (!user) {
      return res.status(404).json({ message: "Khong tim thay user." });
    }

    return res.status(200).json(toUserResponse(user));
  } catch (error) {
    return res.status(500).json({
      message: "Lay chi tiet user that bai.",
      error: error.message,
    });
  }
});

router.post("/", async (req, res) => {
  try {
    const payload = req.body || {};
    const missingFields = ["fullName", "email", "password"].filter((field) => {
      const value = payload[field];
      return typeof value !== "string" || value.trim().length === 0;
    });

    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu tao user khong hop le.",
        missingFields,
      });
    }

    const email = payload.email.trim().toLowerCase();
    const role = payload.role == null ? "traveler" : String(payload.role).trim().toLowerCase();

    if (!allowedRoles.includes(role)) {
      return res.status(400).json({
        message: "role khong hop le.",
      });
    }

    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(409).json({
        message: "Email da ton tai.",
      });
    }

    const passwordHash = crypto
      .createHash("sha256")
      .update(payload.password.trim())
      .digest("hex");

    const createdUser = await User.create({
      fullName: payload.fullName.trim(),
      email,
      passwordHash,
      role,
    });

    return res.status(201).json(toUserResponse(createdUser));
  } catch (error) {
    return res.status(500).json({
      message: "Tao user that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
