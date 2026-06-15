"use client";

import { DashboardShell } from "@/components/dashboard-shell";
import { Button } from "@/components/ui/button";
import { EmptyState } from "@/components/ui/empty-state";
import { PageLoading } from "@/components/ui/loading";
import { fetchAllRestaurants, updateRestaurant } from "@/lib/api/restaurants";
import { useToast } from "@/lib/hooks/use-toast";
import { useWorkspace } from "@/lib/hooks/use-workspace";
import type { Restaurant } from "@/lib/types";
import { Star, Store } from "lucide-react";
import { useCallback, useEffect, useState } from "react";

export default function RestaurantsAdminPage() {
  const { profile, loading: workspaceLoading } = useWorkspace();
  const { push } = useToast();
  const [restaurants, setRestaurants] = useState<Restaurant[]>([]);
  const [busy, setBusy] = useState(true);
  const [actingId, setActingId] = useState<string | null>(null);

  const isAdmin = profile?.role === "admin" || profile?.role === "super_admin";

  const load = useCallback(async () => {
    if (!isAdmin) return;
    setBusy(true);
    try {
      setRestaurants(await fetchAllRestaurants());
    } catch (err) {
      push(err instanceof Error ? err.message : "Failed to load restaurants", "error");
    } finally {
      setBusy(false);
    }
  }, [isAdmin, push]);

  useEffect(() => {
    if (!workspaceLoading && isAdmin) load();
  }, [workspaceLoading, isAdmin, load]);

  async function toggleFeatured(restaurant: Restaurant) {
    setActingId(restaurant.id);
    try {
      await updateRestaurant(restaurant.id, { is_featured: !restaurant.is_featured });
      push("Restaurant updated", "success");
      await load();
    } catch (err) {
      push(err instanceof Error ? err.message : "Failed to update restaurant", "error");
    } finally {
      setActingId(null);
    }
  }

  if (workspaceLoading || busy) {
    return (
      <DashboardShell title="Restaurants" active="Restaurants">
        <PageLoading />
      </DashboardShell>
    );
  }

  if (!isAdmin) {
    return (
      <DashboardShell title="Restaurants" active="Restaurants">
        <EmptyState icon={Store} title="Admin only" description="Only platform admins can manage featured restaurants." />
      </DashboardShell>
    );
  }

  return (
    <DashboardShell title="Restaurants" active="Restaurants">
      <div className="mb-6">
        <h2 className="text-2xl font-black">Mobile Featured Restaurants</h2>
        <p className="text-zinc-500">Toggle which restaurants appear in the mobile app featured carousel.</p>
      </div>
      <section className="card overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[760px] text-left">
            <thead className="bg-[#f0f0f2]">
              <tr>
                {["Restaurant", "City", "Approved", "Open", "Featured", "Action"].map((h) => (
                  <th key={h} className="px-6 py-4">
                    {h}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {restaurants.map((restaurant) => (
                <tr key={restaurant.id} className="border-t border-brand-line">
                  <td className="px-6 py-5 font-bold">{restaurant.name}</td>
                  <td className="px-6 py-5">{restaurant.city}</td>
                  <td className="px-6 py-5">{restaurant.is_approved ? "Yes" : "No"}</td>
                  <td className="px-6 py-5">{restaurant.is_open ? "Yes" : "No"}</td>
                  <td className="px-6 py-5">{restaurant.is_featured ? "Yes" : "No"}</td>
                  <td className="px-6 py-5">
                    <Button size="sm" onClick={() => toggleFeatured(restaurant)} disabled={actingId === restaurant.id}>
                      <Star size={16} /> {restaurant.is_featured ? "Unfeature" : "Feature"}
                    </Button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </DashboardShell>
  );
}
