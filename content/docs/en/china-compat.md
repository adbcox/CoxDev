# China Compatibility

## Core principles
- Avoid Google-hosted dependencies (fonts, analytics, maps)
- Self-host fonts in `public/fonts`
- Prefer region-neutral CDNs or self-hosting

## Documents
- Use signed URLs for upload/download
- Consider a China-accessible storage provider when needed

## Testing
- Run a 'blocked services' checklist before launch:
  - Google Fonts
  - Google Analytics
  - YouTube embeds
  - reCAPTCHA

