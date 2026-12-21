import { useEffect, useState } from "react";
import axios from "axios";
import { Link } from "react-router";
import {
  Table,
  TableBody,
  TableCell,
  TableHeader,
  TableRow,
} from "../ui/table";
import Badge from "../ui/badge/Badge";
import { Modal } from "../ui/modal";
import Button from "../ui/button/Button";
import { useLanguage } from "../../hooks/useLanguage";
import { translateStatus } from "../../i18n/translations";

export default function PendingRecipes({
  pendingRecipes: propRecipes,
  pendingCount,
  loading: propLoading,
  onRefresh,
}) {
  const { t, lang } = useLanguage();
  const rejectPresets = t("rejectPresets");
  const [localRecipes, setLocalRecipes] = useState([]);
  const [localLoading, setLocalLoading] = useState(true);
  const [processingId, setProcessingId] = useState(null);

  // State modal nhập lý do từ chối
  const [rejectTarget, setRejectTarget] = useState(null);
  const [rejectReason, setRejectReason] = useState("");

  const isControlled = propRecipes !== undefined;
  const recipes = (isControlled ? propRecipes : localRecipes) || [];
  const isLoading = isControlled ? Boolean(propLoading) : localLoading;

  const getToken = () => localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');

  useEffect(() => {
    if (isControlled) return;
    const fetchPendingRecipes = async () => {
      const token = getToken();
      if (!token) {
        setLocalLoading(false);
        return;
      }
      try {
        const res = await axios.get('/api/admin/dashboard/stats', {
          headers: { "x-access-token": token }
        });
        if (res.data.success) {
          setLocalRecipes(res.data.data?.pendingRecipes || []);
        }
      } catch (err) {
        console.error("Lỗi lấy dữ liệu dashboard:", err);
      } finally {
        setLocalLoading(false);
      }
    };

    fetchPendingRecipes();
  }, [isControlled]);

  const handleModerate = async (recipeId, status, reason = "") => {
    const token = getToken();
    setProcessingId(recipeId);
    try {
      const res = await axios.patch(
        `/api/admin/recipe/${recipeId}/status`,
        { status, reason },
        { headers: { "x-access-token": token } }
      );
      if (res.data.success) {
        if (!isControlled) {
          setLocalRecipes(prev => prev.filter(r => r._id !== recipeId));
        }
        if (onRefresh) await onRefresh();
        setRejectTarget(null);
        setRejectReason("");
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      alert(err.response?.data?.message || t("statusUpdateError"));
    } finally {
      setProcessingId(null);
    }
  };

  return (
    <div className="overflow-hidden rounded-2xl border border-gray-200 bg-white px-4 pb-3 pt-4 dark:border-gray-800 dark:bg-white/[0.03] sm:px-6 h-full flex flex-col">
      <div className="flex flex-col gap-2 mb-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h3 className="text-lg font-semibold text-gray-800 dark:text-white/90">
            {t("pendingRecipesTitle")} {typeof pendingCount === 'number' && pendingCount > 0 ? `(${pendingCount})` : ""}
          </h3>
          <p className="text-xs text-gray-500 mt-1">{t("pendingRecipesSubtitle")}</p>
        </div>
        <Link
          to="/admin/recipe-tables"
          className="text-xs font-medium text-brand-500 hover:text-brand-600 dark:text-brand-400"
        >
          {t("viewAll")} →
        </Link>
      </div>

      <div className="max-w-full overflow-x-auto max-h-[360px] overflow-y-auto custom-scrollbar flex-1">
        <Table>
          <TableHeader className="border-gray-100 dark:border-gray-800 border-y sticky top-0 z-10 bg-white dark:bg-gray-900">
            <TableRow>
              <TableCell isHeader className="py-3 font-medium text-gray-500 text-start text-theme-xs dark:text-gray-400">
                {t("colRecipe")}
              </TableCell>
              <TableCell isHeader className="py-3 font-medium text-gray-500 text-start text-theme-xs dark:text-gray-400">
                {t("colAuthor")}
              </TableCell>
              <TableCell isHeader className="py-3 font-medium text-gray-500 text-center text-theme-xs dark:text-gray-400">
                {t("colStatus")}
              </TableCell>
              <TableCell isHeader className="py-3 font-medium text-gray-500 text-end text-theme-xs dark:text-gray-400">
                {t("colQuickAction")}
              </TableCell>
            </TableRow>
          </TableHeader>

          <TableBody className="divide-y divide-gray-100 dark:divide-gray-800">
            {isLoading ? (
              Array.from({ length: 3 }).map((_, idx) => (
                <TableRow key={`skeleton-${idx}`}>
                  <TableCell colSpan={4} className="py-3">
                    <div className="flex items-center gap-3 animate-pulse" role="status" aria-busy="true">
                      <div className="h-[46px] w-[46px] rounded-md bg-gray-200 dark:bg-gray-700 shrink-0" />
                      <div className="flex-1 space-y-2">
                        <div className="h-3.5 w-2/5 rounded bg-gray-200 dark:bg-gray-700" />
                        <div className="h-3 w-1/4 rounded bg-gray-100 dark:bg-gray-800" />
                      </div>
                      <div className="h-7 w-24 rounded-lg bg-gray-200 dark:bg-gray-700" />
                    </div>
                  </TableCell>
                </TableRow>
              ))
            ) : recipes.length === 0 ? (
              <TableRow>
                <TableCell colSpan={4} className="py-8 text-center text-gray-600 dark:text-gray-300 text-sm">{t("noPendingRecipes")}</TableCell>
              </TableRow>
            ) : (
              recipes.map((product) => (
                <TableRow key={product._id} className="transition-colors hover:bg-gray-50/80 dark:hover:bg-white/[0.03]">
                  <TableCell className="py-3">
                    <div className="flex items-center gap-3">
                      <div className="h-[46px] w-[46px] overflow-hidden rounded-md border border-gray-100 dark:border-gray-700 shrink-0">
                        {product.image ? (
                          <img
                            src={product.image.startsWith('http') || product.image.startsWith('/') ? product.image : `/${product.image}`}
                            className="h-full w-full object-cover"
                            alt={product.name}
                            onError={(e) => { e.target.onerror = null; e.target.style.display = 'none'; }}
                          />
                        ) : (
                          <div className="h-full w-full bg-gray-100 flex items-center justify-center text-xs text-gray-400">No img</div>
                        )}
                      </div>
                      <div className="min-w-0">
                        <p className="font-medium text-gray-800 text-theme-sm dark:text-white/90 line-clamp-1">
                          {product.name}
                        </p>
                        <span className="text-gray-500 text-theme-xs dark:text-gray-400">
                          {product.cookTimeMinutes}{t("minsShort")} • {product.servings} {t("servingsUnit")}
                        </span>
                      </div>
                    </div>
                  </TableCell>
                  <TableCell className="py-3 text-gray-500 text-theme-sm dark:text-gray-400">
                    {product.author?.username || t("anonymous")}
                  </TableCell>
                  <TableCell className="py-3 text-center">
                    <Badge size="sm" color="warning">
                      {translateStatus(product.status, lang)}
                    </Badge>
                  </TableCell>
                  <TableCell className="py-3 text-end">
                    <div className="inline-flex items-center gap-1.5">
                      <button
                        type="button"
                        disabled={processingId === product._id}
                        onClick={() => handleModerate(product._id, 'Đã duyệt')}
                        title={t("approveTitle")}
                        className="cursor-pointer px-3 py-1.5 text-xs font-semibold rounded-lg bg-emerald-50 text-emerald-700 hover:bg-emerald-100 border border-emerald-200 transition-colors disabled:opacity-50 dark:bg-emerald-500/15 dark:text-emerald-300 dark:border-emerald-500/30"
                      >
                        {t("approveBtn")}
                      </button>
                      <button
                        type="button"
                        disabled={processingId === product._id}
                        onClick={() => {
                          setRejectTarget(product);
                          setRejectReason("");
                        }}
                        title={t("rejectTitle")}
                        className="cursor-pointer px-3 py-1.5 text-xs font-semibold rounded-lg bg-red-50 text-red-700 hover:bg-red-100 border border-red-200 transition-colors disabled:opacity-50 dark:bg-red-500/15 dark:text-red-300 dark:border-red-500/30"
                      >
                        {t("rejectBtn")}
                      </button>
                    </div>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      {/* Modal Lý do từ chối */}
      <Modal isOpen={Boolean(rejectTarget)} onClose={() => setRejectTarget(null)} className="max-w-md m-4">
        <div className="p-6 bg-white dark:bg-gray-900 rounded-2xl">
          <h4 className="text-lg font-bold text-gray-800 dark:text-white mb-1">
            {t("rejectModalTitle")}
          </h4>
          <p className="text-xs text-gray-500 mb-4">
            {t("dishLabel")} <span className="font-semibold text-gray-700 dark:text-gray-300">{rejectTarget?.name}</span>
          </p>

          <div className="flex flex-wrap gap-1.5 mb-3">
            {rejectPresets.map((preset) => (
              <button
                key={preset}
                type="button"
                onClick={() => setRejectReason(preset)}
                className="text-left text-xs px-2.5 py-1 rounded-full border border-gray-200 dark:border-gray-700 hover:bg-gray-100 dark:hover:bg-gray-800 text-gray-600 dark:text-gray-300"
              >
                + {preset}
              </button>
            ))}
          </div>

          <textarea
            rows={3}
            value={rejectReason}
            onChange={(e) => setRejectReason(e.target.value)}
            placeholder={t("rejectPlaceholder")}
            className="w-full p-2.5 text-sm border rounded-xl bg-transparent dark:border-gray-700 dark:text-white outline-none focus:border-brand-500"
          />

          <div className="flex justify-end gap-2 mt-4">
            <Button size="sm" variant="outline" onClick={() => setRejectTarget(null)}>
              {t("cancelBtn")}
            </Button>
            <Button
              size="sm"
              className="bg-red-600 hover:bg-red-700 text-white"
              disabled={!rejectReason.trim() || processingId === rejectTarget?._id}
              onClick={() => handleModerate(rejectTarget._id, 'Từ chối', rejectReason)}
            >
              {processingId === rejectTarget?._id ? t("processing") : t("confirmRejectBtn")}
            </Button>
          </div>
        </div>
      </Modal>
    </div>
  );
}
