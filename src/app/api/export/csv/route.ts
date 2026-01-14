import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";

export async function GET() {
  await requireAdmin();

  const csv = "sku,name,price,currency\n" + "A1,Example,12.34,USD\n" + "B2,示例,99.0,CNY\n";

  return new NextResponse(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": "attachment; filename=export.csv",
      "Cache-Control": "no-store",
    },
  });
}
