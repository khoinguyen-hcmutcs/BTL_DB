// "demo": dữ liệu giả trong trình duyệt. "api": gọi Backend Flask qua proxy của Vite (cùng origin, không cần CORS).
// Chạy `npm run dev` cho demo, `npm run dev:api` để nối Backend.
export const MODE = import.meta.env?.MODE === "api" ? "api" : "demo";
export const API_BASE_URL = "";
