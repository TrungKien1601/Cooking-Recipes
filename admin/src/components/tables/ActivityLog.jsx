import dayjs from "dayjs";
import { useCallback, useEffect, useState } from "react";
import axios from "axios";
import { useModal } from "../../hooks/useModal";
import { Modal } from "../ui/modal";
import Button from "../ui/button/Button";
import { Dropdown } from "../ui/dropdown/Dropdown";
import Checkbox from "../form/input/Checkbox";
import ShowDetail from "./Action/ShowDetail";

import {
  Table,
  TableBody,
  TableCell,
  TableHeader,
  TableRow,
} from "../ui/table";
import {
  ChevronLeftIcon,
} from "../../icons";
import Badge from "../ui/badge/Badge";

const DetailRow = ({ label, value }) => (
  <div className="flex flex-col gap-1">
    <span className="text-xs font-medium text-gray-500 uppercase tracking-wider dark:text-gray-400">
      {label}
    </span>
    <span className="text-sm font-medium text-gray-900 dark:text-white/90 break-words">
      {value || "--"}
    </span>
  </div>
);

export default function ActivityLog() {
  const { isOpen: modalIsOpen, openModal, closeModal } = useModal();
  const [isLoading, setIsLoading] = useState(false);
  const [actLogData, setActLogData] = useState([]);

  // Server-side Filter, Search & Pagination
  const [searchTerm, setSearchTerm] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [isFilterOpen, setIsFilterOpen] = useState(false);
  const [checkedFilters, setCheckedFilters] = useState([]);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalLogs, setTotalLogs] = useState(0);
  const itemsPerPage = 15;

  const [selectedLog, setSelectedLog] = useState(null);

  const roleOptions = [
    { value: 'Administrator', label: 'Administrator' },
    { value: 'Moderator', label: 'Moderator' },
    { value: 'User', label: 'User' },
  ];

  const actionOptions = [
    { value: 'LOGIN', label: 'Login' },
    { value: 'CREATE', label: 'Create' },
    { value: 'UPDATE', label: 'Update' },
    { value: 'DELETE', label: 'Delete' },
  ];

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearch(searchTerm.trim());
      setCurrentPage(1);
    }, 300);
    return () => clearTimeout(timer);
  }, [searchTerm]);

  const apiLoadActivityLogs = useCallback(async () => {
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    if (!token) return;
    try {
      setIsLoading(true);
      const selectedRoles = checkedFilters.filter(f => ['Administrator', 'Moderator', 'User'].includes(f));
      const selectedActions = checkedFilters.filter(f => ['LOGIN', 'CREATE', 'UPDATE', 'DELETE'].includes(f));

      const res = await axios.get('/api/admin/activity-log', {
        headers: { "x-access-token": token },
        params: {
          page: currentPage,
          limit: itemsPerPage,
          search: debouncedSearch,
          roles: selectedRoles.join(','),
          actions: selectedActions.join(','),
        }
      });
      const result = res.data;
      if (!result.success) return alert(result.message);
      setActLogData(result.actlogs || []);
      setTotalPages(result.pagination?.totalPages || 1);
      setTotalLogs(result.pagination?.total ?? (result.actlogs?.length || 0));
    } catch (err) {
      console.error("Lỗi lấy dữ liệu:", err);
    } finally {
      setIsLoading(false);
    }
  }, [currentPage, debouncedSearch, checkedFilters]);

  useEffect(() => {
    apiLoadActivityLogs();
  }, [apiLoadActivityLogs]);

  const goToPage = (page) => {
    if (page >= 1 && page <= totalPages) setCurrentPage(page);
  };

  const handleToggleFilter = (value) => {
    setCurrentPage(1);
    setCheckedFilters((prev) =>
      prev.includes(value) ? prev.filter(item => item !== value) : [...prev, value]
    );
  };

  const handleView = (id) => {
    const log = actLogData.find(item => item._id === id);
    if (log) {
      setSelectedLog(log);
      openModal();
    }
  };

  const closeModalAndReset = () => {
    setSelectedLog(null);
    closeModal();
  };

  return (
    <div className="max-w-full overflow-hidden rounded-2xl border border-gray-200 bg-white px-4 pb-3 pt-4 dark:border-gray-800 dark:bg-white/[0.03] sm:px-6">
      <div className="flex flex-col gap-4 mb-4 sm:flex-row sm:items-center sm:justify-between">
        <h3 className="text-lg font-semibold text-gray-800 dark:text-white/90 shrink-0">
          Hoạt động hệ thống ({totalLogs})
        </h3>

        <div className="relative sm:flex-1 sm:max-w-md sm:mx-auto w-full">
          <span className="absolute -translate-y-1/2 pointer-events-none left-4 top-1/2">
            <svg className="fill-gray-500 dark:fill-gray-400" width="20" height="20" viewBox="0 0 20 20" fill="none">
              <path fillRule="evenodd" clipRule="evenodd" d="M3.04175 9.37363C3.04175 5.87693 5.87711 3.04199 9.37508 3.04199C12.8731 3.04199 15.7084 5.87693 15.7084 9.37363C15.7084 12.8703 12.8731 15.7053 9.37508 15.7053C5.87711 15.7053 3.04175 12.8703 3.04175 9.37363ZM9.37508 1.54199C5.04902 1.54199 1.54175 5.04817 1.54175 9.37363C1.54175 13.6991 5.04902 17.2053 9.37508 17.2053C11.2674 17.2053 13.003 16.5344 14.357 15.4176L17.177 18.238C17.4699 18.5309 17.9448 18.5309 18.2377 18.238C18.5306 17.9451 18.5306 17.4703 18.2377 17.1774L15.418 14.3573C16.5365 13.0033 17.2084 11.2669 17.2084 9.37363C17.2084 5.04817 13.7011 1.54199 9.37508 1.54199Z" fill="" />
            </svg>
          </span>
          <input
            type="text"
            placeholder="Tìm kiếm hành động, đối tượng..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="dark:bg-dark-900 h-10 w-full rounded-lg border border-gray-200 bg-transparent py-2.5 pl-12 pr-4 text-sm text-gray-800 shadow-theme-xs placeholder:text-gray-400 focus:border-brand-300 focus:outline-none focus:ring focus:ring-brand-500/10 dark:border-gray-800 dark:bg-gray-900 dark:text-white/90"
          />
        </div>

        <div className="relative shrink-0 flex justify-end">
          <div className="relative">
            <button
              onClick={() => setIsFilterOpen(!isFilterOpen)}
              className={`inline-flex items-center gap-2 h-10 rounded-lg border px-4 py-2 text-theme-sm font-medium shadow-theme-xs hover:bg-gray-50 dark:hover:bg-white/[0.03] ${
                checkedFilters.length > 0
                  ? "border-brand-500 text-brand-500 bg-brand-50 dark:bg-brand-500/10"
                  : "border-gray-300 text-gray-700 bg-white dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400"
              }`}
            >
              Lọc {checkedFilters.length > 0 && <span className="flex items-center justify-center w-5 h-5 ml-1 text-xs text-white rounded-full bg-brand-500">{checkedFilters.length}</span>}
            </button>

            <Dropdown
              isOpen={isFilterOpen}
              onClose={() => setIsFilterOpen(false)}
              className="absolute right-0 z-50 mt-2 w-56 flex flex-col rounded-xl border border-gray-200 bg-white p-2 shadow-theme-lg dark:border-gray-800 dark:bg-gray-900"
            >
              <div className="px-3 py-2 text-xs font-semibold text-gray-500 uppercase">Vai trò</div>
              <ul className="flex flex-col gap-1 mb-2">
                {roleOptions.map((opt) => (
                  <li key={opt.value}>
                    <label className="flex items-center gap-3 px-3 py-2 rounded-lg cursor-pointer hover:bg-gray-100 dark:hover:bg-white/5">
                      <Checkbox
                        checked={checkedFilters.includes(opt.value)}
                        onChange={() => handleToggleFilter(opt.value)}
                      />
                      <span className="text-sm text-gray-700 dark:text-gray-300">{opt.label}</span>
                    </label>
                  </li>
                ))}
              </ul>

              <div className="border-t border-gray-100 dark:border-gray-800 my-1"></div>

              <div className="px-3 py-2 text-xs font-semibold text-gray-500 uppercase">Hành động</div>
              <ul className="flex flex-col gap-1">
                {actionOptions.map((opt) => (
                  <li key={opt.value}>
                    <label className="flex items-center gap-3 px-3 py-2 rounded-lg cursor-pointer hover:bg-gray-100 dark:hover:bg-white/5">
                      <Checkbox
                        checked={checkedFilters.includes(opt.value)}
                        onChange={() => handleToggleFilter(opt.value)}
                      />
                      <span className="text-sm text-gray-700 dark:text-gray-300">{opt.label}</span>
                    </label>
                  </li>
                ))}
              </ul>

              {checkedFilters.length > 0 && (
                <div className="mt-2 pt-2 border-t border-gray-100 dark:border-gray-800 px-2">
                  <button
                    onClick={() => { setCurrentPage(1); setCheckedFilters([]); }}
                    className="w-full py-1.5 text-xs font-medium text-red-500 hover:bg-red-50 rounded dark:hover:bg-red-900/10"
                  >
                    Xóa bộ lọc
                  </button>
                </div>
              )}
            </Dropdown>
          </div>
        </div>
      </div>

      <div className="p-4 border-t border-gray-100 dark:border-gray-800 sm:p-6">
        <div className="space-y-6">
          <div className="overflow-hidden rounded-xl border border-gray-200 bg-white dark:border-white/[0.05] dark:bg-white/[0.03]">
            <div className="max-w-full overflow-x-auto h-fit overflow-y-auto custom-scrollbar">
              <Table>
                <TableHeader className="sticky top-0 z-10 border-b border-gray-100 bg-white dark:border-white/[0.05] dark:bg-gray-800">
                  <TableRow>
                    <TableCell isHeader className="w-[5%] px-5 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">#</TableCell>
                    <TableCell isHeader className="w-[30%] px-5 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Người thực hiện</TableCell>
                    <TableCell isHeader className="w-[15%] px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Hành động</TableCell>
                    <TableCell isHeader className="w-[15%] px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Tên đối tượng</TableCell>
                    <TableCell isHeader className="w-[25%] px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Thời gian</TableCell>
                    <TableCell isHeader className="w-[10%] px-5 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Chi tiết</TableCell>
                  </TableRow>
                </TableHeader>

                <TableBody className="divide-y divide-gray-100 dark:divide-white/[0.05]">
                  {isLoading ? (
                    <TableRow>
                      <TableCell colSpan={6} className="px-5 py-8 text-center text-gray-500">Đang tải dữ liệu...</TableCell>
                    </TableRow>
                  ) : actLogData.length === 0 ? (
                    <TableRow>
                      <TableCell colSpan={6} className="px-5 py-8 text-center text-gray-500">Không tìm thấy dữ liệu.</TableCell>
                    </TableRow>
                  ) : (
                    actLogData.map((log, index) => (
                      <TableRow key={log._id} className="hover:bg-gray-50 dark:hover:bg-white/[0.03] transition-colors duration-200">
                        <TableCell className="px-4 py-3 sm:px-3 text-center text-gray-500">
                          {(currentPage - 1) * itemsPerPage + index + 1}
                        </TableCell>

                        <TableCell className="px-4 py-3 sm:px-3 text-start">
                          <div className="flex flex-col">
                            <span className="font-medium text-gray-800 dark:text-white">{log.adminName}</span>
                            <span className="text-xs text-gray-400">{log.adminRole}</span>
                          </div>
                        </TableCell>

                        <TableCell className="px-4 py-3 text-center">
                          <Badge size="sm" color={
                            log.action === 'CREATE' ? "success" :
                            log.action === "UPDATE" ? "warning" :
                            log.action === "LOGIN" ? "brand" : "error"
                          }>
                            {log.action}
                          </Badge>
                        </TableCell>

                        <TableCell className="px-4 py-3 text-center">
                          <div className="flex flex-col items-center">
                            <span className="text-sm text-gray-700 dark:text-gray-300">
                              {log.targetName || "N/A"}
                            </span>
                            <span className="text-xs text-gray-400">
                              {log.targetCollection ? `(${log.targetCollection})` : ""}
                            </span>
                          </div>
                        </TableCell>

                        <TableCell className="px-4 py-3 text-gray-500 text-center text-theme-sm dark:text-gray-400">
                          {dayjs(log.createdAt).format('DD/MM/YYYY - HH:mm')}
                        </TableCell>

                        <TableCell className="px-3 py-3 text-center">
                          <ShowDetail id={log._id} onShow={handleView} />
                        </TableCell>
                      </TableRow>
                    ))
                  )}
                </TableBody>
              </Table>
            </div>

            <div className="flex items-center justify-between px-5 py-4 border-t border-gray-100 dark:border-white/[0.05]">
              <span className="text-sm text-gray-500 dark:text-gray-400">
                Trang {currentPage} / {totalPages} (Tổng {totalLogs} log)
              </span>
              <div className="flex items-center space-x-2">
                <button
                  onClick={() => goToPage(currentPage - 1)}
                  disabled={currentPage === 1}
                  className="p-2 rounded border border-gray-300 disabled:opacity-50 hover:bg-gray-50 dark:border-gray-700 dark:hover:bg-gray-800"
                >
                  <ChevronLeftIcon className="w-4 h-4" />
                </button>

                {Array.from({ length: totalPages }, (_, index) => index + 1)
                  .slice(Math.max(0, currentPage - 3), Math.min(totalPages, currentPage + 2))
                  .map(p => (
                    <button
                      key={p}
                      onClick={() => goToPage(p)}
                      className={`px-3 py-1 text-sm rounded border ${
                        currentPage === p
                          ? "bg-brand-600 text-white border-brand-600"
                          : "bg-white text-gray-700 border-gray-300 hover:bg-gray-50 dark:bg-gray-900 dark:border-gray-600 dark:text-gray-300 dark:hover:bg-gray-800"
                      }`}
                    >
                      {p}
                    </button>
                  ))}

                <button
                  onClick={() => goToPage(currentPage + 1)}
                  disabled={currentPage >= totalPages}
                  className="p-2 rounded border border-gray-300 disabled:opacity-50 hover:bg-gray-50 dark:border-gray-700 dark:hover:bg-gray-800"
                >
                  <ChevronLeftIcon className="w-4 h-4 rotate-180" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <Modal isOpen={modalIsOpen} onClose={closeModalAndReset} className="max-w-3xl m-4 mt-20">
        <div className="bg-white dark:bg-gray-900 rounded-2xl overflow-hidden flex flex-col max-h-[90vh]">
          <div className="px-6 py-5 border-b border-gray-100 dark:border-gray-800 bg-gray-50/50 dark:bg-white/[0.02] flex justify-between items-center">
            <div>
              <h4 className="text-xl font-bold text-gray-800 dark:text-white">Chi tiết hoạt động</h4>
              <p className="text-sm text-gray-500 mt-1">ID: {selectedLog?._id}</p>
            </div>
            <button onClick={closeModalAndReset} className="text-gray-400 hover:text-gray-600 dark:hover:text-gray-300">
              <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" /></svg>
            </button>
          </div>

          {selectedLog && (
            <div className="p-6 overflow-y-auto custom-scrollbar">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div className="bg-gray-50 dark:bg-gray-800/50 p-4 rounded-xl space-y-4">
                  <h5 className="font-semibold text-brand-600 dark:text-brand-400 mb-2 border-b border-gray-200 dark:border-gray-700 pb-2">Người thực hiện</h5>
                  <DetailRow label="Tên tài khoản" value={selectedLog.adminName} />
                  <DetailRow label="Vai trò" value={selectedLog.adminRole} />
                  <DetailRow label="Email" value={selectedLog.adminEmail} />
                  <DetailRow label="IP Address" value={selectedLog.ipAddress} />
                </div>

                <div className="bg-gray-50 dark:bg-gray-800/50 p-4 rounded-xl space-y-4">
                  <h5 className="font-semibold text-brand-600 dark:text-brand-400 mb-2 border-b border-gray-200 dark:border-gray-700 pb-2">Hành động & Đối tượng</h5>
                  <DetailRow label="Hành động" value={selectedLog.action} />
                  <DetailRow label="Collection" value={selectedLog.targetCollection} />
                  <DetailRow label="Tên đối tượng" value={selectedLog.targetName} />
                  <DetailRow label="ID Đối tượng" value={selectedLog.targetId} />
                </div>

                <div className="md:col-span-2 bg-white dark:bg-gray-800 border border-gray-100 dark:border-gray-700 p-4 rounded-xl space-y-4">
                  <DetailRow label="Mô tả chi tiết" value={selectedLog.description} />
                  <DetailRow label="User Agent" value={selectedLog.userAgent} />
                </div>
              </div>
            </div>
          )}

          <div className="px-6 py-4 border-t border-gray-100 dark:border-gray-800 bg-gray-50/50 dark:bg-white/[0.02] flex justify-end">
            <Button size="sm" variant="outline" onClick={closeModalAndReset}>Đóng</Button>
          </div>
        </div>
      </Modal>
    </div>
  );
}
