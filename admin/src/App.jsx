import { BrowserRouter as Router, Routes, Route, Navigate } from "react-router";
import SignIn from "./pages/AuthPages/SignIn";
import NotFound from "./pages/OtherPage/NotFound";
import UserProfiles from "./pages/UserProfiles";
import RecipeTables from "./pages/Tables/Recipes";
import IngreTables from "./pages/Tables/Ingredients";
import TagTables from "./pages/Tables/Tags";
import PantryTables from "./pages/Tables/Pantries";
import UserTables from "./pages/Tables/Users";
import ActivityLog from "./pages/Tables/ActivityLog";
import ProductCacheTables from "./pages/Tables/ProductCache";
import Notifications from "./pages/Notifications";
import AppLayout from "./layout/AppLayout";
import { ScrollToTop } from "./components/common/ScrollToTop";
import Home from "./pages/Dashboard/Home";
import ProtectedRoute from "./ProtectedRoute";
import ResetPassword from "./pages/AuthPages/ResetPassword";
import { AuthProvider } from "./hooks/AuthProvider";

export default function App() {
  return (
    <>
      <Router>
        <AuthProvider>
          <ScrollToTop />
          <Routes>
            <Route path="/" element={<Navigate to="/admin/signin"/>} />
            {/* Auth Layout */}
            <Route path="/admin/signin" element={<SignIn />} />
            <Route path="/admin/reset_password" element={<ResetPassword />} />

            {/* Dashboard Layout */}
            <Route path="/admin" element={
              <ProtectedRoute>
                <AppLayout />
              </ProtectedRoute>
              }>
              <Route index element={<Home />} />

              {/* Others Page */}
              <Route path="profile" element={<UserProfiles />} />
              <Route path="notifications" element={<Notifications />} />

              {/* Tables */}
              <Route path="recipe-tables" element={<RecipeTables />} />
              <Route path="ingredient-tables" element={<IngreTables />} />
              <Route path="tag-tables" element={<TagTables />} />
              <Route path="pantry-tables" element={<PantryTables />} />
              <Route path="user-tables" element={<UserTables />} />
              <Route path="activity-log" element={<ActivityLog />} />
              <Route path="product-cache-tables" element={<ProductCacheTables />} />
            </Route>

            {/* Fallback Route */}
            <Route path="*" element={<NotFound />} />
          </Routes>
        </AuthProvider>
      </Router>
    </>
  );
}
