import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";
import { GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import { makeS3, docsBucket } from "@/lib/s3";

export async function POST(req: Request) {
  await requireAdmin();

  const body = await req.json().catch(() => ({}));
  const key = String(body?.key ?? "");
  if (!key.startsWith("docs/")) {
    return NextResponse.json({ error: "Invalid key" }, { status: 400 });
  }

  const s3 = makeS3();
  const Bucket = docsBucket();

  const cmd = new GetObjectCommand({ Bucket, Key: key });
  const url = await getSignedUrl(s3, cmd, { expiresIn: 60 * 10 }); // 10 min
  return NextResponse.json({ key, url, method: "GET" });
}
