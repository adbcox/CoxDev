import { S3Client } from "@aws-sdk/client-s3";

function required(name: string): string {
  const v = process.env[name];
  if (!v) throw new Error(`Missing env var: ${name}`);
  return v;
}

// Supports AWS S3, Cloudflare R2, MinIO, etc.
export function makeS3() {
  const region = process.env.DOCS_S3_REGION || "auto";
  const endpoint = process.env.DOCS_S3_ENDPOINT; // optional (R2/MinIO)
  const accessKeyId = required("DOCS_S3_ACCESS_KEY_ID");
  const secretAccessKey = required("DOCS_S3_SECRET_ACCESS_KEY");

  return new S3Client({
    region,
    endpoint: endpoint || undefined,
    forcePathStyle: !!endpoint, // helps non-AWS providers
    credentials: { accessKeyId, secretAccessKey },
  });
}

export function docsBucket(): string {
  return required("DOCS_S3_BUCKET");
}
