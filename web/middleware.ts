import { createServerClient, type CookieOptions } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

export async function middleware(request: NextRequest) {
  let response = NextResponse.next({ request });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll();
        },
        setAll(
          cookies: Array<{
            name: string;
            value: string;
            options?: CookieOptions;
          }>
        ) {
          cookies.forEach(({ name, value }) => {
            request.cookies.set(name, value);
          });

          response = NextResponse.next({
            request,
          });

          cookies.forEach(({ name, value, options }) => {
            response.cookies.set(name, value, options);
          });
        },
      },
    }
  );

  const {
    data: { user },
  } = await supabase.auth.getUser();

  const protectedPath =
    request.nextUrl.pathname.startsWith("/dashboard") ||
    request.nextUrl.pathname.startsWith("/admin") ||
    request.nextUrl.pathname.startsWith("/pos");

  if (protectedPath && !user && process.env.NODE_ENV === "production") {
    return NextResponse.redirect(new URL("/login", request.url));
  }

  if (user && request.nextUrl.pathname.startsWith("/admin")) {
    const { data: profile } = await supabase
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .single();

    if (
      profile?.role !== "admin" &&
      profile?.role !== "super_admin"
    ) {
      return NextResponse.redirect(
        new URL("/dashboard", request.url)
      );
    }
  }

  return response;
}

export const config = {
  matcher: ["/dashboard/:path*", "/admin/:path*", "/pos/:path*"],
};



// import { createServerClient } from "@supabase/ssr";
// import { NextResponse, type NextRequest } from "next/server";

// export async function middleware(request: NextRequest) {
//   let response = NextResponse.next({ request });
//   const supabase = createServerClient(
//     process.env.NEXT_PUBLIC_SUPABASE_URL!,
//     process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
//     {
//       cookies: {
//         getAll: () => request.cookies.getAll(),
//         setAll: (cookies) => {
//           cookies.forEach(({ name, value }) => request.cookies.set(name, value));
//           response = NextResponse.next({ request });
//           cookies.forEach(({ name, value, options }) => response.cookies.set(name, value, options));
//         }
//       }
//     }
//   );

//   const { data: { user } } = await supabase.auth.getUser();
//   const protectedPath = request.nextUrl.pathname.startsWith("/dashboard") || request.nextUrl.pathname.startsWith("/admin") || request.nextUrl.pathname.startsWith("/pos");
//   if (protectedPath && !user && process.env.NODE_ENV === "production") {
//     return NextResponse.redirect(new URL("/login", request.url));
//   }

//   if (user && request.nextUrl.pathname.startsWith("/admin")) {
//     const { data: profile } = await supabase.from("profiles").select("role").eq("id", user.id).single();
//     if (profile?.role !== "admin" && profile?.role !== "super_admin") {
//       return NextResponse.redirect(new URL("/dashboard", request.url));
//     }
//   }

//   return response;
// }

// export const config = {
//   matcher: ["/dashboard/:path*", "/admin/:path*", "/pos/:path*"]
// };