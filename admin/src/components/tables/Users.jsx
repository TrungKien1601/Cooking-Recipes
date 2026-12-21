import dayjs from "dayjs";
import { useAuth } from "../../hooks/AuthProvider";
import { useCallback, useEffect, useState } from "react";
import axios from "axios";
import { useModal } from "../../hooks/useModal";
import { Modal } from "../ui/modal";
import Button from "../ui/button/Button";
import Select from "../form/Select";
import { Dropdown } from "../ui/dropdown/Dropdown";
import Checkbox from "../form/input/Checkbox";
import ShowDetail from "./Action/ShowDetail";
import InfoBlock from "../ui/info/InfoBlock";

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

const BAN_PRESETS = [
  "Spam công thức hoặc nội dung rác nhiều lần",
  "Sử dụng ngôn từ hoặc hình ảnh vi phạm quy định",
  "Lạm dụng hệ thống / tạo tài khoản ảo",
];

export default function Users() {
  const { user } = useAuth();
  const isAdmin = user?.role?._id === 1;
  const { isOpen: modalIsOpen, openModal, closeModal } = useModal();

  const [userData, setUserData] = useState([]);
  const [isLoading, setIsLoading] = useState(false);

  // Server-side Filter, Search & Pagination
  const [searchTerm, setSearchTerm] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [isFilterOpen, setIsFilterOpen] = useState(false);
  const [checkedStatus, setCheckedStatus] = useState([]);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalUsers, setTotalUsers] = useState(0);
  const itemsPerPage = 15;

  // Modal Detail & Ban Modal
  const [selectedProfile, setSelectedProfile] = useState(null);
  const [aiTab, setAiTab] = useState("meals");
  const [banTarget, setBanTarget] = useState(null);
  const [banReason, setBanReason] = useState("");
  const [isBlocking, setIsBlocking] = useState(false);
  const [changingPlanId, setChangingPlanId] = useState(null);
  const todayKey = new Date().toISOString().slice(0, 10);

  const filterOptions = [
    { value: 'verified', label: 'Đã xác thực' },
    { value: 'unverified', label: 'Chưa xác thực' },
    { value: 'survey_done', label: 'Đã khảo sát' },
    { value: 'survey_pending', label: 'Chưa khảo sát' },
    { value: 'active', label: 'Đang hoạt động' },
    { value: 'blocked', label: 'Đã bị khóa' },
    { value: 'pro', label: 'Gói Pro' },
    { value: 'free', label: 'Gói Free' },
  ];

  const roleOptions = [
    { value: 2, label: "Moderator" },
    { value: 3, label: "User" },
  ];

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearch(searchTerm.trim());
      setCurrentPage(1);
    }, 300);
    return () => clearTimeout(timer);
  }, [searchTerm]);

  const apiLoadUsers = useCallback(async () => {
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    if (!token) return;
    try {
      setIsLoading(true);
      const res = await axios.get('/api/admin/user-profile', {
        headers: { 'x-access-token': token },
        params: {
          page: currentPage,
          limit: itemsPerPage,
          search: debouncedSearch,
          filters: checkedStatus.join(','),
        }
      });
      const result = res.data;
      if (!result.success) return alert(result.message);
      setUserData(result.userProfiles || []);
      setTotalPages(result.pagination?.totalPages || 1);
      setTotalUsers(result.pagination?.total ?? (result.userProfiles?.length || 0));
    } catch (err) {
      console.error("Lỗi lấy dữ liệu:", err);
    } finally {
      setIsLoading(false);
    }
  }, [currentPage, debouncedSearch, checkedStatus]);

  useEffect(() => {
    apiLoadUsers();
  }, [apiLoadUsers]);

  const goToPage = (page) => {
    if (page >= 1 && page <= totalPages) setCurrentPage(page);
  };

  const handleToggleStatus = (value) => {
    setCurrentPage(1);
    setCheckedStatus((prev) =>
      prev.includes(value) ? prev.filter(item => item !== value) : [...prev, value]
    );
  };

  const handleView = (_id) => {
    const userToView = userData.find(item => item._id === _id);
    if (userToView) {
      setSelectedProfile(userToView);
      setAiTab("meals");
      openModal();
    }
  };

  const closeModalAndReset = () => {
    setSelectedProfile(null);
    closeModal();
  };

  const apiChangeRole = async (profileId, role) => {
    if (!window.confirm('Bạn có chắc muốn đổi vai trò của người dùng này?')) return;
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    try {
      const res = await axios.put(
        '/api/admin/user-profile/change-role/' + profileId,
        { role: Number(role) },
        { headers: { "x-access-token": token } }
      );
      if (res.data.success) {
        apiLoadUsers();
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      console.error(err);
      alert(err.response?.data?.message || "Lỗi cập nhật role");
    }
  };

  const apiToggleBlock = async (profileId, isBlocked, reason = "") => {
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    setIsBlocking(true);
    try {
      const res = await axios.patch(
        `/api/admin/user-profile/toggle-block/${profileId}`,
        { isBlocked, reason },
        { headers: { "x-access-token": token } }
      );
      if (res.data.success) {
        setBanTarget(null);
        setBanReason("");
        apiLoadUsers();
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      alert(err.response?.data?.message || "Lỗi cập nhật trạng thái khóa");
    } finally {
      setIsBlocking(false);
    }
  };

  const apiChangePlan = async (profileId, nextPlan) => {
    const token = localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');
    setChangingPlanId(profileId);
    try {
      const res = await axios.patch(
        `/api/admin/user-profile/change-plan/${profileId}`,
        { plan: nextPlan },
        { headers: { "x-access-token": token } }
      );
      if (res.data.success) {
        if (selectedProfile?._id === profileId && res.data.profile) {
          setSelectedProfile(res.data.profile);
        }
        apiLoadUsers();
      } else {
        alert(res.data.message);
      }
    } catch (err) {
      alert(err.response?.data?.message || "Lỗi cập nhật gói AI");
    } finally {
      setChangingPlanId(null);
    }
  };

  const getRoleLabel = (roleVal) => {
    const option = roleOptions.find(opt => opt.value === roleVal);
    return option ? option.label : (roleVal === 1 ? "Admin" : "Unknown");
  };

  return (
    <div className="max-w-full overflow-hidden rounded-2xl border border-gray-200 bg-white px-4 pb-3 pt-4 dark:border-gray-800 dark:bg-white/[0.03] sm:px-6">
      <div className="flex flex-col gap-4 mb-4 sm:flex-row sm:items-center sm:justify-between">
        <h3 className="text-lg font-semibold text-gray-800 dark:text-white/90 shrink-0">
          Quản lý người dùng ({totalUsers})
        </h3>

        <div className="relative sm:flex-1 sm:max-w-md sm:mx-auto w-full">
          <span className="absolute -translate-y-1/2 pointer-events-none left-4 top-1/2">
            <svg className="fill-gray-500 dark:fill-gray-400" width="20" height="20" viewBox="0 0 20 20" fill="none">
              <path fillRule="evenodd" clipRule="evenodd" d="M3.04175 9.37363C3.04175 5.87693 5.87711 3.04199 9.37508 3.04199C12.8731 3.04199 15.7084 5.87693 15.7084 9.37363C15.7084 12.8703 12.8731 15.7053 9.37508 15.7053C5.87711 15.7053 3.04175 12.8703 3.04175 9.37363ZM9.37508 1.54199C5.04902 1.54199 1.54175 5.04817 1.54175 9.37363C1.54175 13.6991 5.04902 17.2053 9.37508 17.2053C11.2674 17.2053 13.003 16.5344 14.357 15.4176L17.177 18.238C17.4699 18.5309 17.9448 18.5309 18.2377 18.238C18.5306 17.9451 18.5306 17.4703 18.2377 17.1774L15.418 14.3573C16.5365 13.0033 17.2084 11.2669 17.2084 9.37363C17.2084 5.04817 13.7011 1.54199 9.37508 1.54199Z" fill="" />
            </svg>
          </span>
          <input
            type="text"
            placeholder="Tìm kiếm username, email..."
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
                checkedStatus.length > 0
                  ? "border-brand-500 text-brand-500 bg-brand-50 dark:bg-brand-500/10"
                  : "border-gray-300 text-gray-700 bg-white dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400"
              }`}
            >
              Lọc {checkedStatus.length > 0 && <span className="flex items-center justify-center w-5 h-5 ml-1 text-xs text-white rounded-full bg-brand-500">{checkedStatus.length}</span>}
            </button>

            <Dropdown
              isOpen={isFilterOpen}
              onClose={() => setIsFilterOpen(false)}
              className="absolute right-0 z-50 mt-2 w-56 flex flex-col rounded-xl border border-gray-200 bg-white p-2 shadow-theme-lg dark:border-gray-800 dark:bg-gray-900"
            >
              <div className="px-3 py-1.5 text-xs font-semibold text-gray-500 uppercase">Xác thực & Tài khoản</div>
              <ul className="flex flex-col gap-1 mb-2">
                {filterOptions.map((opt) => (
                  <li key={opt.value}>
                    <label className="flex items-center gap-3 px-3 py-1.5 rounded-lg cursor-pointer hover:bg-gray-100 dark:hover:bg-white/5">
                      <Checkbox
                        checked={checkedStatus.includes(opt.value)}
                        onChange={() => handleToggleStatus(opt.value)}
                      />
                      <span className="text-sm text-gray-700 dark:text-gray-300">{opt.label}</span>
                    </label>
                  </li>
                ))}
              </ul>

              {checkedStatus.length > 0 && (
                <div className="mt-1 pt-2 border-t border-gray-100 dark:border-gray-800 px-2">
                  <button
                    onClick={() => { setCurrentPage(1); setCheckedStatus([]); }}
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
        <div className="overflow-hidden rounded-xl border border-gray-200 bg-white dark:border-white/[0.05] dark:bg-white/[0.03]">
          <div className="max-w-full overflow-x-auto h-fit overflow-y-auto custom-scrollbar">
            <Table>
              <TableHeader className="sticky top-0 z-10 border-b border-gray-100 bg-white dark:border-white/[0.05] dark:bg-gray-800">
                <TableRow>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Người dùng</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-start text-theme-sm dark:text-gray-400">Vai trò</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Tài khoản</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Gói AI</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Khảo sát</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-center text-theme-sm dark:text-gray-400">Ngày cập nhật</TableCell>
                  <TableCell isHeader className="px-5 py-3 font-medium text-gray-500 text-end text-theme-sm dark:text-gray-400">Thao tác</TableCell>
                </TableRow>
              </TableHeader>
              <TableBody className="divide-y divide-gray-100 dark:divide-white/[0.05]">
                {isLoading ? (
                  <TableRow><TableCell colSpan={7} className="text-center py-8">Đang tải...</TableCell></TableRow>
                ) : userData.length === 0 ? (
                  <TableRow><TableCell colSpan={7} className="text-center py-8">Không tìm thấy người dùng phù hợp.</TableCell></TableRow>
                ) : (
                  userData.map((profile) => {
                    const isSelf = String(profile.user?._id) === String(user?._id);
                    const isTargetAdmin = profile.user?.role === 1;
                    const isBlocked = Boolean(profile.user?.isBlocked);
                    const isPro = profile.user?.plan === 'pro';
                    const usedToday = profile.user?.aiUsageDate === todayKey ? (profile.user?.aiUsageCount || 0) : 0;

                    return (
                      <TableRow key={profile._id} className="hover:bg-gray-50 dark:hover:bg-white/[0.03]">
                        <TableCell className="px-5 py-4">
                          <div className="flex items-center gap-3">
                            <img
                              src={profile.user?.image ? (profile.user.image.startsWith('http') || profile.user.image.startsWith('/') ? profile.user.image : `/${profile.user.image}`) : '/uploads/default.png'}
                              alt=""
                              className="w-10 h-10 rounded-full object-cover bg-gray-100"
                              onError={(e) => { e.target.onerror = null; e.target.style.display = 'none'; }}
                            />
                            <div>
                              <div className="font-medium text-gray-800 dark:text-white">{profile.user?.username || "Unknown"}</div>
                              <div className="text-xs text-gray-500">{profile.user?.email || ""}</div>
                            </div>
                          </div>
                        </TableCell>
                        <TableCell className="px-5 py-3">
                          {isAdmin && !isTargetAdmin && !isSelf ? (
                            <Select
                              options={roleOptions}
                              defaultValue={profile.user?.role}
                              onChange={(val) => apiChangeRole(profile._id, val)}
                              className="!py-1 !text-sm w-32"
                            />
                          ) : (
                            <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium border ${
                              profile.user?.role === 1 ? "bg-purple-50 text-purple-700 border-purple-200" :
                              profile.user?.role === 2 ? "bg-blue-50 text-blue-700 border-blue-200" :
                              "bg-gray-50 text-gray-700 border-gray-200"
                            }`}>
                              {getRoleLabel(profile.user?.role)}
                            </span>
                          )}
                        </TableCell>
                        <TableCell className="px-5 py-3 text-center">
                          <div className="flex flex-col items-center gap-1">
                            <Badge size="sm" color={isBlocked ? "error" : profile.user?.isVerified ? "success" : "warning"}>
                              {isBlocked ? "Đã bị khóa" : profile.user?.isVerified ? "Đã xác thực" : "Chưa xác thực"}
                            </Badge>
                            {isBlocked && profile.user?.blockedReason && (
                              <span className="text-[11px] text-red-500 max-w-[140px] truncate" title={profile.user.blockedReason}>
                                {profile.user.blockedReason}
                              </span>
                            )}
                          </div>
                        </TableCell>
                        <TableCell className="px-5 py-3 text-center">
                          <div className="flex flex-col items-center gap-1.5">
                            <Badge size="sm" color={isPro ? "primary" : "light"}>
                              {isPro ? "PRO • Không giới hạn" : `Free • ${usedToday}/5 AI`}
                            </Badge>
                            {isAdmin && !isTargetAdmin && (
                              <button
                                type="button"
                                disabled={changingPlanId === profile._id}
                                onClick={() => apiChangePlan(profile._id, isPro ? 'free' : 'pro')}
                                className={`px-2 py-0.5 text-[11px] font-medium rounded border transition ${
                                  isPro
                                    ? "bg-gray-50 text-gray-600 border-gray-200 hover:bg-gray-100 dark:bg-gray-800 dark:text-gray-300 dark:border-gray-700"
                                    : "bg-amber-50 text-amber-700 border-amber-200 hover:bg-amber-100 dark:bg-amber-500/10 dark:text-amber-300 dark:border-amber-500/30"
                                }`}
                              >
                                {changingPlanId === profile._id ? "Đang lưu..." : (isPro ? "Về Free" : "Lên Pro")}
                              </button>
                            )}
                          </div>
                        </TableCell>
                        <TableCell className="px-5 py-3 text-center">
                          <Badge size="sm" color={profile.user?.isSurveyDone ? "success" : "warning"}>
                            {profile.user?.isSurveyDone ? "Đã hoàn thành" : "Chưa thực hiện"}
                          </Badge>
                        </TableCell>
                        <TableCell className="px-5 py-3 text-center text-sm text-gray-500">
                          {profile.user?.updatedAt ? dayjs(profile.user.updatedAt).format('DD/MM/YYYY') : '--'}
                        </TableCell>
                        <TableCell className="px-5 py-3 text-end">
                          <div className="inline-flex items-center gap-2 justify-end">
                            <ShowDetail id={profile._id} onShow={handleView} />
                            {isAdmin && !isTargetAdmin && !isSelf && (
                              isBlocked ? (
                                <button
                                  type="button"
                                  disabled={isBlocking}
                                  onClick={() => {
                                    if (window.confirm(`Mở khóa cho tài khoản ${profile.user?.username}?`)) {
                                      apiToggleBlock(profile._id, false);
                                    }
                                  }}
                                  className="px-2.5 py-1 text-xs font-medium rounded-lg bg-green-50 text-green-700 hover:bg-green-100 border border-green-200"
                                >
                                  Mở khóa
                                </button>
                              ) : (
                                <button
                                  type="button"
                                  disabled={isBlocking}
                                  onClick={() => {
                                    setBanTarget(profile);
                                    setBanReason("");
                                  }}
                                  className="px-2.5 py-1 text-xs font-medium rounded-lg bg-red-50 text-red-600 hover:bg-red-100 border border-red-200"
                                >
                                  Khóa
                                </button>
                              )
                            )}
                          </div>
                        </TableCell>
                      </TableRow>
                    );
                  })
                )}
              </TableBody>
            </Table>
          </div>

          <div className="flex items-center justify-between px-5 py-4 border-t border-gray-100 dark:border-white/[0.05]">
            <span className="text-sm text-gray-500">
              Trang {currentPage} / {totalPages} (Tổng {totalUsers} tài khoản)
            </span>
            <div className="flex gap-2">
              <button
                onClick={() => goToPage(currentPage - 1)}
                disabled={currentPage === 1}
                className="p-2 rounded border border-gray-300 disabled:opacity-50 hover:bg-gray-50 dark:border-gray-700 dark:hover:bg-gray-800"
              >
                <ChevronLeftIcon className="w-4 h-4" />
              </button>
              {Array.from({ length: totalPages }, (_, i) => i + 1).slice(
                Math.max(0, currentPage - 3),
                Math.min(totalPages, currentPage + 2)
              ).map(p => (
                <button
                  key={p}
                  onClick={() => goToPage(p)}
                  className={`px-3 py-1 text-sm rounded border ${currentPage === p ? 'bg-brand-600 text-white border-brand-600' : 'border-gray-300 hover:bg-gray-50 dark:border-gray-700 dark:hover:bg-gray-800 dark:text-gray-300'}`}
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

      {/* MODAL CHI TIẾT */}
      <Modal isOpen={modalIsOpen} onClose={closeModalAndReset} className="max-w-5xl m-4 h-[90vh]">
        {selectedProfile && (
          <div className="flex flex-col h-full bg-white dark:bg-gray-900 overflow-hidden rounded-2xl">
            <div className="px-6 py-5 border-b border-gray-100 dark:border-gray-800 flex items-center justify-between bg-gray-50/50 dark:bg-white/[0.02]">
              <div className="flex items-center gap-4">
                <div className="w-16 h-16 rounded-full border-2 border-white shadow-sm overflow-hidden bg-gray-200">
                  <img src={selectedProfile.user?.image ? (selectedProfile.user.image.startsWith('http') || selectedProfile.user.image.startsWith('/') ? selectedProfile.user.image : `/${selectedProfile.user.image}`) : '/uploads/default.png'} className="w-full h-full object-cover" alt="avatar" onError={(e) => { e.target.onerror = null; e.target.style.display = 'none'; }} />
                </div>
                <div>
                  <h4 className="text-xl font-bold text-gray-800 dark:text-white">{selectedProfile.user?.username}</h4>
                  <div className="flex items-center gap-2 mt-1">
                    <span className="text-sm text-gray-500">{selectedProfile.user?.email}</span>
                    <span className="text-gray-300">•</span>
                    <Badge size="sm" color={selectedProfile.user?.isBlocked ? "error" : selectedProfile.user?.isVerified ? "success" : "warning"}>
                      {selectedProfile.user?.isBlocked ? "Đã bị khóa" : selectedProfile.user?.isVerified ? "Verified" : "Unverified"}
                    </Badge>
                    <Badge size="sm" color={selectedProfile.user?.plan === 'pro' ? "primary" : "light"}>
                      {selectedProfile.user?.plan === 'pro'
                        ? "PRO • Không giới hạn AI"
                        : `Free • ${selectedProfile.user?.aiUsageDate === todayKey ? (selectedProfile.user?.aiUsageCount || 0) : 0}/5 AI hôm nay`}
                    </Badge>
                  </div>
                </div>
              </div>
            </div>

            <div className="flex-1 overflow-y-auto custom-scrollbar p-6 bg-gray-50/30 dark:bg-gray-900">
              <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 h-full">
                <div className="lg:col-span-1 flex flex-col gap-6">
                  <div className="bg-white dark:bg-gray-800 p-5 rounded-xl border border-gray-200 dark:border-gray-700 shadow-sm">
                    <h5 className="font-semibold text-gray-800 dark:text-white mb-4">Thông tin vật lý</h5>
                    <div className="grid grid-cols-2 gap-y-4 gap-x-2">
                      <InfoBlock label="Giới tính" value={selectedProfile.gender} />
                      <InfoBlock label="Tuổi" value={selectedProfile.age} />
                      <InfoBlock label="Chiều cao" value={`${selectedProfile.height?.value || 0} ${selectedProfile.height?.unit || 'cm'}`} />
                      <InfoBlock label="Cân nặng" value={`${selectedProfile.weight?.value || 0} ${selectedProfile.weight?.unit || 'kg'}`} />
                      <InfoBlock label="Cân nặng mục tiêu" value={selectedProfile.targetWeight} />
                      <InfoBlock label="SĐT" value={selectedProfile.user?.phone} />
                    </div>
                  </div>
                  <div className="bg-white dark:bg-gray-800 p-5 rounded-xl border border-gray-200 dark:border-gray-700 shadow-sm flex-1">
                    <h5 className="font-semibold text-gray-800 dark:text-white mb-4">Mục tiêu</h5>
                    <div className="p-4 bg-brand-50 dark:bg-brand-900/20 rounded-lg border border-brand-100 dark:border-brand-800">
                      <p className="text-brand-800 dark:text-brand-300 font-medium">
                        {selectedProfile.goal || "Chưa thiết lập mục tiêu"}
                      </p>
                    </div>
                    {selectedProfile.user?.isBlocked && selectedProfile.user?.blockedReason && (
                      <div className="mt-4 p-3 bg-red-50 border border-red-200 rounded-lg text-xs text-red-700">
                        <span className="font-bold">Lý do khóa tài khoản:</span> {selectedProfile.user.blockedReason}
                      </div>
                    )}
                  </div>
                </div>

                <div className="lg:col-span-1">
                  <div className="bg-white dark:bg-gray-800 p-5 rounded-xl border border-gray-200 dark:border-gray-700 shadow-sm h-full">
                    <h5 className="font-semibold text-gray-800 dark:text-white mb-4">Hồ sơ sức khỏe</h5>
                    <div className="space-y-6">
                      <InfoBlock label="Tình trạng sức khỏe" isTag tags={selectedProfile.healthConditions} tagColor="red" />
                      <InfoBlock label="Dị ứng / Cần tránh" isTag tags={selectedProfile.exclusions} tagColor="orange" />
                      <InfoBlock label="Thói quen sinh hoạt" isTag tags={selectedProfile.habits} tagColor="brand" />
                      <InfoBlock label="Phương pháp ăn kiêng" isTag tags={selectedProfile.diets} tagColor="brand" />
                      <InfoBlock label="Ẩm thực yêu thích" isTag tags={selectedProfile.preferredCuisines} tagColor="brand" />
                    </div>
                  </div>
                </div>

                <div className="lg:col-span-1">
                  <div className="bg-white dark:bg-gray-800 p-1 rounded-xl border border-gray-200 dark:border-gray-700 shadow-sm h-full flex flex-col overflow-hidden">
                    <div className="p-4 bg-brand-50 dark:bg-brand-900/10 border-b border-brand-100 dark:border-brand-800/30">
                      <div className="flex items-center gap-2 mb-3 text-brand-700 dark:text-brand-400 font-semibold">
                        AI Phân tích
                      </div>
                      <div className="flex p-1 bg-white/60 dark:bg-gray-700/50 rounded-lg">
                        <button onClick={() => setAiTab("meals")} className={`flex-1 py-1.5 text-xs font-medium rounded-md transition-all ${aiTab === 'meals' ? 'bg-white text-brand-600 shadow-sm dark:bg-gray-600 dark:text-white' : 'text-gray-500'}`}>Đề xuất</button>
                        <button onClick={() => setAiTab("avoid")} className={`flex-1 py-1.5 text-xs font-medium rounded-md transition-all ${aiTab === 'avoid' ? 'bg-white text-orange-600 shadow-sm dark:bg-gray-600 dark:text-white' : 'text-gray-500'}`}>Cần tránh</button>
                        <button onClick={() => setAiTab("advice")} className={`flex-1 py-1.5 text-xs font-medium rounded-md transition-all ${aiTab === 'advice' ? 'bg-white text-blue-600 shadow-sm dark:bg-gray-600 dark:text-white' : 'text-gray-500'}`}>Lời khuyên</button>
                      </div>
                    </div>

                    <div className="p-5 overflow-y-auto flex-1 custom-scrollbar min-h-[300px] max-h-[500px]">
                      {aiTab === 'meals' && (
                        <div className="space-y-3">
                          {selectedProfile.ai_meal_suggestions?.length > 0 ? selectedProfile.ai_meal_suggestions.map((meal, idx) => (
                            <div key={idx} className="flex gap-3 p-3 bg-brand-50/50 dark:bg-brand-900/10 rounded-lg border border-brand-100 dark:border-brand-800/30">
                              <div className="w-8 h-8 rounded-full bg-brand-100 text-brand-600 flex items-center justify-center shrink-0 text-xs font-bold">{idx + 1}</div>
                              <p className="text-sm font-medium text-gray-800 dark:text-gray-200">{meal.name || meal}</p>
                            </div>
                          )) : <div className="text-center py-10 text-gray-400 text-sm">Chưa có đề xuất</div>}
                        </div>
                      )}

                      {aiTab === 'avoid' && (
                        <div className="flex flex-wrap gap-2">
                          {selectedProfile.ai_foods_to_avoid?.length > 0 ? selectedProfile.ai_foods_to_avoid.map((f, i) => (
                            <span key={i} className="px-3 py-1.5 bg-orange-50 border border-orange-100 text-sm text-orange-700 rounded-lg">{f}</span>
                          )) : <div className="text-center w-full py-10 text-gray-400 text-sm">Không có cảnh báo</div>}
                        </div>
                      )}

                      {aiTab === 'advice' && (
                        <ul className="space-y-4">
                          {selectedProfile.ai_recommendations?.length > 0 ? selectedProfile.ai_recommendations.map((rec, i) => (
                            <li key={i} className="flex gap-3 text-sm text-gray-600 dark:text-gray-300">
                              <span className="mt-1.5 w-1.5 h-1.5 rounded-full bg-blue-400 shrink-0"></span>
                              <span className="leading-relaxed">{rec}</span>
                            </li>
                          )) : <div className="text-center py-10 text-gray-400 text-sm">Chưa có lời khuyên</div>}
                        </ul>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="px-6 py-4 border-t border-gray-100 dark:border-gray-800 flex justify-end gap-3 bg-white dark:bg-gray-900">
              <Button size="sm" variant="outline" onClick={closeModalAndReset}>Đóng</Button>
            </div>
          </div>
        )}
      </Modal>

      {/* MODAL KHÓA TÀI KHOẢN */}
      <Modal isOpen={Boolean(banTarget)} onClose={() => setBanTarget(null)} className="max-w-md m-4">
        <div className="p-6 bg-white dark:bg-gray-900 rounded-2xl">
          <h4 className="text-lg font-bold text-gray-800 dark:text-white mb-1">
            Khóa tài khoản người dùng
          </h4>
          <p className="text-xs text-gray-500 mb-4">
            Tài khoản: <span className="font-semibold text-gray-700 dark:text-gray-300">{banTarget?.user?.username} ({banTarget?.user?.email})</span>
          </p>

          <div className="flex flex-wrap gap-1.5 mb-3">
            {BAN_PRESETS.map((preset) => (
              <button
                key={preset}
                type="button"
                onClick={() => setBanReason(preset)}
                className="text-left text-xs px-2.5 py-1 rounded-full border border-gray-200 dark:border-gray-700 hover:bg-gray-100 dark:hover:bg-gray-800 text-gray-600 dark:text-gray-300"
              >
                + {preset}
              </button>
            ))}
          </div>

          <textarea
            rows={3}
            value={banReason}
            onChange={(e) => setBanReason(e.target.value)}
            placeholder="Nhập lý do khóa tài khoản..."
            className="w-full p-2.5 text-sm border rounded-xl bg-transparent dark:border-gray-700 dark:text-white outline-none focus:border-brand-500"
          />

          <div className="flex justify-end gap-2 mt-4">
            <Button size="sm" variant="outline" onClick={() => setBanTarget(null)}>
              Hủy
            </Button>
            <Button
              size="sm"
              className="bg-red-600 hover:bg-red-700 text-white"
              disabled={!banReason.trim() || isBlocking}
              onClick={() => apiToggleBlock(banTarget._id, true, banReason)}
            >
              {isBlocking ? "Đang xử lý..." : "Xác nhận khóa"}
            </Button>
          </div>
        </div>
      </Modal>
    </div>
  );
}
