export const siteConfig = {
  // Change per-site
  name: "Gold Netlify Next",
  description: "Enterprise baseline Next.js + Netlify blueprint.",
  defaultLang: "en" as "en" | "zh",

  // Feature defaults (keep admin + docs enabled for most sites)
  features: {
    admin: true,
    docs: true,
    i18n: true,
  },

  // Optional navigation hints (your layouts can ignore these)
  nav: {
    home: "/en",
    docs: "/en/docs",
    admin: "/admin/ai",
  },
};
