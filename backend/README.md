# Fellow4U MongoDB API

## 1) Cai dat

```bash
npm install
```

## 2) Cau hinh moi truong

Tao file `.env` trong thu muc `backend/`:

```env
PORT=4000
MONGODB_URI=mongodb://127.0.0.1:27017/fellow4u
```

## 3) Seed du lieu mau

```bash
npm run seed
```

## 4) Chay server

```bash
npm run dev
```

## 5) API endpoint

- `GET /health`
- `GET /docs` (Swagger UI)
- `GET /docs.json` (OpenAPI JSON)
- Users
  - `GET /api/users`
  - `GET /api/users/:id`
  - `POST /api/users`
- Trips
  - `GET /api/trips`
  - `GET /api/trips?category=current|next|past|wish`
  - `GET /api/trips/:id`
  - `POST /api/trips`
  - `PATCH /api/trips/:id`
  - `DELETE /api/trips/:id`
  - `POST /api/trips/:id/pay`
  - `POST /api/trips/:id/choose-offer`
  - `POST /api/trips/:id/mark-finished`
- Tours
  - `GET /api/tours`
  - `GET /api/tours/:id`
  - `POST /api/tours`
  - `PATCH /api/tours/:id`
  - `DELETE /api/tours/:id`
- News
  - `GET /api/news`
  - `GET /api/news?category=travel-news`
  - `GET /api/news?category=favourite-news`
  - `GET /api/news/travel`
  - `GET /api/news/favourite`
  - `GET /api/news/:id`
  - `POST /api/news`
  - `PATCH /api/news/:id`
  - `DELETE /api/news/:id`
- Profile
  - `GET /api/profile`
  - `PATCH /api/profile`
  - `POST /api/profile/photos`
  - `DELETE /api/profile/photos/:photoId`
  - `POST /api/profile/journeys`
  - `PATCH /api/profile/journeys/:journeyId/like`
  - `DELETE /api/profile/journeys/:journeyId`

## 6) Body mau cho POST/PATCH

### POST /api/tours

```json
{
  "imageUrl": "assets/images/Mask Group 4.png",
  "title": "Da Nang - Ba Na - Hoi An",
  "date": "30/01/2024",
  "price": "400 USD",
  "days": "3 ngay"
}
```

### POST /api/news

```json
{
  "imageUrl": "assets/images/vanmieu.png",
  "title": "Kham pha Van Mieu - Quoc Tu Giam",
  "date": "12/03/2024",
  "category": "travel-news"
}
```

### POST /api/trips

```json
{
  "tripName": "Imperial City Tour",
  "location": "Hue, Vietnam",
  "date": "09/02/2026",
  "timeFrom": "10:00",
  "timeTo": "12:00",
  "travelers": 2,
  "fee": "35",
  "language": "English",
  "guideName": "Emmy",
  "avatar": "assets/images/Emmy 2.png",
  "imageUrl": "assets/images/hoguom.png",
  "attractions": ["Dragon Bridge", "My Khe Beach"],
  "category": "current"
}
```

### PATCH /api/profile

```json
{
  "fullName": "Yoo Jin",
  "email": "yoojin@gmail.com",
  "role": "Traveler",
  "notificationsEnabled": true,
  "languages": ["English", "Korean"]
}
```

### POST /api/users

```json
{
  "fullName": "Nguyen Van A",
  "email": "vana@example.com",
  "password": "123456",
  "role": "traveler"
}
```
