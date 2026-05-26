const express = require("express");
const mongoose = require("mongoose");
const Profile = require("../models/profile.model");
const User = require("../models/user.model");

const router = express.Router();

const defaultProfile = {
  fullName: "Yoo Jin",
  email: "yoojin@gmail.com",
  role: "Traveler",
  avatarUrl: "assets/images/Emmy 2.png",
  coverUrl: "assets/images/Mask Group.png",
  notificationsEnabled: true,
  languages: ["English", "Korean"],
  photos: [
    { imageUrl: "assets/images/Mask Group 4.png" },
    { imageUrl: "assets/images/Mask Group 5.png" },
    { imageUrl: "assets/images/Mask Group 6.png" },
  ],
  journeys: [
    {
      title: "A memory in Danang",
      location: "Danang, Vietnam",
      date: "Jan 20, 2020",
      imageUrl: "assets/images/Mask Group 5.png",
      likes: 234,
    },
    {
      title: "Sapa in spring",
      location: "Sapa, Vietnam",
      date: "Jan 20, 2020",
      imageUrl: "assets/images/Mask Group 6.png",
      likes: 234,
    },
  ],
};

const resolveEmail = (req) => String(req.query?.email ?? "").trim().toLowerCase();

const buildDefaultProfile = (user) => ({
  fullName: user?.fullName?.trim() || defaultProfile.fullName,
  email: user?.email?.trim().toLowerCase() || defaultProfile.email,
  role: user?.role ? user.role.charAt(0).toUpperCase() + user.role.slice(1) : defaultProfile.role,
  avatarUrl: defaultProfile.avatarUrl,
  coverUrl: defaultProfile.coverUrl,
  notificationsEnabled: defaultProfile.notificationsEnabled,
  languages: defaultProfile.languages,
  photos: defaultProfile.photos,
  journeys: defaultProfile.journeys,
});

const getOrCreateProfile = async (email) => {
  let profile = await Profile.findOne({ email });
  if (!profile) {
    const user = await User.findOne({ email });
    profile = await Profile.create(buildDefaultProfile(user));
  }
  return profile;
};

router.get("/", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const profile = await getOrCreateProfile(email);
    return res.status(200).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Lay profile that bai.",
      error: error.message,
    });
  }
});

router.patch("/", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const profile = await getOrCreateProfile(email);

    const allowedFields = [
      "fullName",
      "email",
      "role",
      "avatarUrl",
      "coverUrl",
      "notificationsEnabled",
      "languages",
    ];
    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        profile[field] = req.body[field];
      }
    }

    await profile.save();
    return res.status(200).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat profile that bai.",
      error: error.message,
    });
  }
});

router.post("/photos", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const imageUrl = req.body?.imageUrl?.toString().trim();
    if (!imageUrl) {
      return res.status(400).json({ message: "imageUrl khong hop le." });
    }

    const profile = await getOrCreateProfile(email);
    profile.photos.unshift({ imageUrl });
    await profile.save();
    return res.status(201).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Them photo that bai.",
      error: error.message,
    });
  }
});

router.delete("/photos/:photoId", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const { photoId } = req.params;
    if (!mongoose.Types.ObjectId.isValid(photoId)) {
      return res.status(400).json({ message: "photoId khong hop le." });
    }

    const profile = await getOrCreateProfile(email);
    profile.photos = profile.photos.filter((item) => item._id.toString() !== photoId);
    await profile.save();
    return res.status(200).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Xoa photo that bai.",
      error: error.message,
    });
  }
});

router.post("/journeys", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const payload = req.body || {};
    const requiredFields = ["title", "location", "date", "imageUrl"];
    const missingFields = requiredFields.filter((field) => {
      const value = payload[field];
      return typeof value !== "string" || value.trim().length === 0;
    });
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu journey khong hop le.",
        missingFields,
      });
    }

    const profile = await getOrCreateProfile(email);
    profile.journeys.unshift({
      title: payload.title.trim(),
      location: payload.location.trim(),
      date: payload.date.trim(),
      imageUrl: payload.imageUrl.trim(),
      likes: Number(payload.likes ?? 0),
    });
    await profile.save();
    return res.status(201).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Them journey that bai.",
      error: error.message,
    });
  }
});

router.patch("/journeys/:journeyId/like", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const { journeyId } = req.params;
    if (!mongoose.Types.ObjectId.isValid(journeyId)) {
      return res.status(400).json({ message: "journeyId khong hop le." });
    }

    const profile = await getOrCreateProfile(email);
    const target = profile.journeys.find((item) => item._id.toString() === journeyId);
    if (!target) {
      return res.status(404).json({ message: "Khong tim thay journey." });
    }

    const delta = Number(req.body?.delta ?? 1);
    target.likes = Math.max(0, target.likes + delta);
    await profile.save();
    return res.status(200).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat like that bai.",
      error: error.message,
    });
  }
});

router.delete("/journeys/:journeyId", async (req, res) => {
  try {
    const email = resolveEmail(req);
    if (!email) {
      return res.status(400).json({ message: "Thieu query email." });
    }
    const { journeyId } = req.params;
    if (!mongoose.Types.ObjectId.isValid(journeyId)) {
      return res.status(400).json({ message: "journeyId khong hop le." });
    }

    const profile = await getOrCreateProfile(email);
    profile.journeys = profile.journeys.filter((item) => item._id.toString() !== journeyId);
    await profile.save();
    return res.status(200).json(profile);
  } catch (error) {
    return res.status(500).json({
      message: "Xoa journey that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
