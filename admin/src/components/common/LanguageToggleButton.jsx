import { useLanguage } from "../../hooks/useLanguage";

export const LanguageToggleButton = () => {
  const { lang, toggleLanguage } = useLanguage();

  return (
    <button
      type="button"
      onClick={toggleLanguage}
      title={lang === "en" ? "Switch to Vietnamese" : "Chuyển sang Tiếng Anh"}
      className="flex items-center justify-center h-11 px-3 text-xs font-semibold tracking-wider text-gray-600 uppercase transition-colors bg-white border border-gray-200 rounded-full hover:text-gray-900 hover:bg-gray-100 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-300 dark:hover:bg-gray-800 dark:hover:text-white"
    >
      {lang === "en" ? "EN" : "VI"}
    </button>
  );
};
