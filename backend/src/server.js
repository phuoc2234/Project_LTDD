require("dotenv").config();
const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const swaggerUi = require("swagger-ui-express");

const { connectDatabase } = require("./db");
const tourRoutes = require("./routes/tour.routes");
const newsRoutes = require("./routes/news.routes");
const tripRoutes = require("./routes/trip.routes");
const profileRoutes = require("./routes/profile.routes");
const guideRoutes = require("./routes/guide.routes");
const userRoutes = require("./routes/user.routes");
const { swaggerSpec } = require("./swagger");

const app = express();
const port = process.env.PORT || 4000;
const mongoUri = process.env.MONGODB_URI;

if (!mongoUri) {
  console.error("Thieu bien moi truong MONGODB_URI.");
  process.exit(1);
}

app.use(cors());
app.use(express.json({ limit: "10mb" }));
app.use(morgan("dev"));

app.get("/health", (_req, res) => {
  return res.status(200).json({ message: "API dang hoat dong." });
});

app.use("/docs", swaggerUi.serve, swaggerUi.setup(swaggerSpec));
app.get("/docs.json", (_req, res) => {
  return res.status(200).json(swaggerSpec);
});

app.use("/api/tours", tourRoutes);
app.use("/api/news", newsRoutes);
app.use("/api/trips", tripRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/guides", guideRoutes);
app.use("/api/users", userRoutes);

app.use((_req, res) => {
  return res.status(404).json({ message: "Khong tim thay endpoint." });
});

const startServer = async () => {
  await connectDatabase(mongoUri);
  app.listen(port, () => {
    console.log(`Server dang chay tai cong ${port}.`);
  });
};

startServer();
