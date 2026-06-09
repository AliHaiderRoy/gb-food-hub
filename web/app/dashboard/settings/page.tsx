import { DashboardShell } from "@/components/dashboard-shell";

export default function SettingsPage() {
  return (
    <DashboardShell title="Restaurant Settings" active="Settings">
      <section className="card max-w-3xl p-8">
        <h2 className="text-2xl font-black">Branch Profile</h2>
        <div className="mt-6 grid gap-5">
          <input className="rounded-full border border-brand-line px-6 py-4 outline-none" defaultValue="Gilgit Branch" />
          <input className="rounded-full border border-brand-line px-6 py-4 outline-none" defaultValue="Main Airport Road, Gilgit" />
          <input className="rounded-full border border-brand-line px-6 py-4 outline-none" defaultValue="+92 345 6789123" />
          <button className="w-fit rounded-full bg-brand-orange px-8 py-4 font-bold text-white">Save Settings</button>
        </div>
      </section>
    </DashboardShell>
  );
}

