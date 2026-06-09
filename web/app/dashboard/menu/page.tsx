import Image from "next/image";
import { DashboardShell } from "@/components/dashboard-shell";
import { StatCard } from "@/components/stat-card";
import { dishes } from "@/lib/data";
import { CheckCircle, CircleX, Plus, Star, Utensils } from "lucide-react";

export default function MenuPage() {
  return (
    <DashboardShell title="Menu Management" active="Menu Management">
      <div className="mb-8 flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-black">Manage Dishes</h2>
          <p className="text-zinc-600">Update your restaurant offerings and availability in real-time.</p>
        </div>
        <button className="flex items-center gap-2 rounded-full bg-brand-orange px-7 py-4 font-bold text-white shadow-soft">
          <Plus size={20} /> Add New Dish
        </button>
      </div>
      <div className="grid gap-5 lg:grid-cols-4">
        <StatCard icon={Utensils} label="Total Items" value="42" />
        <StatCard icon={CheckCircle} label="In Stock" value="38" />
        <StatCard icon={CircleX} label="Out of Stock" value="4" />
        <StatCard icon={Star} label="Best Seller" value="Yak Burger" />
      </div>
      <section className="card mt-8 overflow-hidden">
        <div className="flex flex-wrap items-center gap-4 p-6">
          <input className="min-w-[320px] flex-1 rounded-full bg-[#f0f0f2] px-6 py-4 outline-none" placeholder="Search dish name or category..." />
          {["All Items", "Traditional", "Fast Food", "Desserts"].map((filter, index) => (
            <button key={filter} className={`rounded-full px-6 py-3 ${index === 0 ? "bg-orange-50 text-brand-burnt" : "bg-[#f0f0f2] text-zinc-600"}`}>{filter}</button>
          ))}
        </div>
        <table className="w-full text-left">
          <thead className="bg-[#f0f0f2] text-zinc-600">
            <tr>{["Dish Image", "Name & Details", "Category", "Price", "Stock Status", "Actions"].map((h) => <th key={h} className="px-7 py-4">{h}</th>)}</tr>
          </thead>
          <tbody>
            {dishes.slice(0, 4).map((dish) => (
              <tr key={dish.name} className="border-t border-brand-line">
                <td className="px-7 py-5"><Image src={dish.image} alt="" width={64} height={64} className="h-16 w-16 rounded-full object-cover" /></td>
                <td className="px-7 py-5"><div className="font-black">{dish.name}</div><div className="text-zinc-500">Local ingredients and GB flavor</div></td>
                <td className="px-7 py-5">{dish.category}</td>
                <td className="px-7 py-5 font-black">Rs. {dish.price}</td>
                <td className="px-7 py-5"><span className={dish.stock ? "text-brand-burnt" : "text-zinc-500"}>{dish.stock ? "In Stock" : "Out of Stock"}</span></td>
                <td className="px-7 py-5 text-brand-burnt">Edit · Delete</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>
    </DashboardShell>
  );
}

