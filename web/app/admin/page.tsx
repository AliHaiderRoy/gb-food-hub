"use client";

import { DashboardShell } from "@/components/dashboard-shell";
import { StatCard } from "@/components/stat-card";
import { chart } from "@/lib/data";
import { Store, Users, WalletCards } from "lucide-react";
import { Bar, BarChart, ResponsiveContainer, Tooltip, XAxis } from "recharts";

export default function AdminPage() {
  return (
    <DashboardShell title="Super Admin Dashboard" active="Dashboard">
      <div className="grid gap-5 lg:grid-cols-3">
        <StatCard icon={WalletCards} label="Total Revenue" value="Rs 4,280,000" badge="+12.5%" />
        <StatCard icon={Store} label="Total Restaurants" value="112" badge="84 Active" />
        <StatCard icon={Users} label="Total Platform Users" value="12,450" badge="New: 42 today" />
      </div>
      <div className="mt-8 grid gap-6 xl:grid-cols-[1fr_320px]">
        <section className="card p-8">
          <h2 className="text-2xl font-black">Revenue Analytics</h2>
          <p className="text-zinc-500">Monthly performance trend</p>
          <div className="mt-8 h-[330px]">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chart}>
                <XAxis dataKey="name" axisLine={false} tickLine={false} />
                <Tooltip />
                <Bar dataKey="revenue" fill="#a94f00" radius={[8, 8, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>
        <section className="card p-7">
          <div className="mb-6 flex items-center justify-between">
            <h2 className="text-xl font-black">New Requests</h2>
            <button className="text-brand-burnt">View All</button>
          </div>
          {["Mountain Delight", "The Burger Lab"].map((restaurant) => (
            <div key={restaurant} className="mb-5 rounded-card border border-brand-line p-4">
              <div className="font-black">{restaurant}</div>
              <div className="text-sm text-zinc-500">Gilgit City, Sector B</div>
              <div className="mt-4 flex gap-3">
                <button className="rounded-full bg-brand-burnt px-5 py-2 font-bold text-white">Approve</button>
                <button className="rounded-full border border-brand-line px-5 py-2 font-bold">Reject</button>
              </div>
            </div>
          ))}
        </section>
      </div>
      <section className="card mt-8 overflow-hidden">
        <div className="p-7 text-xl font-black">Recent Platform Activity</div>
        <table className="w-full text-left">
          <thead className="bg-[#f0f0f2]"><tr>{["Transaction ID", "User", "Restaurant", "Amount", "Status", "Actions"].map((h) => <th className="px-7 py-4" key={h}>{h}</th>)}</tr></thead>
          <tbody>{["#GB-99281", "#GB-99280", "#GB-99279"].map((id, index) => <tr className="border-t border-brand-line" key={id}><td className="px-7 py-6">{id}</td><td>Ahmed S.</td><td>Cafe de Hunza</td><td className="font-bold">Rs {index ? "3,400" : "1,250"}</td><td>COMPLETED</td><td>•••</td></tr>)}</tbody>
        </table>
      </section>
    </DashboardShell>
  );
}

