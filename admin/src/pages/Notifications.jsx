import { useCallback, useEffect, useState } from "react";
import axios from "axios";
import dayjs from "dayjs";
import { useNavigate } from "react-router";
import PageMeta from "../components/common/PageMeta";
import PageBreadcrumb from "../components/common/PageBreadCrumb";
import Badge from "../components/ui/badge/Badge";
import Button from "../components/ui/button/Button";

export default function Notifications() {
  const [notifications, setNotifications] = useState([]);
  const [unreadCount, setUnreadCount] = useState(0);
  const [filter, setFilter] = useState("all"); // all | unread
  const [isLoading, setIsLoading] = useState(true);
  const navigate = useNavigate();

  const getToken = () => localStorage.getItem('admin_token') || sessionStorage.getItem('admin_token');

  const fetchNotifications = useCallback(async () => {
    const token = getToken();
    if (!token) return;
    try {
      setIsLoading(true);
      const res = await axios.get('/api/admin/notification?limit=50', {
        headers: { "x-access-token": token }
      });
      if (res.data.success) {
        setNotifications(res.data.notifications || []);
        setUnreadCount(res.data.unreadCount || 0);
      }
    } catch (err) {
      console.error("Lỗi tải thông báo:", err);
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchNotifications();
  }, [fetchNotifications]);

  const handleMarkAllRead = async () => {
    const token = getToken();
    try {
      await axios.put('/api/admin/notification/read', {}, {
        headers: { "x-access-token": token }
      });
      setUnreadCount(0);
      setNotifications(prev => prev.map(n => ({ ...n, isRead: true })));
    } catch (err) {
      console.error(err);
    }
  };

  const handleClickItem = async (noti) => {
    if (!noti.isRead) {
      const token = getToken();
      await axios.put(`/api/admin/notification/${noti._id}/read`, {}, {
        headers: { "x-access-token": token }
      }).catch(() => {});
      setUnreadCount(prev => Math.max(0, prev - 1));
      setNotifications(prev => prev.map(n => n._id === noti._id ? { ...n, isRead: true } : n));
    }

    if (noti.type === 'RECIPE_NEW') navigate('/admin/recipe-tables');
    else if (noti.type === 'USER_NEW') navigate('/admin/user-tables');
  };

  const visibleList = filter === "unread" ? notifications.filter(n => !n.isRead) : notifications;

  return (
    <>
      <PageMeta title="Thông báo hệ thống" description="Danh sách thông báo quản trị" />
      <PageBreadcrumb pageTitle="Thông báo" />

      <div className="rounded-2xl border border-gray-200 bg-white p-5 shadow-theme-xs dark:border-gray-800 dark:bg-white/[0.03] sm:p-6">
        <div className="flex flex-col gap-3 pb-4 mb-4 border-b border-gray-100 dark:border-gray-800 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setFilter("all")}
              className={`cursor-pointer px-3.5 py-1.5 rounded-full text-sm font-semibold transition-colors ${
                filter === "all"
                  ? "bg-brand-500 text-white shadow-xs"
                  : "bg-gray-100 text-gray-700 hover:bg-gray-200 dark:bg-gray-800 dark:text-gray-300 dark:hover:bg-gray-700"
              }`}
            >
              Tất cả ({notifications.length})
            </button>
            <button
              type="button"
              onClick={() => setFilter("unread")}
              className={`px-3 py-1.5 rounded-lg text-sm font-medium transition ${
                filter === "unread"
                  ? "bg-brand-500 text-white"
                  : "bg-gray-100 text-gray-600 dark:bg-gray-800 dark:text-gray-300"
              }`}
            >
              Chưa đọc ({unreadCount})
            </button>
          </div>

          {unreadCount > 0 && (
            <Button size="sm" variant="outline" onClick={handleMarkAllRead}>
              Đánh dấu tất cả đã đọc
            </Button>
          )}
        </div>

        {isLoading ? (
          <div className="py-10 text-center text-gray-500 text-sm">Đang tải thông báo...</div>
        ) : visibleList.length === 0 ? (
          <div className="py-10 text-center text-gray-500 text-sm">Không có thông báo nào.</div>
        ) : (
          <div className="divide-y divide-gray-100 dark:divide-gray-800">
            {visibleList.map((noti) => (
              <div
                key={noti._id}
                onClick={() => handleClickItem(noti)}
                className={`flex items-start gap-4 p-4 rounded-xl cursor-pointer transition hover:bg-gray-50 dark:hover:bg-white/[0.03] ${
                  !noti.isRead ? "bg-orange-50/40 dark:bg-white/[0.02]" : ""
                }`}
              >
                <div className={`w-10 h-10 rounded-full flex items-center justify-center text-white font-bold text-sm shrink-0 ${
                  noti.type === "RECIPE_NEW" ? "bg-blue-500" : "bg-green-500"
                }`}>
                  {noti.type === "RECIPE_NEW" ? "R" : "U"}
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2 mb-1">
                    <Badge size="sm" color={noti.type === "RECIPE_NEW" ? "info" : "success"}>
                      {noti.type === "RECIPE_NEW" ? "Công thức mới" : "Người dùng mới"}
                    </Badge>
                    {!noti.isRead && (
                      <span className="w-2 h-2 rounded-full bg-orange-500" />
                    )}
                    <span className="ml-auto text-xs text-gray-400">
                      {dayjs(noti.createdAt).format("HH:mm - DD/MM/YYYY")}
                    </span>
                  </div>
                  <p className="text-sm text-gray-800 dark:text-white/90">{noti.message}</p>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </>
  );
}
