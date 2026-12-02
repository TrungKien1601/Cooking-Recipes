import { useContext } from "react";
import { LanguageContext, translations } from "../i18n/translations";

export const useLanguage = () => {
  const ctx = useContext(LanguageContext);
  if (!ctx) {
    return {
      lang: "en",
      setLang: () => {},
      toggleLanguage: () => {},
      t: (key) => translations.en[key] ?? key,
    };
  }
  return ctx;
};
