"use client";

import { createClient } from "@/lib/supabase";
import { useWorkspace } from "@/lib/hooks/use-workspace";
import {
  Bell,
  ChartColumn,
  LayoutDashboard,
  LogOut,
  MenuSquare,
  Settings,
  Store,
  UtensilsCrossed,
  WalletCards,
} from "lucide-react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";

const nav = [
  { href: "/dashboard", label: "Dashboard", icon: LayoutDashboard },
  { href: "/dashboard/analytics", label: "Analytics", icon: ChartColumn },
  { href: "/dashboard/orders", label: "Orders", icon: MenuSquare },
  { href: "/dashboard/menu", label: "Menu Management", icon: UtensilsCrossed },
  { href: "/dashboard/revenue", label: "Revenue", icon: WalletCards },
  { href: "/dashboard/settings", label: "Settings", icon: Settings },
];

export function DashboardShell({
  title,
  active,
  children,
}: {
  title: string;
  active: string;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const router = useRouter();
  const { profile, restaurant } = useWorkspace();
  const isAdminRoute = pathname.startsWith("/admin");

  async function handleLogout() {
    const supabase = createClient();
    await supabase.auth.signOut();
    router.push("/login");
    router.refresh();
  }

  return (
    <div className="min-h-screen bg-[#f7f8fa]">
      <aside className="fixed inset-y-0 left-0 hidden w-[300px] border-r border-brand-line bg-white xl:block">
        <div className="px-9 py-10 text-3xl font-black text-brand-burnt">GB FoodHub</div>
        <nav className="space-y-3 px-6">
          {(isAdminRoute
            ? [{ href: "/admin", label: "Platform Admin", icon: Store }, ...nav]
            : nav
          ).map((item) => {
            const Icon = item.icon;
            const selected = item.label === active;
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`flex items-center gap-4 rounded-full px-5 py-4 text-lg ${
                  selected ? "bg-brand-burnt text-white" : "text-brand-cocoa hover:bg-brand-sand"
                }`}
              >
                <Icon size={22} />
                <span>{item.label}</span>
              </Link>
            );
          })}
          <Link
            href="/pos"
            className="flex items-center gap-4 rounded-full px-5 py-4 text-lg text-brand-cocoa hover:bg-brand-sand"
          >
            <Store size={22} />
            <span>POS Terminal</span>
          </Link>
        </nav>
        <div className="absolute bottom-0 left-0 right-0 border-t border-brand-line p-8">
          <div className="font-bold">{profile?.full_name ?? "GB Admin"}</div>
          <div className="text-sm text-zinc-500">{restaurant?.name ?? "No branch selected"}</div>
          <button
            type="button"
            onClick={handleLogout}
            className="mt-4 flex items-center gap-2 text-sm font-bold text-brand-burnt"
          >
            <LogOut size={16} /> Sign out
          </button>
        </div>
      </aside>
      <main className="xl:pl-[300px]">
        <header className="sticky top-0 z-10 flex h-[68px] items-center justify-between border-b border-brand-line bg-white px-6 xl:px-10">
          <h1 className="text-xl font-black text-brand-burnt">{title}</h1>
          <div className="flex items-center gap-5">
            <Bell size={22} className="text-brand-cocoa" />
            <div className="hidden text-right sm:block">
              <div className="text-sm font-bold">{profile?.full_name}</div>
              <div className="text-xs text-zinc-500">{profile?.role?.replace(/_/g, " ")}</div>
            </div>
            <div className="grid h-9 w-9 place-items-center rounded-full bg-brand-sand text-sm font-black text-brand-burnt">
              {profile?.full_name?.slice(0, 1) ?? "G"}
            </div>
          </div>
        </header>
        <div className="p-6 xl:p-10">{children}</div>
      </main>
    </div>
  );
}
