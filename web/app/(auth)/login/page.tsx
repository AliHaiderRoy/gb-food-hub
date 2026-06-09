import { ArrowRight, Lock, Mail, Utensils } from "lucide-react";

export default function LoginPage() {
  return (
    <main className="grid min-h-screen place-items-center bg-[#f8f6f4] p-6">
      <section className="w-full max-w-[390px]">
        <div className="mb-8 text-center">
          <div className="mx-auto mb-4 grid h-16 w-16 place-items-center rounded-full bg-brand-orange text-white">
            <Utensils />
          </div>
          <h1 className="text-2xl font-black text-brand-burnt">GB FoodHub</h1>
        </div>
        <form className="card p-8">
          <h2 className="text-3xl font-black">Welcome Back</h2>
          <p className="mt-2 text-brand-cocoa">Login to manage local food orders.</p>
          <label className="mt-8 block text-sm font-bold">Email Address</label>
          <div className="mt-2 flex items-center gap-3 border bg-[#f0f0f2] px-4 py-4">
            <Mail size={20} />
            <input className="w-full bg-transparent outline-none" placeholder="name@example.com" />
          </div>
          <label className="mt-5 block text-sm font-bold">Password</label>
          <div className="mt-2 flex items-center gap-3 border bg-[#f0f0f2] px-4 py-4">
            <Lock size={20} />
            <input className="w-full bg-transparent outline-none" placeholder="••••••••" type="password" />
          </div>
          <button className="mt-7 flex h-16 w-full items-center justify-center gap-2 rounded-full bg-brand-orange font-bold text-white shadow-soft">
            Login <ArrowRight size={18} />
          </button>
        </form>
      </section>
    </main>
  );
}

