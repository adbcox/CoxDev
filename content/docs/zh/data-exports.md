# 数据导出（CSV/Excel）

## CSV 基线
- 示例 CSV 接口：`/api/export/csv`

## 下一步
- 在 `/api/admin/exports/*` 下新增受保护导出接口
- 服务端生成：
  - CSV
  - Excel（.xlsx）

## 中国相关
- Excel 用户可能需要 UTF-8 BOM
- 大文件建议用签名 URL 下载

