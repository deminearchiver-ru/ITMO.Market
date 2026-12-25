import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";

import LoginPage from "./pages/LoginPage";
import AdminLayout from "./components/AdminLayout";
import AppsListPage from "./pages/AppsListPage";
import AppFormPage from "./pages/AppFormPage";

function ProtectedRoute({ children }) {
  const token = localStorage.getItem("admin_token");
  if (!token) {
    return <Navigate to="/login" replace />;
  }
  return children;
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<LoginPage />} />

        <Route
          path="/"
          element={
            <ProtectedRoute>
              <AdminLayout />
            </ProtectedRoute>
          }
        >
          <Route index element={<Navigate to="/apps" replace />} />
          <Route path="apps" element={<AppsListPage />} />
          <Route path="apps/new" element={<AppFormPage />} />
          <Route path="apps/:id/edit" element={<AppFormPage />} />
        </Route>

        <Route path="*" element={<Navigate to="/apps" replace />} />
      </Routes>
    </BrowserRouter>
  );
}
