import { useState, useEffect } from "react";
import axios from "axios";
import {
  BoxIconLine,
  GroupIcon,
  RecipeIcon,
  TimeIcon,
} from "../../icons";
import { useLanguage } from "../../hooks/useLanguage";

export default function Statiscal({ stats: propStats, loading: propLoading }) {
  const { t, lang } = useLanguage();
  const numberLocale = lang === "en" ? "en-US" : "vi-VN";
  const [localStats, setLocalStats] = useState({
    users: 0,
    recipes: 0,
    ingredients: 0,
    pendingRecipesCount: 0,
    sourceBreakdown: { user: 0, ai: 0 },
  });
  const [localLoading, setLocalLoading] = useState(true);

  const isControlled = propStats !== undefined;
  const stats = (isControlled ? propStats : localStats) || localStats;
  const loading = isControlled ? Boolean(propLoading) : localLoading;

  useEffect(() => {
    if (isControlled) return;
    const fetchDashboardStats = async () => {
      const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
      if (!token) {
        setLocalLoading(false);
        return;
      }
      try {
        const response = await axios.get('/api/admin/dashboard/stats', {
          headers: { "x-access-token": token }
        });
        if (response.data.success) {
          setLocalStats(response.data.data);
        }
      } catch (error) {
        console.error("Lỗi khi tải thống kê:", error);
      } finally {
        setLocalLoading(false);
      }
    };

    fetchDashboardStats();
  }, [isControlled]);

  const userRecipeCount = stats.sourceBreakdown?.user || 0;
  const aiRecipeCount = stats.sourceBreakdown?.ai || 0;
  const pendingCount = stats.pendingRecipesCount || 0;

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4 md:gap-6">
      <div className="rounded-2xl border border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] md:p-6">
        <div className="flex items-center justify-center w-12 h-12 bg-blue-50 text-blue-600 rounded-xl dark:bg-blue-500/10 dark:text-blue-400">
          <GroupIcon className="size-6" />
        </div>

        <div className="flex items-end justify-between mt-5">
          <div>
            <span className="text-sm text-gray-500 dark:text-gray-400">
              {t("totalUsers")}
            </span>
            <h4 className="mt-2 font-bold text-gray-800 text-title-sm dark:text-white/90">
              {loading ? "..." : (stats.users || 0).toLocaleString(numberLocale)}
            </h4>
          </div>
        </div>
      </div>

      <div className="rounded-2xl border border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] md:p-6">
        <div className="flex items-center justify-center w-12 h-12 bg-green-50 text-green-600 rounded-xl dark:bg-green-500/10 dark:text-green-400">
          <RecipeIcon className="size-6" />
        </div>
        <div className="flex items-end justify-between mt-5">
          <div>
            <span className="text-sm text-gray-500 dark:text-gray-400">
              {t("totalRecipes")}
            </span>
            <h4 className="mt-2 font-bold text-gray-800 text-title-sm dark:text-white/90">
              {loading ? "..." : (stats.recipes || 0).toLocaleString(numberLocale)}
            </h4>
            {!loading && (
              <p className="mt-1 text-xs text-gray-400">
                User: {userRecipeCount} • AI: {aiRecipeCount}
              </p>
            )}
          </div>
        </div>
      </div>

      <div className="rounded-2xl border border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] md:p-6">
        <div className={`flex items-center justify-center w-12 h-12 rounded-xl ${
          pendingCount > 0
            ? "bg-orange-50 text-orange-600 dark:bg-orange-500/10 dark:text-orange-400"
            : "bg-gray-100 text-gray-600 dark:bg-gray-800 dark:text-gray-400"
        }`}>
          <TimeIcon className="size-6" />
        </div>
        <div className="flex items-end justify-between mt-5">
          <div>
            <span className="text-sm text-gray-500 dark:text-gray-400">
              {t("pendingModeration")}
            </span>
            <h4 className={`mt-2 font-bold text-title-sm ${
              pendingCount > 0 ? "text-orange-600 dark:text-orange-400" : "text-gray-800 dark:text-white/90"
            }`}>
              {loading ? "..." : pendingCount.toLocaleString(numberLocale)}
            </h4>
          </div>
        </div>
      </div>

      <div className="rounded-2xl border border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] md:p-6">
        <div className="flex items-center justify-center w-12 h-12 bg-purple-50 text-purple-600 rounded-xl dark:bg-purple-500/10 dark:text-purple-400">
          <BoxIconLine className="size-6" />
        </div>
        <div className="flex items-end justify-between mt-5">
          <div>
            <span className="text-sm text-gray-500 dark:text-gray-400">
              {t("totalIngredients")}
            </span>
            <h4 className="mt-2 font-bold text-gray-800 text-title-sm dark:text-white/90">
              {loading ? "..." : (stats.ingredients || 0).toLocaleString(numberLocale)}
            </h4>
          </div>
        </div>
      </div>
    </div>
  );
}
