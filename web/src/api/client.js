import axios from "axios";

const API_URL = "/api/v1";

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
      window.location.pathname !== "/login"
    ) {
      localStorage.removeItem("admin_token");
      window.location.href = "/login";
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

  getBuilds: (appId) => apiClient.get(`/builds/apps/${appId}`),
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
