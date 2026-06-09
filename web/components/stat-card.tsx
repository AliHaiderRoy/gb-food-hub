import type { LucideIcon } from "lucide-react";

export function StatCard({ icon: Icon, label, value, badge }: { icon: LucideIcon; label: string; value: string; badge?: string }) {
  return (
    <div className="card p-7">
      <div className="mb-5 flex items-center justify-between">
        <div className="grid h-12 w-12 place-items-center rounded-2xl bg-orange-50 text-brand-burnt">
          <Icon size={24} />
        </div>
        {badge ? <span className="rounded-full bg-green-100 px-3 py-1 text-sm font-bold text-green-700">{badge}</span> : null}
      </div>
      <div className="text-zinc-600">{label}</div>
      <div className="text-3xl font-black">{value}</div>
    </div>
  );
}

