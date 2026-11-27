import { useCallback, useEffect, useState } from "react";
import axios from "axios";
import dayjs from "dayjs";
import { useAuth } from "../../hooks/AuthProvider";
import { useModal } from "../../hooks/useModal";
import TableActionMenu from "./Action/TableActionMenu";

import {
  Table,
  TableBody,
  TableCell,
  TableHeader,
  TableRow,
} from "../ui/table";
import {
  PlusIcon,
  ChevronLeftIcon,
} from "../../icons";
import Badge from "../ui/badge/Badge";
import { Modal } from "../ui/modal";
import Input from "../form/input/InputField";
import Label from "../form/Label";
import Button from "../ui/button/Button";
import Select from "../form/Select";

const CATEGORY_OPTIONS = [
  { value: "Thịt", label: "Thịt" },
  { value: "Hải sản", label: "Hải sản" },
  { value: "Rau củ", label: "Rau củ" },
  { value: "Trái cây", label: "Trái cây" },
  { value: "Trứng/Sữa", label: "Trứng/Sữa" },
  { value: "Gia vị/Đồ khô", label: "Gia vị/Đồ khô" },
  { value: "Đồ uống", label: "Đồ uống" },
  { value: "Khác", label: "Khác" },
];

const STORAGE_OPTIONS = [
  { value: "Ngăn mát", label: "Ngăn mát" },
  { value: "Ngăn đông", label: "Ngăn đông" },
  { value: "Tủ bếp", label: "Tủ bếp" },
];

const INITIAL_FORM = {
  id: "",
  barcode: "",
  name: "",
  category: "Khác",
  unit: "cái",
  storage: "Tủ bếp",
  image_url: "",
  description: "",
  calories: 0,
  protein: 0,
  carbs: 0,
  fat: 0,
};

export default function ProductCache() {
  const { user } = useAuth();
  const isAdmin = user?.role?._id === 1;
  const { isOpen: modalIsOpen, openModal, closeModal } = useModal();

  const [items, setItems] = useState([]);
  const [isLoading, setIsLoading] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [sourceFilter, setSourceFilter] = useState("ALL");

  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalItems, setTotalItems] = useState(0);
  const itemsPerPage = 15;

  const [formData, setFormData] = useState(INITIAL_FORM);
  const [isSaving, setIsSaving] = useState(false);

  const getToken = () => localStorage.getItem("admin_token") || sessionStorage.getItem("admin_token");

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearch(searchTerm.trim());
      setCurrentPage(1);
    }, 300);
    return () => clearTimeout(timer);
  }, [searchTerm]);

  const apiLoadCache = useCallback(async () => {
    const token = getToken();
    if (!token) return;
    try {
      setIsLoading(true);
      const res = await axios.get("/api/admin/product-cache", {
        headers: { "x-access-token": token },
        params: {
          page: currentPage,
          limit: itemsPerPage,
          search: debouncedSearch,
          source: sourceFilter,
        },
      });
      if (res.data.success) {
        setItems(res.data.items || []);
        setTotalPages(res.data.pagination?.totalPages || 1);
        setTotalItems(res.data.pagination?.total || 0);
      }
    } catch (err) {
      console.error("Lỗi tải ProductCache:", err);
    } finally {
      setIsLoading(false);
    }
  }, [currentPage, debouncedSearch, sourceFilter]);

  useEffect(() => {
    apiLoadCache();
  }, [apiLoadCache]);

  const handleOpenCreate = () => {
    setFormData(INITIAL_FORM);
    openModal();
  };

  const handleOpenEdit = (id) => {
    const target = items.find((i) => i._id === id);
    if (!target) return;
    setFormData({
      id: target._id,
      barcode: target.barcode || "",
      name: target.name || "",
      category: target.category || "Khác",
      unit: target.unit || "cái",
      storage: target.storage || "Tủ bếp",
      image_url: target.image_url || "",
      description: target.description || "",
      calories: target.nutrients?.calories || 0,
      protein: target.nutrients?.protein || 0,
      carbs: target.nutrients?.carbs || 0,
      fat: target.nutrients?.fat || 0,
    });
    openModal();
  };

  const handleSave = async (e) => {
    e.preventDefault();
    if (!formData.barcode.trim() || !formData.name.trim()) {
      return alert("Vui lòng nhập đầy đủ mã vạch và tên sản phẩm!");
    }

    const token = getToken();
    const payload = {
      barcode: formData.barcode.trim(),
      name: formData.name.trim(),
      category: formData.category,
      unit: formData.unit.trim() || "cái",
      storage: formData.storage,
      image_url: formData.image_url.trim(),
      description: formData.description.trim(),
      nutrients: {
        calories: Number(formData.calories) || 0,
        protein: Number(formData.protein) || 0,
        carbs: Number(formData.carbs) || 0,
        fat: Number(formData.fat) || 0,
      },
    };

    setIsSaving(true);
    try {
      const res = formData.id
        ? await axios.put(`/api/admin/product-cache/${formData.id}`, payload, {
            headers: { "x-access-token": token },
          })
        : await axios.post("/api/admin/product-cache", payload, {
            headers: { "x-access-token": token },
          });

      if (res.data.success) {
        alert(res.data.message);
        closeModal();
        apiLoadCache();
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      alert(err.response?.data?.message || "Lỗi khi lưu dữ liệu mã vạch");
    } finally {
      setIsSaving(false);
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Xóa cache mã vạch này? Lần quét sau hệ thống sẽ tra cứu lại từ AI/OpenFoodFacts.")) return;
    const token = getToken();
    try {
      const res = await axios.delete(`/api/admin/product-cache/${id}`, {
        headers: { "x-access-token": token },
      });
      if (res.data.success) {
        alert("Đã xóa cache mã vạch");
        apiLoadCache();
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      alert(err.response?.data?.message || "Lỗi khi xóa");
    }
  };

  return (
    <div className="max-w-full overflow-hidden rounded-2xl border border-gray-200 bg-white px-4 pb-3 pt-4 dark:border-gray-800 dark:bg-white/[0.03] sm:px-6">
      {/* HEADER */}
      <div className="flex flex-col gap-3 mb-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h3 className="text-lg font-semibold text-gray-800 dark:text-white/90">
            Kho Cache Mã Vạch AI ({totalItems})
          </h3>
          <p className="text-xs text-gray-500 mt-0.5">
            Chỉnh sửa tên, dinh dưỡng hoặc xóa các sản phẩm do Gemini AI / OpenFoodFacts nhận diện sai
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <input
            type="text"
            placeholder="Tìm mã vạch, tên sản phẩm..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="dark:bg-dark-900 h-10 w-60 rounded-lg border border-gray-200 bg-transparent px-3 text-sm focus:border-brand-300 focus:outline-none dark:border-gray-800 dark:text-white/90"
          />

          <select
            value={sourceFilter}
            onChange={(e) => {
              setSourceFilter(e.target.value);
              setCurrentPage(1);
            }}
            className="h-10 rounded-lg border border-gray-200 bg-white px-3 text-sm text-gray-700 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-300 outline-none"
          >
            <option value="ALL">Tất cả nguồn</option>
            <option value="Gemini AI">Gemini AI</option>
            <option value="OpenFoodFacts">OpenFoodFacts</option>
            <option value="Admin">Admin</option>
          </select>

          <button
            onClick={handleOpenCreate}
            className="inline-flex items-center gap-1 rounded-lg bg-brand-500 px-4 py-2.5 text-sm font-medium text-white hover:bg-brand-600 transition"
          >
            <PlusIcon /> Thêm mã vạch
          </button>
        </div>
      </div>

      {/* TABLE */}
      <div className="overflow-x-auto rounded-xl border border-gray-200 bg-white dark:border-gray-800 dark:bg-gray-900">
        <Table>
          <TableHeader className="bg-gray-50 dark:bg-gray-800">
            <TableRow>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Sản phẩm</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Mã vạch</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Danh mục / Bảo quản</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Dinh dưỡng</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Nguồn</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Cập nhật</TableCell>
              <TableCell isHeader className="px-4 py-3 font-medium text-gray-500 text-end text-theme-sm dark:text-gray-400"></TableCell>
            </TableRow>
          </TableHeader>
          <TableBody className="divide-y divide-gray-100 dark:divide-gray-800">
            {isLoading ? (
              <TableRow>
                <TableCell colSpan={7} className="py-8 text-center text-gray-500">Đang tải dữ liệu...</TableCell>
              </TableRow>
            ) : items.length === 0 ? (
              <TableRow>
                <TableCell colSpan={7} className="py-8 text-center text-gray-500">Không có dữ liệu mã vạch.</TableCell>
              </TableRow>
            ) : (
              items.map((item) => (
                <TableRow key={item._id} className="hover:bg-gray-50 dark:hover:bg-gray-800/50">
                  <TableCell className="px-4 py-3">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 rounded-lg border border-gray-200 bg-gray-100 overflow-hidden shrink-0 flex items-center justify-center">
                        {item.image_url ? (
                          <img
                            src={item.image_url.startsWith("http") || item.image_url.startsWith("/") ? item.image_url : `/${item.image_url}`}
                            alt={item.name}
                            className="w-full h-full object-cover"
                            onError={(e) => { e.target.onerror = null; e.target.style.display = "none"; }}
                          />
                        ) : (
                          <span className="text-[10px] text-gray-400">No Img</span>
                        )}
                      </div>
                      <div>
                        <div className="font-medium text-gray-800 dark:text-white">{item.name}</div>
                        <div className="text-xs text-gray-500">Đơn vị: {item.unit || "cái"}</div>
                      </div>
                    </div>
                  </TableCell>
                  <TableCell className="px-4 py-3 font-mono text-xs text-gray-700 dark:text-gray-300">
                    {item.barcode}
                  </TableCell>
                  <TableCell className="px-4 py-3 text-center">
                    <div className="flex flex-col items-center gap-1 text-xs">
                      <span className="font-medium text-gray-700 dark:text-gray-300">{item.category || "Khác"}</span>
                      <span className="px-2 py-0.5 rounded bg-gray-100 dark:bg-gray-800 text-gray-500">{item.storage || "Tủ bếp"}</span>
                    </div>
                  </TableCell>
                  <TableCell className="px-4 py-3 text-center text-xs text-gray-600 dark:text-gray-300">
                    <div className="font-semibold text-orange-600">{item.nutrients?.calories || 0} kcal</div>
                    <div className="text-[11px] text-gray-400">
                      P:{item.nutrients?.protein || 0}g • C:{item.nutrients?.carbs || 0}g • F:{item.nutrients?.fat || 0}g
                    </div>
                  </TableCell>
                  <TableCell className="px-4 py-3 text-center">
                    <Badge
                      size="sm"
                      color={
                        item.source === "Admin"
                          ? "success"
                          : item.source === "OpenFoodFacts"
                          ? "info"
                          : "warning"
                      }
                    >
                      {item.source || "Gemini AI"}
                    </Badge>
                  </TableCell>
                  <TableCell className="px-4 py-3 text-center text-xs text-gray-400">
                    {dayjs(item.updatedAt).format("DD/MM/YYYY")}
                  </TableCell>
                  <TableCell className="px-4 py-3 text-end">
                    <TableActionMenu
                      id={item._id}
                      onEdit={handleOpenEdit}
                      onDelete={isAdmin ? handleDelete : null}
                    />
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      {/* Pagination */}
      <div className="flex items-center justify-between px-4 py-4">
        <span className="text-sm text-gray-500">
          Trang {currentPage} / {totalPages} (Tổng {totalItems} mã)
        </span>
        <div className="flex gap-2">
          <button
            onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
            disabled={currentPage === 1}
            className="p-2 rounded border border-gray-300 disabled:opacity-50 hover:bg-gray-50 dark:border-gray-700"
          >
            <ChevronLeftIcon className="w-4 h-4" />
          </button>
          <button
            onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
            disabled={currentPage >= totalPages}
            className="p-2 rounded border border-gray-300 disabled:opacity-50 hover:bg-gray-50 dark:border-gray-700"
          >
            <ChevronLeftIcon className="w-4 h-4 rotate-180" />
          </button>
        </div>
      </div>

      {/* MODAL CREATE / EDIT */}
      <Modal isOpen={modalIsOpen} onClose={closeModal} className="max-w-2xl m-4">
        <div className="p-6 bg-white dark:bg-gray-900 rounded-2xl max-h-[90vh] overflow-y-auto custom-scrollbar">
          <h4 className="text-xl font-bold text-gray-800 dark:text-white mb-1">
            {formData.id ? "Chỉnh sửa Cache Mã Vạch" : "Thêm Sản Phẩm Mã Vạch"}
          </h4>
          <p className="text-xs text-gray-500 mb-5">
            Dữ liệu chuẩn hóa sẽ được dùng ngay cho lần quét tiếp theo trên ứng dụng di động
          </p>

          <form onSubmit={handleSave} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <Label>Mã vạch <span className="text-red-500">*</span></Label>
                <Input
                  value={formData.barcode}
                  onChange={(e) => setFormData((p) => ({ ...p, barcode: e.target.value }))}
                  placeholder="VD: 8934563138165"
                />
              </div>
              <div>
                <Label>Tên sản phẩm <span className="text-red-500">*</span></Label>
                <Input
                  value={formData.name}
                  onChange={(e) => setFormData((p) => ({ ...p, name: e.target.value }))}
                  placeholder="VD: Mì Hảo Hảo Tôm Chua Cay"
                />
              </div>
              <div>
                <Label>Danh mục</Label>
                <Select
                  options={CATEGORY_OPTIONS}
                  defaultValue={formData.category}
                  onChange={(val) => setFormData((p) => ({ ...p, category: val }))}
                />
              </div>
              <div>
                <Label>Vị trí bảo quản</Label>
                <Select
                  options={STORAGE_OPTIONS}
                  defaultValue={formData.storage}
                  onChange={(val) => setFormData((p) => ({ ...p, storage: val }))}
                />
              </div>
              <div>
                <Label>Đơn vị</Label>
                <Input
                  value={formData.unit}
                  onChange={(e) => setFormData((p) => ({ ...p, unit: e.target.value }))}
                  placeholder="gói, chai, hộp..."
                />
              </div>
              <div>
                <Label>URL Ảnh sản phẩm</Label>
                <Input
                  value={formData.image_url}
                  onChange={(e) => setFormData((p) => ({ ...p, image_url: e.target.value }))}
                  placeholder="https://..."
                />
              </div>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 bg-gray-50 dark:bg-gray-800/50 p-3 rounded-xl">
              {[
                { key: "calories", label: "Calories (kcal)" },
                { key: "protein", label: "Protein (g)" },
                { key: "carbs", label: "Carbs (g)" },
                { key: "fat", label: "Fat (g)" },
              ].map((n) => (
                <div key={n.key}>
                  <Label className="text-xs">{n.label}</Label>
                  <Input
                    type="number"
                    min="0"
                    step="any"
                    value={formData[n.key]}
                    onChange={(e) => setFormData((p) => ({ ...p, [n.key]: e.target.value }))}
                  />
                </div>
              ))}
            </div>

            <div>
              <Label>Mô tả</Label>
              <textarea
                rows={2}
                value={formData.description}
                onChange={(e) => setFormData((p) => ({ ...p, description: e.target.value }))}
                className="w-full p-2.5 text-sm border rounded-lg bg-transparent dark:border-gray-700 dark:text-white outline-none focus:border-brand-500"
              />
            </div>

            <div className="flex justify-end gap-2 pt-3 border-t border-gray-100 dark:border-gray-800">
              <Button size="sm" variant="outline" onClick={closeModal} disabled={isSaving}>
                Hủy
              </Button>
              <Button size="sm" type="submit" disabled={isSaving}>
                {isSaving ? "Đang lưu..." : "Lưu thay đổi"}
              </Button>
            </div>
          </form>
        </div>
      </Modal>
    </div>
  );
}
