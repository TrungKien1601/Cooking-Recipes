import { Modal } from "../../ui/modal";
import Input from "../../form/input/InputField";
import Label from "../../form/Label";
import Button from "../../ui/button/Button";
import Select from "../../form/Select";
import { TrashBinIcon } from "../../../icons";
import { translateStatus } from "../../../i18n/translations";

export default function RecipeFormModal({
  isOpen,
  onClose,
  formData,
  setFormData,
  handleInputChange,
  handleFileChange,
  handleTagToggle,
  addToArray,
  updateArrayItem,
  removeFromArray,
  handleSubmit,
  masterIngredients,
  difficultyOptions,
  tagCategoriesList,
  categorizedTags,
  lang,
}) {
  return (
    <Modal isOpen={isOpen} onClose={onClose} className="max-w-[1000px] m-4 max-h-[90vh]">
      <div className="no-scrollbar relative w-full overflow-y-auto rounded-3xl bg-white p-4 dark:bg-gray-900 lg:p-11">
        <div className="flex flex-col sm:flex-row justify-between items-start px-2 pr-14 mb-6 gap-4">
          <div>
            <h4 className="mb-2 text-2xl font-semibold text-gray-800 dark:text-white/90">
              {formData.id
                ? lang === "en" ? "Update Recipe" : "Cập nhật món ăn"
                : lang === "en" ? "Add New Recipe" : "Thêm món ăn mới"}
            </h4>
            <p className="text-sm text-gray-500 dark:text-gray-400">
              {lang === "en" ? "Recipe details and nutrition" : "Thông tin chi tiết công thức"}
            </p>
          </div>

          <div className="flex flex-col sm:items-end z-20">
            <div className="relative">
              <select
                className={`appearance-none pl-4 pr-10 py-2.5 rounded-xl font-bold border-2 outline-none cursor-pointer shadow-sm transition-all ${
                  formData.status === "Đã duyệt"
                    ? "bg-green-50 border-green-500 text-green-700"
                    : formData.status === "Chờ duyệt"
                    ? "bg-yellow-50 border-yellow-500 text-yellow-700"
                    : "bg-red-50 border-red-500 text-red-700"
                }`}
                value={formData.status}
                onChange={(e) => handleInputChange("status", e.target.value)}
              >
                <option value="Chờ duyệt" className="bg-white text-gray-800 font-medium">
                  {translateStatus("Chờ duyệt", lang)}
                </option>
                <option value="Đã duyệt" className="bg-white text-gray-800 font-medium">
                  {translateStatus("Đã duyệt", lang)}
                </option>
                <option value="Từ chối" className="bg-white text-gray-800 font-medium">
                  {translateStatus("Từ chối", lang)}
                </option>
              </select>
            </div>
          </div>
        </div>

        <form id="recipe-form" onSubmit={handleSubmit} className="flex flex-col">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
            {/* Cột trái */}
            <div className="lg:col-span-5 space-y-5">
              <h4 className="font-semibold text-gray-800 dark:text-white text-sm border-b pb-2 mb-2">
                {lang === "en" ? "General Information" : "Thông tin chung"}
              </h4>
              <div>
                <Label className="text-sm">
                  {lang === "en" ? "Recipe Name" : "Tên món ăn"} <span className="text-red-500">*</span>
                </Label>
                <Input
                  value={formData.name}
                  onChange={(e) => handleInputChange("name", e.target.value)}
                  placeholder={lang === "en" ? "e.g., Grilled Chicken Salad" : "VD: Phở bò truyền thống"}
                  className="h-10"
                />
              </div>
              <div>
                <Label className="text-sm">{lang === "en" ? "Short Description" : "Mô tả ngắn"}</Label>
                <textarea
                  className="w-full p-2 border rounded-lg text-sm bg-transparent dark:border-gray-700 focus:border-brand-500 outline-none"
                  rows={3}
                  value={formData.description}
                  onChange={(e) => handleInputChange("description", e.target.value)}
                  placeholder={lang === "en" ? "Brief overview of the dish..." : "Giới thiệu sơ lược về món ăn..."}
                />
              </div>

              <div className="flex gap-3">
                <div className="flex-1 flex items-center gap-2 bg-gray-50 dark:bg-gray-800/[0.5] p-2 rounded-lg border border-gray-100 dark:border-gray-800">
                  <Label className="mb-0 text-xs text-gray-500 whitespace-nowrap">
                    {lang === "en" ? "Time (min)" : "Thời gian (phút)"}
                  </Label>
                  <Input
                    type="number"
                    min="0"
                    className="h-8 text-sm bg-white dark:bg-gray-900 text-center font-medium"
                    value={formData.cookTimeMinutes}
                    onChange={(e) => handleInputChange("cookTimeMinutes", e.target.value)}
                  />
                </div>
                <div className="flex-1 flex items-center gap-2 bg-gray-50 dark:bg-gray-800/[0.5] p-2 rounded-lg border border-gray-100 dark:border-gray-800">
                  <Label className="mb-0 text-xs text-gray-500 whitespace-nowrap">
                    {lang === "en" ? "Servings" : "Khẩu phần"}
                  </Label>
                  <Input
                    type="number"
                    min="1"
                    className="h-8 text-sm bg-white dark:bg-gray-900 text-center font-medium"
                    value={formData.servings}
                    onChange={(e) => handleInputChange("servings", e.target.value)}
                  />
                </div>
              </div>

              <div>
                <Label className="text-sm">{lang === "en" ? "Difficulty" : "Độ khó"}</Label>
                <Select
                  options={difficultyOptions}
                  defaultValue={formData.difficulty}
                  onChange={(val) => handleInputChange("difficulty", val)}
                  className="h-fit text-sm w-1/2"
                />
              </div>
            </div>

            {/* Cột phải */}
            <div className="lg:col-span-7 space-y-5 lg:border-l lg:pl-6 dark:border-gray-800">
              <div>
                <h4 className="font-semibold text-gray-800 dark:text-white text-sm mb-2 flex items-center gap-2">
                  {lang === "en" ? "Nutrition" : "Dinh dưỡng"}{" "}
                  <span className="text-xs font-normal text-gray-500">
                    ({lang === "en" ? "per serving" : "trên khẩu phần"})
                  </span>
                </h4>
                <div className="grid grid-cols-4 gap-2 bg-brand-50/50 dark:bg-gray-800/30 p-3 rounded-xl border border-brand-100/50 dark:border-gray-700">
                  {[
                    { label: "Cal (kcal)", field: "calories", color: "text-orange-500" },
                    { label: "Pro (g)", field: "protein", color: "text-red-500" },
                    { label: "Fat (g)", field: "fat", color: "text-yellow-500" },
                    { label: "Carb (g)", field: "carbs", color: "text-blue-500" },
                  ].map((nut) => (
                    <div
                      key={nut.field}
                      className="flex flex-col items-center bg-white dark:bg-gray-900 p-1.5 rounded-lg border dark:border-gray-800 shadow-sm"
                    >
                      <label className={`text-[10px] font-semibold mb-1 ${nut.color}`}>{nut.label}</label>
                      <input
                        type="number"
                        step="any"
                        min="0"
                        className="w-full h-7 text-center border-0 border-b border-gray-200 rounded-none text-sm bg-transparent focus:ring-0 focus:border-brand-500 p-0 font-medium text-gray-700 dark:text-gray-200"
                        value={formData.nutritionAnalysis[nut.field]}
                        onChange={(e) =>
                          setFormData((prev) => ({
                            ...prev,
                            nutritionAnalysis: { ...prev.nutritionAnalysis, [nut.field]: e.target.value },
                          }))
                        }
                      />
                    </div>
                  ))}
                </div>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="flex flex-col h-[280px] border rounded-xl overflow-hidden dark:border-gray-800 bg-gray-50/30 dark:bg-gray-800/20">
                  <div className="flex justify-between items-center p-2 border-b bg-gray-50 dark:bg-gray-800/80 dark:border-gray-700">
                    <h4 className="font-semibold text-sm text-gray-700 dark:text-gray-200">
                      {lang === "en" ? "Ingredients" : "Nguyên liệu"} ({formData.ingredients.length})
                    </h4>
                    <button
                      type="button"
                      onClick={() => addToArray("ingredients", { masterIngredient: "", name: "", quantity: 1, unit: "g" })}
                      className="text-xs bg-brand-500 text-white px-2 py-1 rounded hover:bg-brand-600 transition shadow-sm"
                    >
                      + {lang === "en" ? "Add" : "Thêm"}
                    </button>
                  </div>
                  <div className="flex-1 overflow-y-auto p-2 space-y-2 custom-scrollbar">
                    {formData.ingredients.map((ing, idx) => (
                      <div
                        key={idx}
                        className="flex flex-col gap-1 bg-white dark:bg-gray-900 p-2 rounded border shadow-sm dark:border-gray-700"
                      >
                        <div className="flex gap-1">
                          <select
                            className="flex-1 min-w-0 p-1.5 border rounded text-xs bg-transparent dark:border-gray-700 focus:border-brand-500 outline-none"
                            value={ing.masterIngredient || ""}
                            onChange={(e) => updateArrayItem("ingredients", idx, "masterIngredient", e.target.value)}
                          >
                            <option value="">{lang === "en" ? "Select from pantry catalog" : "Chọn NL từ kho"}</option>
                            {masterIngredients.map((m) => (
                              <option key={m._id} value={m._id}>
                                {m.name}
                              </option>
                            ))}
                          </select>
                          <button
                            type="button"
                            onClick={() => removeFromArray("ingredients", idx)}
                            className="text-gray-400 hover:text-red-500 p-1"
                          >
                            <TrashBinIcon className="size-3.5" />
                          </button>
                        </div>
                        <div className="flex gap-1">
                          <input
                            placeholder={lang === "en" ? "Display name" : "Tên hiển thị"}
                            className="max-w-[120px] min-w-0 p-1.5 border rounded text-xs bg-transparent dark:border-gray-700 outline-none"
                            value={ing.name}
                            onChange={(e) => updateArrayItem("ingredients", idx, "name", e.target.value)}
                          />
                          <input
                            type="number"
                            placeholder="Qty"
                            className="w-10 p-1.5 border rounded text-xs text-center bg-transparent dark:border-gray-700 outline-none"
                            value={ing.quantity}
                            onChange={(e) => updateArrayItem("ingredients", idx, "quantity", e.target.value)}
                          />
                          <input
                            placeholder="Unit"
                            className="w-10 p-1.5 border rounded text-xs text-center bg-transparent dark:border-gray-700 outline-none"
                            value={ing.unit}
                            onChange={(e) => updateArrayItem("ingredients", idx, "unit", e.target.value)}
                          />
                        </div>
                      </div>
                    ))}
                  </div>
                </div>

                <div className="flex flex-col h-[280px] border rounded-xl overflow-hidden dark:border-gray-800 bg-gray-50/30 dark:bg-gray-800/20">
                  <div className="flex justify-between items-center p-2 border-b bg-gray-50 dark:bg-gray-800/80 dark:border-gray-700">
                    <h4 className="font-semibold text-sm text-gray-700 dark:text-gray-200">
                      {lang === "en" ? "Steps" : "Các bước"} ({formData.steps.length})
                    </h4>
                    <button
                      type="button"
                      onClick={() => addToArray("steps", { description: "" })}
                      className="text-xs bg-brand-500 text-white px-2 py-1 rounded hover:bg-brand-600 transition shadow-sm"
                    >
                      + {lang === "en" ? "Add" : "Thêm"}
                    </button>
                  </div>
                  <div className="flex-1 overflow-y-auto p-2 space-y-2 custom-scrollbar">
                    {formData.steps.map((step, idx) => (
                      <div
                        key={idx}
                        className="flex gap-2 items-start group bg-white dark:bg-gray-900 p-2 rounded border shadow-sm dark:border-gray-700"
                      >
                        <span className="flex-shrink-0 flex items-center justify-center w-5 h-5 rounded-full bg-brand-100 text-brand-600 text-[10px] font-bold mt-0.5">
                          {idx + 1}
                        </span>
                        <textarea
                          placeholder={lang === "en" ? "Describe cooking step..." : "Mô tả bước làm..."}
                          className="flex-1 min-w-0 p-1.5 border rounded text-xs bg-transparent dark:border-gray-700 focus:border-brand-500 outline-none resize-none"
                          rows={2}
                          value={step.description}
                          onChange={(e) => updateArrayItem("steps", idx, null, e.target.value)}
                        />
                        <button
                          type="button"
                          onClick={() => removeFromArray("steps", idx)}
                          className="text-gray-400 hover:text-red-500 p-1 opacity-0 group-hover:opacity-100 transition-opacity"
                        >
                          <TrashBinIcon className="size-3.5" />
                        </button>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Tags */}
          <div className="mt-6 border-t pt-4 border-gray-100 dark:border-gray-800">
            <h4 className="font-semibold text-gray-800 dark:text-white text-sm mb-3">
              {lang === "en" ? "Categories (Tags)" : "Phân loại (Tags)"}
            </h4>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {tagCategoriesList.map((category) => (
                <div
                  key={category.type}
                  className="bg-gray-50/50 dark:bg-gray-800/30 p-3 rounded-lg border border-gray-100 dark:border-gray-800"
                >
                  <Label className="text-xs font-semibold text-gray-600 mb-2 block">{category.label}</Label>
                  <div className="flex flex-wrap gap-2">
                    {categorizedTags[category.type]?.map((tag) => {
                      const isSelected = formData[category.field].includes(tag._id);
                      return (
                        <button
                          key={tag._id}
                          type="button"
                          onClick={() => handleTagToggle(category.field, tag._id)}
                          className={`px-3 py-1 text-xs rounded-full border transition-all ${
                            isSelected
                              ? "bg-brand-100 border-brand-500 text-brand-700 dark:bg-brand-500/20 dark:text-brand-300 font-medium"
                              : "bg-white border-gray-200 text-gray-600 hover:border-brand-300 dark:bg-gray-900 dark:border-gray-700 dark:text-gray-400"
                          }`}
                        >
                          {tag.name}
                        </button>
                      );
                    })}
                    {(!categorizedTags[category.type] || categorizedTags[category.type].length === 0) && (
                      <span className="text-xs text-gray-400 italic">
                        {lang === "en" ? "No tags..." : "Chưa có tag..."}
                      </span>
                    )}
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Media */}
          <div className="mt-6 pt-4 border-t border-gray-100 dark:border-gray-800">
            <h4 className="font-semibold text-gray-800 dark:text-white text-sm mb-4">
              {lang === "en" ? "Images & Video" : "Hình ảnh & Video"}
            </h4>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="flex flex-col gap-3">
                <Label className="text-xs text-gray-500 mb-0">
                  {lang === "en" ? "Cover Image" : "Ảnh đại diện"} <span className="text-red-500">*</span>
                </Label>
                <div className="border-2 border-dashed border-gray-200 dark:border-gray-700 rounded-xl p-4 flex flex-col items-center justify-center bg-gray-50 dark:bg-gray-800 hover:bg-gray-100 dark:hover:bg-gray-700/50 transition relative group">
                  <input
                    type="file"
                    accept="image/*"
                    onChange={(e) => handleFileChange(e, "imageFile")}
                    className="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-10"
                  />
                  {formData.imagePreview ? (
                    <div className="w-full h-48 relative rounded-lg overflow-hidden shadow-sm">
                      <img
                        src={
                          formData.imagePreview.startsWith("blob") ||
                          formData.imagePreview.startsWith("http") ||
                          formData.imagePreview.startsWith("/")
                            ? formData.imagePreview
                            : `/${formData.imagePreview}`
                        }
                        alt="Preview"
                        className="w-full h-full object-cover"
                      />
                      <div className="absolute inset-0 bg-black/40 flex items-center justify-center opacity-0 group-hover:opacity-100 transition text-white font-medium text-sm pointer-events-none">
                        {lang === "en" ? "Change Image" : "Thay đổi ảnh"}
                      </div>
                    </div>
                  ) : (
                    <div className="flex flex-col items-center justify-center py-6 text-gray-400 pointer-events-none">
                      <span className="text-sm">{lang === "en" ? "Click to upload image" : "Nhấn để tải ảnh lên"}</span>
                    </div>
                  )}
                </div>
              </div>

              <div className="flex flex-col gap-3">
                <Label className="text-xs text-gray-500 mb-0">
                  {lang === "en" ? "Instruction Video" : "Video hướng dẫn"}
                </Label>
                <div className="border-2 border-dashed border-gray-200 dark:border-gray-700 rounded-xl p-4 flex flex-col items-center justify-center bg-gray-50 dark:bg-gray-800 hover:bg-gray-100 dark:hover:bg-gray-700/50 transition relative group">
                  <input
                    type="file"
                    accept="video/*"
                    onChange={(e) => handleFileChange(e, "videoFile")}
                    className="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-10"
                  />
                  {formData.videoPreview ? (
                    <div className="w-full h-48 relative rounded-lg overflow-hidden shadow-sm bg-black">
                      <video
                        src={
                          formData.videoPreview.startsWith("blob") ||
                          formData.videoPreview.startsWith("http") ||
                          formData.videoPreview.startsWith("/")
                            ? formData.videoPreview
                            : `/${formData.videoPreview}`
                        }
                        controls
                        className="w-full h-full object-contain pointer-events-auto relative z-20"
                      />
                    </div>
                  ) : (
                    <div className="flex flex-col items-center justify-center py-6 text-gray-400 pointer-events-none">
                      <span className="text-sm">{lang === "en" ? "Click to upload video" : "Nhấn để tải video lên"}</span>
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>

          <div className="flex items-center gap-3 px-2 mt-6 lg:justify-end">
            <Button variant="outline" onClick={onClose} className="text-sm py-2">
              {lang === "en" ? "Cancel" : "Huỷ bỏ"}
            </Button>
            <Button form="recipe-form" type="submit" className="text-sm py-2 bg-brand-500 hover:bg-brand-600">
              {formData.id
                ? lang === "en" ? "Save Changes" : "Lưu thay đổi"
                : lang === "en" ? "Create Recipe" : "Hoàn tất & Tạo món"}
            </Button>
          </div>
        </form>
      </div>
    </Modal>
  );
}
