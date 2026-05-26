const swaggerJsdoc = require("swagger-jsdoc");

const options = {
  definition: {
    openapi: "3.0.3",
    info: {
      title: "Fellow4U API",
      version: "1.0.0",
      description: "Tai lieu API CRUD cho Fellow4U su dung MongoDB.",
    },
    servers: [
      {
        url: "http://localhost:4000",
        description: "Local development server",
      },
    ],
    components: {
      schemas: {
        Tour: {
          type: "object",
          properties: {
            _id: { type: "string", example: "69e5c79716bf472a08788f1b" },
            imageUrl: { type: "string", example: "assets/images/Mask Group 4.png" },
            title: { type: "string", example: "Da Nang - Ba Na - Hoi An" },
            date: { type: "string", example: "30/01/2024" },
            price: { type: "string", example: "400 USD" },
            days: { type: "string", example: "3 ngay" },
            createdAt: { type: "string", format: "date-time" },
            updatedAt: { type: "string", format: "date-time" },
          },
        },
        TourCreateRequest: {
          type: "object",
          required: ["imageUrl", "title", "date", "price", "days"],
          properties: {
            imageUrl: { type: "string" },
            title: { type: "string" },
            date: { type: "string" },
            price: { type: "string" },
            days: { type: "string" },
          },
        },
        TourUpdateRequest: {
          type: "object",
          properties: {
            imageUrl: { type: "string" },
            title: { type: "string" },
            date: { type: "string" },
            price: { type: "string" },
            days: { type: "string" },
          },
        },
        News: {
          type: "object",
          properties: {
            _id: { type: "string", example: "69e5c7a316bf472a08788f1f" },
            imageUrl: { type: "string", example: "assets/images/vanmieu.png" },
            title: { type: "string", example: "Kham pha Van Mieu - Quoc Tu Giam" },
            date: { type: "string", example: "12/03/2024" },
            category: { type: "string", enum: ["travel-news", "favourite-news"] },
            createdAt: { type: "string", format: "date-time" },
            updatedAt: { type: "string", format: "date-time" },
          },
        },
        NewsCreateRequest: {
          type: "object",
          required: ["imageUrl", "title", "date", "category"],
          properties: {
            imageUrl: { type: "string" },
            title: { type: "string" },
            date: { type: "string" },
            category: { type: "string", enum: ["travel-news", "favourite-news"] },
          },
        },
        NewsUpdateRequest: {
          type: "object",
          properties: {
            imageUrl: { type: "string" },
            title: { type: "string" },
            date: { type: "string" },
            category: { type: "string", enum: ["travel-news", "favourite-news"] },
          },
        },
        Guide: {
          type: "object",
          properties: {
            _id: { type: "string", example: "69e5c7a316bf472a08788f1f" },
            name: { type: "string", example: "Tuan Tran" },
            location: { type: "string", example: "Danang, Vietnam" },
            reviews: { type: "integer", example: 127 },
            cardImage: { type: "string", example: "assets/images/Tuan.png" },
            avatarAsset: { type: "string", example: "assets/images/Tuan Tran 2.png" },
            headerAsset: { type: "string", example: "assets/images/dragon-bridge-03 2.png" },
            createdAt: { type: "string", format: "date-time" },
            updatedAt: { type: "string", format: "date-time" },
          },
        },
        GuideCreateRequest: {
          type: "object",
          required: ["name", "location", "reviews", "cardImage", "avatarAsset", "headerAsset"],
          properties: {
            name: { type: "string" },
            location: { type: "string" },
            reviews: { type: "integer", minimum: 0 },
            cardImage: { type: "string" },
            avatarAsset: { type: "string" },
            headerAsset: { type: "string" },
          },
        },
        GuideUpdateRequest: {
          type: "object",
          properties: {
            name: { type: "string" },
            location: { type: "string" },
            reviews: { type: "integer", minimum: 0 },
            cardImage: { type: "string" },
            avatarAsset: { type: "string" },
            headerAsset: { type: "string" },
          },
        },
        Trip: {
          type: "object",
          properties: {
            _id: { type: "string", example: "69e5c7a316bf472a08788f1f" },
            tripName: { type: "string", example: "Imperial City Tour" },
            location: { type: "string", example: "Hue, Vietnam" },
            date: { type: "string", example: "09/02/2026" },
            timeFrom: { type: "string", example: "10:00" },
            timeTo: { type: "string", example: "12:00" },
            travelers: { type: "integer", example: 2 },
            fee: { type: "string", example: "30" },
            language: { type: "string", example: "English" },
            guideName: { type: "string", example: "Emmy" },
            avatar: { type: "string", example: "assets/images/Emmy 2.png" },
            imageUrl: { type: "string", example: "assets/images/hoguom.png" },
            attractions: { type: "array", items: { type: "string" } },
            category: { type: "string", enum: ["current", "next", "past", "wish"] },
            status: { type: "string", enum: ["waiting", "offers", "confirmed", "finished"] },
            paidPercent: { type: "integer", minimum: 0, maximum: 100, example: 50 },
            offers: { type: "array", items: { $ref: "#/components/schemas/TripOffer" } },
            createdAt: { type: "string", format: "date-time" },
            updatedAt: { type: "string", format: "date-time" },
          },
        },
        TripOffer: {
          type: "object",
          properties: {
            guideName: { type: "string" },
            avatar: { type: "string" },
            rating: { type: "number" },
            reviews: { type: "integer" },
            feePerHour: { type: "string" },
            note: { type: "string" },
            selected: { type: "boolean" },
          },
        },
        TripCreateRequest: {
          type: "object",
          required: [
            "tripName",
            "location",
            "date",
            "timeFrom",
            "timeTo",
            "travelers",
            "fee",
            "language",
            "guideName",
            "avatar",
            "imageUrl",
            "category",
          ],
          properties: {
            tripName: { type: "string" },
            location: { type: "string" },
            date: { type: "string" },
            timeFrom: { type: "string" },
            timeTo: { type: "string" },
            travelers: { type: "integer", minimum: 1 },
            fee: { type: "string" },
            language: { type: "string" },
            guideName: { type: "string" },
            avatar: { type: "string" },
            imageUrl: { type: "string" },
            attractions: { type: "array", items: { type: "string" } },
            category: { type: "string", enum: ["current", "next", "past", "wish"] },
            status: { type: "string", enum: ["waiting", "offers", "confirmed", "finished"] },
            paidPercent: { type: "integer", minimum: 0, maximum: 100 },
            offers: { type: "array", items: { $ref: "#/components/schemas/TripOffer" } },
          },
        },
        TripUpdateRequest: {
          type: "object",
          properties: {
            tripName: { type: "string" },
            location: { type: "string" },
            date: { type: "string" },
            timeFrom: { type: "string" },
            timeTo: { type: "string" },
            travelers: { type: "integer", minimum: 1 },
            fee: { type: "string" },
            language: { type: "string" },
            guideName: { type: "string" },
            avatar: { type: "string" },
            imageUrl: { type: "string" },
            attractions: { type: "array", items: { type: "string" } },
            category: { type: "string", enum: ["current", "next", "past", "wish"] },
            status: { type: "string", enum: ["waiting", "offers", "confirmed", "finished"] },
            paidPercent: { type: "integer", minimum: 0, maximum: 100 },
            offers: { type: "array", items: { $ref: "#/components/schemas/TripOffer" } },
          },
        },
        ProfilePhoto: {
          type: "object",
          properties: {
            _id: { type: "string" },
            imageUrl: { type: "string" },
          },
        },
        ProfileJourney: {
          type: "object",
          properties: {
            _id: { type: "string" },
            title: { type: "string" },
            location: { type: "string" },
            date: { type: "string" },
            imageUrl: { type: "string" },
            likes: { type: "integer" },
          },
        },
        Profile: {
          type: "object",
          properties: {
            _id: { type: "string" },
            fullName: { type: "string" },
            email: { type: "string" },
            role: { type: "string" },
            avatarUrl: { type: "string" },
            coverUrl: { type: "string" },
            notificationsEnabled: { type: "boolean" },
            languages: { type: "array", items: { type: "string" } },
            photos: { type: "array", items: { $ref: "#/components/schemas/ProfilePhoto" } },
            journeys: { type: "array", items: { $ref: "#/components/schemas/ProfileJourney" } },
          },
        },
        ErrorResponse: {
          type: "object",
          properties: {
            message: { type: "string" },
            error: { type: "string" },
          },
        },
      },
    },
    paths: {
      "/health": {
        get: {
          tags: ["System"],
          summary: "Kiem tra trang thai API",
          responses: {
            200: {
              description: "API hoat dong",
            },
          },
        },
      },
      "/api/tours": {
        get: {
          tags: ["Tours"],
          summary: "Lay danh sach tours",
          responses: {
            200: {
              description: "Danh sach tours",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/Tour" } },
                },
              },
            },
          },
        },
        post: {
          tags: ["Tours"],
          summary: "Tao tour moi",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/TourCreateRequest" },
              },
            },
          },
          responses: {
            201: {
              description: "Tao tour thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Tour" },
                },
              },
            },
          },
        },
      },
      "/api/tours/{id}": {
        get: {
          tags: ["Tours"],
          summary: "Lay chi tiet tour",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Chi tiet tour",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Tour" },
                },
              },
            },
            404: { description: "Khong tim thay tour" },
          },
        },
        patch: {
          tags: ["Tours"],
          summary: "Cap nhat tour",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/TourUpdateRequest" },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Tour" },
                },
              },
            },
          },
        },
        delete: {
          tags: ["Tours"],
          summary: "Xoa tour",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: { description: "Xoa thanh cong" },
            404: { description: "Khong tim thay tour" },
          },
        },
      },
      "/api/trips": {
        get: {
          tags: ["Trips"],
          summary: "Lay danh sach trips",
          parameters: [
            {
              name: "category",
              in: "query",
              required: false,
              schema: { type: "string", enum: ["current", "next", "past", "wish"] },
            },
          ],
          responses: {
            200: {
              description: "Danh sach trips",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/Trip" } },
                },
              },
            },
          },
        },
        post: {
          tags: ["Trips"],
          summary: "Tao trip moi",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/TripCreateRequest" },
              },
            },
          },
          responses: {
            201: {
              description: "Tao trip thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
      },
      "/api/trips/{id}": {
        get: {
          tags: ["Trips"],
          summary: "Lay chi tiet trip",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Chi tiet trip",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
        patch: {
          tags: ["Trips"],
          summary: "Cap nhat trip",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/TripUpdateRequest" },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat trip thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
        delete: {
          tags: ["Trips"],
          summary: "Xoa trip",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: { description: "Xoa trip thanh cong" },
            404: { description: "Khong tim thay trip" },
          },
        },
      },
      "/api/trips/{id}/pay": {
        post: {
          tags: ["Trips"],
          summary: "Thanh toan trip theo phan tram",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: false,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    percent: { type: "integer", minimum: 1, maximum: 100, example: 50 },
                  },
                },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat thanh toan thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
      },
      "/api/trips/{id}/choose-offer": {
        post: {
          tags: ["Trips"],
          summary: "Chon offer cho trip",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  required: ["offerIndex"],
                  properties: {
                    offerIndex: { type: "integer", minimum: 0, example: 0 },
                  },
                },
              },
            },
          },
          responses: {
            200: {
              description: "Chon offer thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
      },
      "/api/trips/{id}/mark-finished": {
        post: {
          tags: ["Trips"],
          summary: "Danh dau trip da hoan thanh",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Cap nhat finished thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Trip" },
                },
              },
            },
          },
        },
      },
      "/api/profile": {
        get: {
          tags: ["Profile"],
          summary: "Lay profile hien tai",
          responses: {
            200: {
              description: "Thong tin profile",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
        patch: {
          tags: ["Profile"],
          summary: "Cap nhat profile",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    fullName: { type: "string" },
                    email: { type: "string" },
                    role: { type: "string" },
                    avatarUrl: { type: "string" },
                    coverUrl: { type: "string" },
                    notificationsEnabled: { type: "boolean" },
                    languages: { type: "array", items: { type: "string" } },
                  },
                },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat profile thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/profile/photos": {
        post: {
          tags: ["Profile"],
          summary: "Them photo vao profile",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  required: ["imageUrl"],
                  properties: {
                    imageUrl: { type: "string" },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: "Them photo thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/profile/photos/{photoId}": {
        delete: {
          tags: ["Profile"],
          summary: "Xoa photo khoi profile",
          parameters: [{ name: "photoId", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Xoa photo thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/profile/journeys": {
        post: {
          tags: ["Profile"],
          summary: "Them journey vao profile",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  required: ["title", "location", "date", "imageUrl"],
                  properties: {
                    title: { type: "string" },
                    location: { type: "string" },
                    date: { type: "string" },
                    imageUrl: { type: "string" },
                    likes: { type: "integer" },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: "Them journey thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/profile/journeys/{journeyId}/like": {
        patch: {
          tags: ["Profile"],
          summary: "Cap nhat like cho journey",
          parameters: [{ name: "journeyId", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: false,
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    delta: { type: "integer", example: 1 },
                  },
                },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat like thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/profile/journeys/{journeyId}": {
        delete: {
          tags: ["Profile"],
          summary: "Xoa journey khoi profile",
          parameters: [{ name: "journeyId", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Xoa journey thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Profile" },
                },
              },
            },
          },
        },
      },
      "/api/news": {
        get: {
          tags: ["News"],
          summary: "Lay danh sach news",
          parameters: [
            {
              name: "category",
              in: "query",
              required: false,
              schema: { type: "string", enum: ["travel-news", "favourite-news"] },
            },
          ],
          responses: {
            200: {
              description: "Danh sach news",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/News" } },
                },
              },
            },
          },
        },
        post: {
          tags: ["News"],
          summary: "Tao news moi",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/NewsCreateRequest" },
              },
            },
          },
          responses: {
            201: {
              description: "Tao news thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/News" },
                },
              },
            },
          },
        },
      },
      "/api/news/travel": {
        get: {
          tags: ["News"],
          summary: "Lay news theo category travel-news",
          responses: {
            200: {
              description: "Danh sach travel news",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/News" } },
                },
              },
            },
          },
        },
      },
      "/api/news/favourite": {
        get: {
          tags: ["News"],
          summary: "Lay news theo category favourite-news",
          responses: {
            200: {
              description: "Danh sach favourite news",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/News" } },
                },
              },
            },
          },
        },
      },
      "/api/news/{id}": {
        get: {
          tags: ["News"],
          summary: "Lay chi tiet news",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Chi tiet news",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/News" },
                },
              },
            },
          },
        },
        patch: {
          tags: ["News"],
          summary: "Cap nhat news",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/NewsUpdateRequest" },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat news thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/News" },
                },
              },
            },
          },
        },
        delete: {
          tags: ["News"],
          summary: "Xoa news",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: { description: "Xoa news thanh cong" },
            404: { description: "Khong tim thay news" },
          },
        },
      },
      "/api/guides": {
        get: {
          tags: ["Guides"],
          summary: "Lay danh sach best guides",
          responses: {
            200: {
              description: "Danh sach guides",
              content: {
                "application/json": {
                  schema: { type: "array", items: { $ref: "#/components/schemas/Guide" } },
                },
              },
            },
          },
        },
        post: {
          tags: ["Guides"],
          summary: "Tao guide moi",
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/GuideCreateRequest" },
              },
            },
          },
          responses: {
            201: {
              description: "Tao guide thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Guide" },
                },
              },
            },
          },
        },
      },
      "/api/guides/{id}": {
        get: {
          tags: ["Guides"],
          summary: "Lay chi tiet guide",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: {
              description: "Chi tiet guide",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Guide" },
                },
              },
            },
            404: { description: "Khong tim thay guide" },
          },
        },
        patch: {
          tags: ["Guides"],
          summary: "Cap nhat guide",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          requestBody: {
            required: true,
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/GuideUpdateRequest" },
              },
            },
          },
          responses: {
            200: {
              description: "Cap nhat guide thanh cong",
              content: {
                "application/json": {
                  schema: { $ref: "#/components/schemas/Guide" },
                },
              },
            },
          },
        },
        delete: {
          tags: ["Guides"],
          summary: "Xoa guide",
          parameters: [{ name: "id", in: "path", required: true, schema: { type: "string" } }],
          responses: {
            200: { description: "Xoa guide thanh cong" },
            404: { description: "Khong tim thay guide" },
          },
        },
      },
    },
  },
  apis: [],
};

const swaggerSpec = swaggerJsdoc(options);

module.exports = {
  swaggerSpec,
};
