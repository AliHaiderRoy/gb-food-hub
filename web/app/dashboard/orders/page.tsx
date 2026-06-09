import { DashboardShell } from "@/components/dashboard-shell";
import { orders } from "@/lib/data";

export default function OrdersPage() {
  return (
    <DashboardShell title="Orders" active="Orders">
      <section className="card overflow-hidden">
        <div className="p-7">
          <h2 className="text-2xl font-black">Live Orders</h2>
          <p className="text-zinc-500">Realtime order queue with preparation workflow.</p>
        </div>
        <table className="w-full text-left">
          <thead className="bg-[#f0f0f2]"><tr>{["Order", "Customer", "Dish", "Amount", "Status", "Update"].map((h) => <th className="px-7 py-4" key={h}>{h}</th>)}</tr></thead>
          <tbody>{orders.map((order) => <tr className="border-t border-brand-line" key={order.id}><td className="px-7 py-6 font-black">{order.id}</td><td>{order.customer}</td><td>{order.dish}</td><td>{order.amount}</td><td>{order.status}</td><td><button className="rounded-full bg-brand-burnt px-4 py-2 text-white">Advance</button></td></tr>)}</tbody>
        </table>
      </section>
    </DashboardShell>
  );
}

