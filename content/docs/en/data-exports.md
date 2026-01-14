# Data Exports (CSV/Excel)

## CSV baseline
- Example CSV endpoint exists under `/api/export/csv`

## Next step
- Add authenticated export endpoints under `/api/admin/exports/*`
- Use server-side generation for:
  - CSV
  - Excel (.xlsx)

## Notes for China
- Prefer UTF-8 CSV with BOM if needed by Excel users
- Keep file downloads behind signed URLs when documents are large

