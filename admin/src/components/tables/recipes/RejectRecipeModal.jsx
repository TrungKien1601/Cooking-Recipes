import { Modal } from "../../ui/modal";
import Button from "../../ui/button/Button";

export default function RejectRecipeModal({
  rejectTarget,
  onClose,
  rejectReason,
  setRejectReason,
  rejectPresets,
  moderatingId,
  onConfirmReject,
  lang,
}) {
  return (
    <Modal isOpen={Boolean(rejectTarget)} onClose={onClose} className="max-w-md m-4">
      <div className="p-6 bg-white dark:bg-gray-900 rounded-2xl">
        <h4 className="text-lg font-bold text-gray-800 dark:text-white mb-1">
          {lang === "en" ? "Reject Recipe" : "Từ chối công thức"}
        </h4>
        <p className="text-xs text-gray-500 mb-4">
          {lang === "en" ? "Recipe:" : "Món:"}{" "}
          <span className="font-semibold text-gray-700 dark:text-gray-300">{rejectTarget?.name}</span>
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
          placeholder={
            lang === "en"
              ? "Enter rejection reason to notify the author..."
              : "Nhập lý do từ chối để thông báo cho người dùng..."
          }
          className="w-full p-2.5 text-sm border rounded-xl bg-transparent dark:border-gray-700 dark:text-white outline-none focus:border-brand-500"
        />

        <div className="flex justify-end gap-2 mt-4">
          <Button size="sm" variant="outline" onClick={onClose}>
            {lang === "en" ? "Cancel" : "Hủy"}
          </Button>
          <Button
            size="sm"
            className="bg-red-600 hover:bg-red-700 text-white"
            disabled={!rejectReason.trim() || moderatingId === rejectTarget?._id}
            onClick={() => onConfirmReject(rejectTarget._id, "Từ chối", rejectReason)}
          >
            {moderatingId === rejectTarget?._id
              ? lang === "en" ? "Processing..." : "Đang xử lý..."
              : lang === "en" ? "Confirm Rejection" : "Xác nhận từ chối"}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
