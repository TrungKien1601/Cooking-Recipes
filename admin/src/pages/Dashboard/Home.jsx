import { useCallback, useEffect, useState } from "react";
import axios from "axios";
import Statiscal from "../../components/dashboardwidgets/Statistical";
import StatisticsChart from "../../components/dashboardwidgets/StatisticsChart";
import PendingRecipes from "../../components/dashboardwidgets/PendingRecipes";
import RecipeDifficultyChart from "../../components/dashboardwidgets/RecipeDifficultyChart";
import PageMeta from "../../components/common/PageMeta";
import { useLanguage } from "../../hooks/useLanguage";

export default function Home() {
  const { t } = useLanguage();
  const [dashboardStats, setDashboardStats] = useState(null);
  const [loadingStats, setLoadingStats] = useState(true);

  const fetchDashboardStats = useCallback(async () => {
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    if (!token) {
      setLoadingStats(false);
      return;
    }

    try {
      const response = await axios.get('/api/admin/dashboard/stats', {
        headers: { "x-access-token": token }
      });
      if (response.data.success) {
        setDashboardStats(response.data.data);
      }
    } catch (error) {
      console.error("Lỗi khi tải thống kê dashboard:", error);
    } finally {
      setLoadingStats(false);
    }
  }, []);

  useEffect(() => {
    fetchDashboardStats();
  }, [fetchDashboardStats]);

  return (
    <>
      <PageMeta
        title={t("dashboardTitle")}
        description={t("dashboardDesc")}
      />
      <div className="grid grid-cols-12 gap-4 md:gap-6">
        <div className="col-span-12">
          <Statiscal stats={dashboardStats} loading={loadingStats} />
        </div>

        <div className="col-span-12">
          <StatisticsChart />
        </div>

        <div className="col-span-12 xl:col-span-6">
          <PendingRecipes
            pendingRecipes={dashboardStats?.pendingRecipes}
            pendingCount={dashboardStats?.pendingRecipesCount}
            loading={loadingStats}
            onRefresh={fetchDashboardStats}
          />
        </div>

        <div className="col-span-12 xl:col-span-6">
          <RecipeDifficultyChart
            difficultyBreakdown={dashboardStats?.difficultyBreakdown}
            loading={loadingStats}
          />
        </div>
      </div>
    </>
  );
}
