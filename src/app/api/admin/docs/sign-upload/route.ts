import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";
import { PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import crypto from "crypto";
import { makeS3, docsBucket } from "@/lib/s3";

export async function POST(req: Request) {
  await requireAdmin();

  const body = await req.json().catch(() => ({}));
  const filename = String(body?.filename ?? "upload.bin");
  const contentType = String(body?.contentType ?? "application/octet-stream");

  // keep keys safe + deterministic
  const safeName = filename.replace(/[^a-zA-Z0-9._-]/g, "_");
  const key = `docs/${new Date().toISOString().slice(0, 10)}/${crypto.randomBytes(8).toString("hex")}-${safeName}`;

  const s3 = makeS3();
  const Bucket = docsBucket();

  const cmd = new PutObjectCommand({
    Bucket,
    Key: key,
    ContentType: contentType,
  });

  const url = await getSignedUrl(s3, cmd, { expiresIn: 60 * 10 }); // 10 min
  return NextResponse.json({ key, url, method: "PUT" });
}
