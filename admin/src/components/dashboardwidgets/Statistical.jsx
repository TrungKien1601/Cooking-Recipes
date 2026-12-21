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

  const cards = [
    {
      key: "users",
      label: t("totalUsers"),
      value: stats.users || 0,
      icon: <GroupIcon className="size-6" />,
      iconWrap: "bg-blue-50 text-blue-700 dark:bg-blue-500/15 dark:text-blue-300",
      accentBar: "bg-blue-500/70",
      valueClass: "text-gray-900 dark:text-white",
    },
    {
      key: "recipes",
      label: t("totalRecipes"),
      value: stats.recipes || 0,
      icon: <RecipeIcon className="size-6" />,
      iconWrap: "bg-brand-50 text-brand-700 dark:bg-brand-500/15 dark:text-brand-300",
      accentBar: "bg-brand-500",
      valueClass: "text-gray-900 dark:text-white",
      meta: !loading && (
        <div className="mt-2 flex flex-wrap items-center gap-1.5">
          <span className="inline-flex items-center rounded-full bg-gray-100 px-2 py-0.5 text-[11px] font-medium text-gray-700 dark:bg-white/10 dark:text-gray-200 tabular-nums">
            User: {userRecipeCount}
          </span>
          <span className="inline-flex items-center rounded-full bg-brand-50 px-2 py-0.5 text-[11px] font-medium text-brand-700 dark:bg-brand-500/20 dark:text-brand-300 tabular-nums">
            AI: {aiRecipeCount}
          </span>
        </div>
      ),
    },
    {
      key: "pending",
      label: t("pendingModeration"),
      value: pendingCount,
      icon: <TimeIcon className="size-6" />,
      iconWrap:
        pendingCount > 0
          ? "bg-orange-50 text-orange-700 dark:bg-orange-500/15 dark:text-orange-300"
          : "bg-gray-100 text-gray-600 dark:bg-gray-800 dark:text-gray-300",
      accentBar: pendingCount > 0 ? "bg-orange-500" : "bg-gray-300 dark:bg-gray-700",
      valueClass:
        pendingCount > 0
          ? "text-orange-700 dark:text-orange-300"
          : "text-gray-900 dark:text-white",
      badge: pendingCount > 0 && !loading && (
        <span className="inline-flex items-center gap-1 rounded-full bg-orange-50 px-2 py-0.5 text-[11px] font-semibold text-orange-700 dark:bg-orange-500/20 dark:text-orange-300">
          <span className="h-1.5 w-1.5 rounded-full bg-orange-500" aria-hidden="true" />
          {pendingCount}
        </span>
      ),
    },
    {
      key: "ingredients",
      label: t("totalIngredients"),
      value: stats.ingredients || 0,
      icon: <BoxIconLine className="size-6" />,
      iconWrap: "bg-emerald-50 text-emerald-700 dark:bg-emerald-500/15 dark:text-emerald-300",
      accentBar: "bg-emerald-500/80",
      valueClass: "text-gray-900 dark:text-white",
    },
  ];

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4 md:gap-6">
      {cards.map((card) => (
        <div
          key={card.key}
          className="group relative overflow-hidden rounded-2xl border border-gray-200 bg-white p-5 transition-all duration-200 hover:-translate-y-0.5 hover:border-brand-300 hover:shadow-sm motion-reduce:transform-none dark:border-gray-800 dark:bg-white/[0.03] dark:hover:border-brand-700 md:p-6"
        >
          <span
            className={`absolute inset-x-0 top-0 h-1 ${card.accentBar}`}
            aria-hidden="true"
          />
          <div className="flex items-start justify-between">
            <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${card.iconWrap}`}>
              {card.icon}
            </div>
            {card.badge}
          </div>

          <div className="mt-5">
            <span className="text-sm font-medium text-gray-600 dark:text-gray-300">
              {card.label}
            </span>
            {loading ? (
              <div
                className="mt-2 h-8 w-24 animate-pulse rounded-lg bg-gray-200 dark:bg-gray-700"
                role="status"
                aria-busy="true"
                aria-label={t("loadingData")}
              />
            ) : (
              <h4 className={`mt-1.5 text-title-sm font-bold tabular-nums ${card.valueClass}`}>
                {card.value.toLocaleString(numberLocale)}
              </h4>
            )}
            {card.meta}
          </div>
        </div>
      ))}
    </div>
  );
}
