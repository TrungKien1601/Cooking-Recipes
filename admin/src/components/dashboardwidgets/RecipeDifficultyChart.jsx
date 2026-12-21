import { useEffect, useState } from "react";
import Chart from "react-apexcharts";
import axios from "axios";
import { useLanguage } from "../../hooks/useLanguage";

export default function RecipeDifficultyChart({ difficultyBreakdown, loading: propLoading }) {
  const { t } = useLanguage();
  const [localSeries, setLocalSeries] = useState([0, 0, 0]);
  const [localLoading, setLocalLoading] = useState(true);

  const isControlled = difficultyBreakdown !== undefined;
  const loading = isControlled ? Boolean(propLoading) : localLoading;

  const series = isControlled
    ? [
        difficultyBreakdown?.easy || 0,
        difficultyBreakdown?.medium || 0,
        difficultyBreakdown?.hard || 0,
      ]
    : localSeries;

  const labels = [t("easy"), t("medium"), t("hard")];

  useEffect(() => {
    if (isControlled) return;
    const fetchData = async () => {
      try {
        const token = localStorage.getItem("admin_token") || sessionStorage.getItem("admin_token");
        if (!token) {
          setLocalLoading(false);
          return;
        }
        const res = await axios.get("/api/admin/dashboard/stats", {
          headers: { "x-access-token": token },
        });

        if (res.data.success) {
          const diff = res.data.data?.difficultyBreakdown || {};
          setLocalSeries([diff.easy || 0, diff.medium || 0, diff.hard || 0]);
        }
      } catch (err) {
        console.error("Lỗi tải dữ liệu biểu đồ:", err);
      } finally {
        setLocalLoading(false);
      }
    };

    fetchData();
  }, [isControlled]);

  const options = {
    chart: {
      type: "donut",
      fontFamily: "Outfit, sans-serif",
    },
    labels: labels,
    colors: ["#059669", "#D97706", "#DC2626"],
    legend: {
      position: "bottom",
      fontFamily: "Outfit, sans-serif",
      markers: {
        radius: 12,
      },
      itemMargin: {
        horizontal: 10,
        vertical: 5
      }
    },
    plotOptions: {
      pie: {
        donut: {
          size: "65%",
          labels: {
            show: true,
            total: {
              show: true,
              label: t("totalDishes"),
              fontSize: "16px",
              fontFamily: "Outfit, sans-serif",
              fontWeight: 600,
              color: "#6B7280",
              formatter: function (w) {
                return w.globals.seriesTotals.reduce((a, b) => a + b, 0);
              }
            }
          }
        }
      }
    },
    dataLabels: {
      enabled: true,
    },
    tooltip: {
      enabled: true,
      y: {
        formatter: function (val) {
          return val + " " + t("dishesUnit");
        }
      }
    },
    stroke: {
      show: false
    }
  };

  return (
    <div className="flex flex-col h-full overflow-hidden rounded-2xl border border-gray-200 bg-white px-4 pb-3 pt-4 shadow-theme-xs dark:border-gray-800 dark:bg-white/[0.03] sm:px-6">
      <div className="flex flex-col gap-2 mb-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white">
            {t("difficultyTitle")}
          </h3>
          <p className="text-xs text-gray-600 dark:text-gray-300 mt-1">
            {t("difficultySubtitle")}
          </p>
        </div>
      </div>

      <div className="flex-1 flex items-center justify-center min-h-[300px]">
        {loading ? (
          <div
            className="h-48 w-48 rounded-full border-[24px] border-gray-200 dark:border-gray-700 animate-pulse"
            role="status"
            aria-busy="true"
            aria-label={t("analyzingData")}
          />
        ) : series.every(val => val === 0) ? (
          <div className="text-gray-600 dark:text-gray-300 text-sm">{t("noRecipeData")}</div>
        ) : (
          <div className="w-full max-w-[350px]">
            <Chart options={options} series={series} type="donut" height={320} />
          </div>
        )}
      </div>
    </div>
  );
}
