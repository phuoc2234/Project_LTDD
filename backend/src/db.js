const mongoose = require("mongoose");

const connectDatabase = async (mongoUri) => {
  try {
    await mongoose.connect(mongoUri);
    console.log("Da ket noi MongoDB thanh cong.");
  } catch (error) {
    console.error("Ket noi MongoDB that bai:", error.message);
    process.exit(1);
  }
};

module.exports = {
  connectDatabase,
};
