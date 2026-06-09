"use client";

import { DashboardShell } from "@/components/dashboard-shell";
import { StatCard } from "@/components/stat-card";
import { chart, orders } from "@/lib/data";
import { Eye, Hourglass, ShoppingCart, WalletCards } from "lucide-react";
import { Bar, BarChart, ResponsiveContainer, Tooltip, XAxis } from "recharts";

export default function DashboardPage() {
  return (
    <DashboardShell title="Dashboard Overview" active="Dashboard">
      <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
        <div>
          <p className="text-brand-burnt">Welcome back, Admin</p>
          <h2 className="text-4xl font-black">Gilgit Branch Performance</h2>
        </div>
        <button className="rounded-full bg-brand-burnt px-7 py-3 font-bold text-white">Export Report</button>
      </div>
      <div className="grid gap-5 lg:grid-cols-3">
        <StatCard icon={ShoppingCart} label="Total Orders" value="1,284" badge="+12%" />
        <StatCard icon={WalletCards} label="Total Revenue (PKR)" value="Rs. 842,500" badge="+8.4%" />
        <StatCard icon={Hourglass} label="Pending Orders" value="24" badge="Priority" />
      </div>
      <div className="mt-8 grid gap-6 xl:grid-cols-[1fr_320px]">
        <section className="card p-7">
          <h3 className="text-2xl font-black">Revenue Trends</h3>
          <p className="text-zinc-500">Weekly performance analysis</p>
          <div className="mt-8 h-[330px]">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chart}>
                <XAxis dataKey="name" axisLine={false} tickLine={false} />
                <Tooltip />
                <Bar dataKey="revenue" radius={[8, 8, 0, 0]} fill="#a94f00" />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>
        <section className="card p-7">
          <div className="mb-6 flex items-center justify-between">
            <h3 className="text-2xl font-black">Top Dishes</h3>
            <button className="text-brand-burnt">View All</button>
          </div>
          {["Traditional Chapshuro", "Spicy Yak Skewers", "Creamy Dowdo Soup", "Mountain Fruit Tray"].map((dish, index) => (
            <div key={dish} className="mb-5 flex items-center justify-between">
              <div>
                <div className="font-bold">{dish}</div>
                <div className="text-sm text-zinc-500">{482 - index * 83} Sales</div>
              </div>
              <div>Rs. {[450, 1200, 380, 650][index]}</div>
            </div>
          ))}
        </section>
      </div>
      <section className="card mt-8 overflow-hidden">
        <div className="flex items-center justify-between p-7">
          <div>
            <h3 className="text-2xl font-black">Recent Orders</h3>
            <p className="text-zinc-500">Monitor live branch activity</p>
          </div>
          <input className="rounded-full bg-[#f0f0f2] px-5 py-3 outline-none" placeholder="Search ID..." />
        </div>
        <table className="w-full text-left">
          <thead className="bg-[#f0f0f2] text-zinc-600">
            <tr>{["Order ID", "Customer", "Dish", "Amount", "Status", "Action"].map((h) => <th key={h} className="px-7 py-4">{h}</th>)}</tr>
          </thead>
          <tbody>
            {orders.map((order) => (
              <tr key={order.id} className="border-t border-brand-line">
                <td className="px-7 py-6 font-black">{order.id}</td>
                <td className="px-7 py-6">{order.customer}</td>
                <td className="px-7 py-6">{order.dish}</td>
                <td className="px-7 py-6 font-bold">{order.amount}</td>
                <td className="px-7 py-6"><span className="rounded-full bg-orange-100 px-3 py-1 text-xs font-bold text-brand-burnt">{order.status}</span></td>
                <td className="px-7 py-6"><Eye className="text-brand-burnt" /></td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>
    </DashboardShell>
  );
}

