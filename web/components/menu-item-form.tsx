"use client";

import { Button } from "@/components/ui/button";
import type { Category, FoodItem, FoodItemInput } from "@/lib/types";
import { useState } from "react";

const defaultImage =
  "https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=300&q=80";

export function MenuItemForm({
  categories,
  initial,
  onSubmit,
  onCancel,
  submitting,
}: {
  categories: Category[];
  initial?: FoodItem | null;
  onSubmit: (input: FoodItemInput) => Promise<void>;
  onCancel: () => void;
  submitting?: boolean;
}) {
  const [name, setName] = useState(initial?.name ?? "");
  const [description, setDescription] = useState(initial?.description ?? "");
  const [price, setPrice] = useState(String(initial?.price ?? ""));
  const [categoryId, setCategoryId] = useState(initial?.category_id ?? "");
  const [imageUrl, setImageUrl] = useState(initial?.image_url ?? defaultImage);
  const [prepMinutes, setPrepMinutes] = useState(String(initial?.prep_minutes ?? 20));
  const [isAvailable, setIsAvailable] = useState(initial?.is_available ?? true);
  const [isFeatured, setIsFeatured] = useState(initial?.is_featured ?? false);

  async function handleSubmit(event: React.FormEvent) {
    event.preventDefault();
    await onSubmit({
      name: name.trim(),
      description: description.trim() || undefined,
      price: Number(price),
      category_id: categoryId || null,
      image_url: imageUrl.trim() || defaultImage,
      prep_minutes: Number(prepMinutes) || 20,
      is_available: isAvailable,
      is_featured: isFeatured,
    });
  }

  return (
    <form className="grid gap-4" onSubmit={handleSubmit}>
      <label className="grid gap-2 text-sm font-bold">
        Dish Name
        <input
          className="rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
          value={name}
          onChange={(e) => setName(e.target.value)}
          required
        />
      </label>
      <label className="grid gap-2 text-sm font-bold">
        Description
        <textarea
          className="min-h-24 rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
          value={description}
          onChange={(e) => setDescription(e.target.value)}
        />
      </label>
      <div className="grid gap-4 md:grid-cols-2">
        <label className="grid gap-2 text-sm font-bold">
          Price (PKR)
          <input
            type="number"
            min={1}
            className="rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
            value={price}
            onChange={(e) => setPrice(e.target.value)}
            required
          />
        </label>
        <label className="grid gap-2 text-sm font-bold">
          Prep Time (mins)
          <input
            type="number"
            min={1}
            className="rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
            value={prepMinutes}
            onChange={(e) => setPrepMinutes(e.target.value)}
          />
        </label>
      </div>
      <label className="grid gap-2 text-sm font-bold">
        Category
        <select
          className="rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
          value={categoryId}
          onChange={(e) => setCategoryId(e.target.value)}
        >
          <option value="">Uncategorized</option>
          {categories.map((category) => (
            <option key={category.id} value={category.id}>
              {category.name}
            </option>
          ))}
        </select>
      </label>
      <label className="grid gap-2 text-sm font-bold">
        Image URL
        <input
          className="rounded-2xl border border-brand-line px-4 py-3 outline-none focus:border-brand-orange"
          value={imageUrl}
          onChange={(e) => setImageUrl(e.target.value)}
        />
      </label>
      <div className="flex flex-wrap gap-6">
        <label className="flex items-center gap-2 text-sm font-bold">
          <input type="checkbox" checked={isAvailable} onChange={(e) => setIsAvailable(e.target.checked)} />
          Available
        </label>
        <label className="flex items-center gap-2 text-sm font-bold">
          <input type="checkbox" checked={isFeatured} onChange={(e) => setIsFeatured(e.target.checked)} />
          Featured
        </label>
      </div>
      <div className="mt-2 flex justify-end gap-3">
        <Button type="button" variant="secondary" onClick={onCancel}>
          Cancel
        </Button>
        <Button type="submit" disabled={submitting}>
          {submitting ? "Saving..." : initial ? "Update Dish" : "Create Dish"}
        </Button>
      </div>
    </form>
  );
}
