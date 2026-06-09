"use client";

import Image from "next/image";
import { dishes } from "@/lib/data";
import { Plus, Search, ShoppingBag, Utensils } from "lucide-react";

export default function PosPage() {
  return (
    <main className="min-h-screen bg-[#f7f8fa]">
      <header className="flex h-[68px] items-center justify-between border-b border-brand-line bg-white px-8">
        <div className="flex items-center gap-7">
          <Utensils className="text-brand-burnt" />
          <h1 className="text-2xl font-black text-brand-burnt">GB FoodHub</h1>
        </div>
        <div className="flex w-[450px] items-center gap-3 rounded-full bg-[#f0f0f2] px-5 py-3">
          <Search className="text-brand-burnt" size={20} />
          <input className="w-full bg-transparent outline-none" placeholder="Search menu items..." />
        </div>
        <div className="text-right"><div>Gilgit Terminal</div><div className="text-sm text-zinc-500">Cashier: Ahmed</div></div>
      </header>
      <div className="grid min-h-[calc(100vh-68px)] grid-cols-[1fr_385px]">
        <section className="p-6">
          <div className="mb-6 flex gap-3">
            {["All Items", "Traditional", "Fast Food", "Beverages", "Desserts", "Sides"].map((c, i) => <button key={c} className={`rounded-full px-7 py-3 ${i === 0 ? "bg-brand-burnt text-white" : "border border-brand-line bg-white"}`}>{c}</button>)}
          </div>
          <div className="grid grid-cols-4 gap-5">
            {dishes.map((dish, index) => (
              <article key={dish.name} className="card overflow-hidden">
                <div className="relative h-40">
                  <Image src={dish.image} alt="" fill className="object-cover" />
                  {index === 0 ? <span className="absolute right-4 top-3 rounded-full bg-white px-3 py-1 text-xs font-black text-brand-burnt">BESTSELLER</span> : null}
                </div>
                <div className="p-4">
                  <h2 className="text-lg">{dish.name}</h2>
                  <div className="mt-4 flex items-center justify-between">
                    <div className="font-black text-brand-burnt">Rs. {dish.price}</div>
                    <button className="grid h-9 w-9 place-items-center rounded-full bg-[#f0f0f2] text-brand-burnt"><Plus size={18} /></button>
                  </div>
                </div>
              </article>
            ))}
          </div>
        </section>
        <aside className="border-l border-brand-line bg-white">
          <div className="flex items-center justify-between border-b border-brand-line p-6">
            <div><h2 className="text-xl">Current Order</h2><p className="text-sm text-zinc-500">Table #04 • Dine-in</p></div>
            <button className="text-red-600">Clear All</button>
          </div>
          <div className="grid h-[55vh] place-items-center text-center text-zinc-400">
            <div><ShoppingBag className="mx-auto mb-4" size={56} /><p>Your cart is empty</p><p className="text-sm">Select items from the menu to start billing</p></div>
          </div>
          <div className="border-t border-brand-line p-6">
            <div className="mb-3 flex justify-between"><span>Subtotal</span><span>Rs. 0</span></div>
            <div className="mb-5 flex justify-between"><span>Tax (5%)</span><span>Rs. 0</span></div>
            <div className="mb-5 flex justify-between text-2xl font-black"><span>Total Payable</span><span className="text-brand-burnt">Rs. 0</span></div>
            <div className="grid grid-cols-2 gap-3"><button className="rounded-full border border-brand-burnt py-3 text-brand-burnt">Hold Order</button><button className="rounded-full border border-brand-line py-3 text-zinc-500">Print Bill</button></div>
            <button className="mt-4 w-full rounded-full bg-zinc-400 py-4 font-bold text-white">Confirm Order</button>
          </div>
        </aside>
      </div>
    </main>
  );
}

