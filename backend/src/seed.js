require("dotenv").config();
const { connectDatabase } = require("./db");
const Tour = require("./models/tour.model");
const TravelNews = require("./models/travel-news.model");
const Trip = require("./models/trip.model");

const tours = [
  {
    imageUrl: "assets/images/Mask Group 4.png",
    title: "Da Nang - Ba Na - Hoi An",
    date: "30/01/2024",
    price: "400 USD",
    days: "3 ngay",
  },
  {
    imageUrl: "assets/images/Mask Group 5.png",
    title: "Melbourne - Sydney",
    date: "15/06/2024",
    price: "600 USD",
    days: "5 ngay",
  },
  {
    imageUrl: "assets/images/Mask Group 6.png",
    title: "Ha Noi - Vinh Ha Long",
    date: "28/01/2024",
    price: "300 USD",
    days: "3 ngay",
  },
  {
    imageUrl: "assets/images/hoguom.png",
    title: "Ha Noi - Pho co va Ho Guom",
    date: "10/03/2024",
    price: "150 USD",
    days: "2 ngay",
  },
  {
    imageUrl: "assets/images/dragon-bridge-03 2.png",
    title: "Da Nang - Cau Rong va bien My Khe",
    date: "05/04/2024",
    price: "220 USD",
    days: "2 ngay",
  },
];

const travelNews = [
  {
    imageUrl: "assets/images/vanmieu.png",
    title: "Kham pha Van Mieu - Quoc Tu Giam",
    date: "12/03/2024",
    category: "travel-news",
  },
  {
    imageUrl: "assets/images/mausoleum.png",
    title: "Lang Chu tich Ho Chi Minh mo cua tro lai",
    date: "08/03/2024",
    category: "travel-news",
  },
  {
    imageUrl: "assets/images/hoi_an_night_market 1.png",
    title: "Cho dem Hoi An: am thuc va long den",
    date: "01/03/2024",
    category: "travel-news",
  },
  {
    imageUrl: "assets/images/duc ba.png",
    title: "Nha tho Duc Ba Sai Gon - goc check in",
    date: "20/02/2024",
    category: "travel-news",
  },
  {
    imageUrl: "assets/images/Mask Group 1.png",
    title: "Thong bao: Tour Da Nang con 3 suat cuoi tuan",
    date: "24/03/2024",
    category: "favourite-news",
  },
  {
    imageUrl: "assets/images/Mask Group 2.png",
    title: "Uu dai Guide: tang 10 phan tram hoa hong thang 4",
    date: "22/03/2024",
    category: "favourite-news",
  },
  {
    imageUrl: "assets/images/Tuan.png",
    title: "Nhac lich: chuyen Hue voi HDV Tuan Tran",
    date: "18/03/2024",
    category: "favourite-news",
  },
];

const trips = [
  {
    tripName: "Imperial City Tour",
    location: "Hue, Vietnam",
    date: "09/02/2026",
    timeFrom: "10:00",
    timeTo: "12:00",
    travelers: 2,
    fee: "35",
    language: "English",
    guideName: "Emmy",
    avatar: "assets/images/Emmy 2.png",
    imageUrl: "assets/images/hoguom.png",
    attractions: ["Dragon Bridge", "My Khe Beach"],
    category: "current",
    status: "confirmed",
    paidPercent: 50,
    offers: [],
  },
  {
    tripName: "Ho Guom Trip",
    location: "Ha Noi, Vietnam",
    date: "10/03/2026",
    timeFrom: "08:00",
    timeTo: "10:00",
    travelers: 1,
    fee: "25",
    language: "Korean, English",
    guideName: "Emmy",
    avatar: "assets/images/Emmy 2.png",
    imageUrl: "assets/images/hoguom.png",
    attractions: ["Cham Museum"],
    category: "next",
    status: "offers",
    paidPercent: 0,
    offers: [
      {
        guideName: "Khai Ho",
        avatar: "assets/images/Khai 2.png",
        rating: 5,
        reviews: 123,
        feePerHour: "10",
        note: "Toi co kinh nghiem dan tour cho nhom nho.",
        selected: true,
      },
      {
        guideName: "Tran Thao",
        avatar: "assets/images/Emmy 2.png",
        rating: 4,
        reviews: 6,
        feePerHour: "8",
        note: "Co the dan tour vao buoi chieu.",
        selected: false,
      },
      {
        guideName: "Hennry",
        avatar: "assets/images/Tuan.png",
        rating: 5,
        reviews: 79,
        feePerHour: "12",
        note: "Ho tro tieng Anh va Han.",
        selected: false,
      },
    ],
  },
  {
    tripName: "Ancient Town Walk",
    location: "Hoi An, Vietnam",
    date: "12/10/2025",
    timeFrom: "13:00",
    timeTo: "15:00",
    travelers: 3,
    fee: "30",
    language: "English",
    guideName: "Khai Tran",
    avatar: "assets/images/Khai 2.png",
    imageUrl: "assets/images/hoi_an_night_market 1.png",
    attractions: ["Dragon Bridge"],
    category: "past",
    status: "finished",
    paidPercent: 100,
    offers: [],
  },
  {
    tripName: "Phu Quoc Island Tour",
    location: "Phu Quoc, Vietnam",
    date: "Upcoming",
    timeFrom: "All Day",
    timeTo: "All Day",
    travelers: 2,
    fee: "50",
    language: "English",
    guideName: "Emmy",
    avatar: "assets/images/Emmy 2.png",
    imageUrl: "assets/images/Mask Group 1.png",
    attractions: ["My Khe Beach"],
    category: "wish",
    status: "waiting",
    paidPercent: 0,
    offers: [],
  },
];

const runSeed = async () => {
  const mongoUri = process.env.MONGODB_URI;
  if (!mongoUri) {
    console.error("Thieu bien moi truong MONGODB_URI.");
    process.exit(1);
  }

  try {
    await connectDatabase(mongoUri);

    await Tour.deleteMany({});
    await TravelNews.deleteMany({});
    await Trip.deleteMany({});

    await Tour.insertMany(tours);
    await TravelNews.insertMany(travelNews);
    await Trip.insertMany(trips);

    console.log("Seed du lieu MongoDB thanh cong.");
    process.exit(0);
  } catch (error) {
    console.error("Seed du lieu that bai:", error.message);
    process.exit(1);
  }
};

runSeed();
