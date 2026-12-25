import axios from "axios";

const normalizeOrigin = (value) => (value ?? "").trim().replace(/\/+$/, "");

export const API_ORIGIN = normalizeOrigin(import.meta.env.VITE_API_BASE_URL);
export const API_URL = `${API_ORIGIN}/api/v1`;

const LOGIN_PATH = `${import.meta.env.BASE_URL}login`;

export function resolveAssetUrl(path) {
  if (!path) return "";
  if (/^https?:\/\//i.test(path)) return path;
  const normalizedPath = path.startsWith("/") ? path : `/${path}`;
  return `${API_ORIGIN}${normalizedPath}`;
}

export function formatApiError(error, fallbackMessage) {
  const detail = error?.response?.data?.detail;
  if (typeof detail === "string" && detail.trim()) {
    return detail;
  }
  if (Array.isArray(detail) && detail.length > 0) {
    return detail
      .map((item) => {
        if (typeof item === "string") return item;
        const loc = Array.isArray(item?.loc) ? item.loc.join(".") : "";
        const msg = item?.msg ?? "Ошибка валидации";
        return loc ? `${loc}: ${msg}` : msg;
      })
      .join("; ");
  }
  return error?.message || fallbackMessage;
}

export const apiClient = axios.create({
  baseURL: API_URL,
});

apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem("admin_token");
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (
      error.response?.status === 401 &&
      window.location.pathname !== LOGIN_PATH
    ) {
      localStorage.removeItem("admin_token");
      window.location.replace(LOGIN_PATH);
    }
    return Promise.reject(error);
  },
);

export const storeApi = {
  login: (username, password) =>
    apiClient.post("/auth/login", { username, password }),

  getCategories: () => apiClient.get("/categories/"),
  getApps: (params) => apiClient.get("/apps/", { params }),
  getAppById: (id) => apiClient.get(`/apps/${id}`),

  createApp: (data) => apiClient.post("/apps/", data),
  updateApp: (id, data) => apiClient.patch(`/apps/${id}`, data),
  deleteApp: (id) => apiClient.delete(`/apps/${id}`),

  getIconUrl: (id) => `${API_URL}/apps/${id}/icon/`,
  resolveAssetUrl,
  uploadIcon: (id, file) => {
    const formData = new FormData();
    formData.append("file", file);
    return apiClient.put(`/apps/${id}/icon/`, formData);
  },

  getScreenshots: (id) => apiClient.get(`/apps/${id}/screenshots/`),
  uploadScreenshot: (id, file) => {
    const formData = new FormData();
    formData.append("file", file);
    return apiClient.post(`/apps/${id}/screenshots/`, formData);
  },
  deleteScreenshot: (id, index) =>
    apiClient.delete(`/apps/${id}/screenshots/${index}`),

  getBuilds: (appId, params = { limit: 100 }) =>
    apiClient.get(`/builds/apps/${appId}`, { params }),
  uploadBuild: (appId, { version_name, version_code, architecture, file }) => {
    const formData = new FormData();
    formData.append("version_name", version_name);
    formData.append("version_code", version_code);
    formData.append("architecture", architecture);
    formData.append("file", file);
    return apiClient.post(`/builds/apps/${appId}`, formData);
  },
  deleteBuild: (buildId) => apiClient.delete(`/builds/${buildId}`),
};
