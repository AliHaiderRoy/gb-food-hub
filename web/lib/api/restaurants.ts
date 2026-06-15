import { createClient } from "@/lib/supabase";
import { slugify } from "@/lib/format";
import type { Restaurant, RestaurantInput } from "@/lib/types";

export async function fetchRestaurant(id: string) {
  const supabase = createClient();
  const { data, error } = await supabase.from("restaurants").select("*").eq("id", id).single();
  if (error) throw error;
  return data as Restaurant;
}

export async function updateRestaurant(id: string, input: Partial<RestaurantInput>) {
  const supabase = createClient();
  const payload: Record<string, unknown> = { ...input };
  if (input.name) payload.slug = slugify(input.name);

  const { data, error } = await supabase
    .from("restaurants")
    .update(payload)
    .eq("id", id)
    .select("*")
    .single();
  if (error) throw error;
  return data as Restaurant;
}

export async function fetchPendingRestaurants() {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("restaurants")
    .select("*, profiles:owner_id(full_name, email)")
    .eq("is_approved", false)
    .order("created_at", { ascending: false });
  if (error) throw error;
  return data as (Restaurant & { profiles?: { full_name: string; email: string } | null })[];
}

export async function fetchAllRestaurants() {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("restaurants")
    .select("*")
    .order("name");
  if (error) throw error;
  return data as Restaurant[];
}

export async function approveRestaurant(id: string) {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("restaurants")
    .update({ is_approved: true })
    .eq("id", id)
    .select("*")
    .single();
  if (error) throw error;
  return data as Restaurant;
}

export async function rejectRestaurant(id: string) {
  const supabase = createClient();
  const { error } = await supabase.from("restaurants").delete().eq("id", id);
  if (error) throw error;
}

export async function getPlatformStats() {
  const supabase = createClient();

  const [restaurants, profiles, orders, payments] = await Promise.all([
    supabase.from("restaurants").select("id, is_approved"),
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("orders").select("total_amount, status"),
    supabase.from("payments").select("amount, status"),
  ]);

  if (restaurants.error) throw restaurants.error;
  if (profiles.error) throw profiles.error;
  if (orders.error) throw orders.error;
  if (payments.error) throw payments.error;

  const restaurantList = restaurants.data ?? [];
  const orderList = orders.data ?? [];
  const paymentList = payments.data ?? [];

  const totalRevenue = orderList
    .filter((o) => o.status !== "cancelled" && o.status !== "refunded")
    .reduce((sum, o) => sum + o.total_amount, 0);

  const paidRevenue = paymentList
    .filter((p) => p.status === "paid")
    .reduce((sum, p) => sum + p.amount, 0);

  return {
    totalRestaurants: restaurantList.length,
    activeRestaurants: restaurantList.filter((r) => r.is_approved).length,
    totalUsers: profiles.count ?? 0,
    totalRevenue: totalRevenue || paidRevenue,
    totalOrders: orderList.length,
  };
}
