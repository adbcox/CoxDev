import type { NextRequest } from "next/server";
import { NextResponse } from "next/server";

/**
 * Protect admin pages + sensitive APIs.
 * IMPORTANT: /admin/login must NOT be protected or it will 404/loop.
 */
export const config = {
  matcher: [
    "/admin/ai/:path*",
    "/admin/docs/:path*",
    "/api/admin/:path*",
    "/api/export/:path*",
  ],
};

export function middleware(req: NextRequest) {
  const { pathname } = req.nextUrl;

  // Always allow the login page
  if (pathname.startsWith("/admin/login")) {
    return NextResponse.next();
  }

  // If authenticated, allow
  const admin = req.cookies.get("admin")?.value;
  if (admin === "1") {
    return NextResponse.next();
  }

  // Otherwise redirect to login
  const url = req.nextUrl.clone();
  url.pathname = "/admin/login";
  url.searchParams.set("next", pathname);
  return NextResponse.redirect(url);
}
