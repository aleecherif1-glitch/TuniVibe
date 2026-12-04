
require("dotenv").config();

const express = require("express");
const cors = require("cors");
const connectDB = require("./config/database");
const eventRoutes = require("./routes/eventRoutes");

const app = express();

app.use(cors());
app.use(express.json());

// Events Routes
app.use("/api/events", eventRoutes);

app.get("/", (req, res) => {
  res.json({
    message: "Bienvenue dans l'API TuniVibe !",
    status: "Server is running"
  });
});

app.get("/api/test", (req, res) => {
  res.json({
    success: true,
    message: "TuniVibe REST API fonctionne correctement"
  });
});

const PORT = process.env.PORT || 3000;

const startServer = async () => {
  await connectDB();

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`TuniVibe API running on port ${PORT}`);
  });
};

startServer();
