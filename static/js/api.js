import { API_BASE_URL } from "./config.js";

export class ApiError extends Error {
  constructor(message, status = 400) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

async function live(method, path, body) {
  let response;
  try {
    response = await fetch(`${API_BASE_URL}${path}`, {
      method,
      credentials: "include",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    });
  } catch {
    throw new ApiError("Không kết nối được máy chủ.", 0);
  }
  let data = null;
  try { data = await response.json(); } catch {}
  if (!response.ok) throw new ApiError(data?.message || `Lỗi máy chủ (${response.status})`, response.status);
  return data;
}

const route = (path, method = "GET", body) => live(method, path, body);
function query(params) {
  const q = new URLSearchParams(Object.entries(params).filter(([, value]) => value !== null && value !== undefined && value !== ""));
  return q.size ? `?${q}` : "";
}

export const api = {
  auth: {
    login: body => route("/api/auth/login", "POST", body),
    me: () => route("/api/auth/me"),
    logout: () => route("/api/auth/logout", "POST"),
  },
  groups: {
    list: () => route("/api/menu-groups"),
    create: body => route("/api/menu-groups", "POST", body),
    update: (id, body) => route(`/api/menu-groups/${id}`, "PATCH", body),
    remove: id => route(`/api/menu-groups/${id}`, "DELETE"),
  },
  menu: {
    list: (filters = {}) => route(`/api/menu-items${query(filters)}`),
    create: body => route("/api/menu-items", "POST", body),
    update: (id, body) => route(`/api/menu-items/${id}`, "PATCH", body),
    remove: id => route(`/api/menu-items/${id}`, "DELETE"),
  },
  areas: {
    list: () => route("/api/areas"),
    create: body => route("/api/areas", "POST", body),
    update: (id, body) => route(`/api/areas/${id}`, "PATCH", body),
    remove: id => route(`/api/areas/${id}`, "DELETE"),
  },
  tables: {
    list: (filters = {}) => route(`/api/tables${query(filters)}`),
    create: body => route("/api/tables", "POST", body),
    update: (id, body) => route(`/api/tables/${id}`, "PATCH", body),
    remove: id => route(`/api/tables/${id}`, "DELETE"),
  },
  managers: { list: () => route("/api/managers") },
  shifts: { list: (filters = {}) => route(`/api/shifts${query(filters)}`) },
  orders: {
    list: (filters = {}) => route(`/api/orders${query(filters)}`),
    create: body => route("/api/orders", "POST", body),
    update: (id, body) => route(`/api/orders/${id}`, "PATCH", body),
  },
};
