import { createClient } from "@/lib/supabase";

export const DEFAULT_FOOD_IMAGE =
  "https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=300&q=80";

const ALLOWED_IMAGE_HOSTNAMES = [
  "images.unsplash.com",
  ...(process.env.NEXT_PUBLIC_SUPABASE_URL
    ? [new URL(process.env.NEXT_PUBLIC_SUPABASE_URL).hostname]
    : []),
];

export function resolveFoodImageUrl(url: string | null | undefined): string {
  if (!url) return DEFAULT_FOOD_IMAGE;
  try {
    const { hostname, protocol } = new URL(url);
    if (protocol !== "https:" || !ALLOWED_IMAGE_HOSTNAMES.includes(hostname)) {
      return DEFAULT_FOOD_IMAGE;
    }
    return url;
  } catch {
    return DEFAULT_FOOD_IMAGE;
  }
}

export async function uploadFoodImage(file: File): Promise<string> {
  const supabase = createClient();
  const ext = file.name.split(".").pop()?.toLowerCase() || "jpg";
  const path = `${crypto.randomUUID()}.${ext}`;

  const { error } = await supabase.storage
    .from("food-images")
    .upload(path, file, { contentType: file.type, upsert: false });

  if (error) throw error;

  const { data } = supabase.storage.from("food-images").getPublicUrl(path);
  return data.publicUrl;
}
