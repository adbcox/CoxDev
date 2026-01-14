import en from "@/i18n/en";
import zh from "@/i18n/zh";

export type Lang = "en" | "zh";

export function normalizeLang(input: string | undefined): Lang {
  return input === "zh" ? "zh" : "en";
}

export function t(lang: Lang) {
  return lang === "zh" ? zh : en;
}
