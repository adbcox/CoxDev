import { headers, cookies } from "next/headers";

export async function requireAdmin() {
  const cookieStore = await cookies();
  const adminCookie = cookieStore.get("admin")?.value;
  if (adminCookie === "1") return;

  const headerStore = await headers();
  const token = headerStore.get("x-admin-token");
  if (token && token === process.env.ADMIN_TOKEN) return;

  throw new Error("Unauthorized");
}
