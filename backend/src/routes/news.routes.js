const express = require("express");
const mongoose = require("mongoose");
const TravelNews = require("../models/travel-news.model");

const router = express.Router();
const allowedCategories = ["travel-news", "favourite-news"];

const validateRequiredFields = (payload) => {
  const missingFields = ["imageUrl", "title", "date", "category"].filter(
    (field) => {
      const value = payload[field];
      return typeof value !== "string" || value.trim().length === 0;
    }
  );

  if (
    typeof payload.category === "string" &&
    !allowedCategories.includes(payload.category.trim())
  ) {
    missingFields.push("category(invalid)");
  }

  return missingFields;
};

router.get("/", async (req, res) => {
  try {
    const { category } = req.query;
    if (category && !allowedCategories.includes(category)) {
      return res.status(400).json({
        message: "category khong hop le.",
      });
    }

    const filter = category ? { category } : {};
    const news = await TravelNews.find(filter).sort({ createdAt: -1 });
    return res.status(200).json(news);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach news that bai.",
      error: error.message,
    });
  }
});

router.get("/travel", async (_req, res) => {
  try {
    const news = await TravelNews.find({ category: "travel-news" }).sort({
      createdAt: -1,
    });
    return res.status(200).json(news);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach travel news that bai.",
      error: error.message,
    });
  }
});

router.get("/favourite", async (_req, res) => {
  try {
    const favourites = await TravelNews.find({
      category: "favourite-news",
    }).sort({ createdAt: -1 });
    return res.status(200).json(favourites);
  } catch (error) {
    return res.status(500).json({
      message: "Lay danh sach favourite news that bai.",
      error: error.message,
    });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id news khong hop le." });
    }

    const newsItem = await TravelNews.findById(id);
    if (!newsItem) {
      return res.status(404).json({ message: "Khong tim thay news." });
    }

    return res.status(200).json(newsItem);
  } catch (error) {
    return res.status(500).json({
      message: "Lay chi tiet news that bai.",
      error: error.message,
    });
  }
});

router.post("/", async (req, res) => {
  try {
    const missingFields = validateRequiredFields(req.body);
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: "Du lieu tao news khong hop le.",
        missingFields,
      });
    }

    const createdNews = await TravelNews.create({
      imageUrl: req.body.imageUrl.trim(),
      title: req.body.title.trim(),
      date: req.body.date.trim(),
      category: req.body.category.trim(),
    });

    return res.status(201).json(createdNews);
  } catch (error) {
    return res.status(500).json({
      message: "Tao news that bai.",
      error: error.message,
    });
  }
});

router.patch("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id news khong hop le." });
    }

    const updatableFields = ["imageUrl", "title", "date", "category"];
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

        if (
          field === "category" &&
          !allowedCategories.includes(req.body[field].trim())
        ) {
          return res.status(400).json({
            message: "category khong hop le.",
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

    const updatedNews = await TravelNews.findByIdAndUpdate(id, payload, {
      new: true,
      runValidators: true,
    });

    if (!updatedNews) {
      return res.status(404).json({ message: "Khong tim thay news." });
    }

    return res.status(200).json(updatedNews);
  } catch (error) {
    return res.status(500).json({
      message: "Cap nhat news that bai.",
      error: error.message,
    });
  }
});

router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Id news khong hop le." });
    }

    const deletedNews = await TravelNews.findByIdAndDelete(id);
    if (!deletedNews) {
      return res.status(404).json({ message: "Khong tim thay news." });
    }

    return res.status(200).json({
      message: "Xoa news thanh cong.",
      data: deletedNews,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Xoa news that bai.",
      error: error.message,
    });
  }
});

module.exports = router;
