"use client";

import { createClient } from "@/lib/supabase";
import { ArrowRight, Lock, Mail } from "lucide-react";
import { useRouter } from "next/navigation";
import { FormEvent, useState } from "react";

export function LoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setLoading(true);

    const supabase = createClient();
    const { data, error: signInError } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    if (signInError) {
      setError(signInError.message);
      setLoading(false);
      return;
    }

    const { data: profile } = await supabase
      .from("profiles")
      .select("role")
      .eq("id", data.user.id)
      .single();

    if (profile?.role === "admin" || profile?.role === "super_admin") {
      router.push("/admin");
    } else {
      router.push("/dashboard");
    }

    router.refresh();
  }

  return (
    <form className="card p-8" onSubmit={handleSubmit}>
      <h2 className="text-3xl font-black">Welcome Back</h2>
      <p className="mt-2 text-brand-cocoa">Login to manage local food orders.</p>

      <label className="mt-8 block text-sm font-bold" htmlFor="email">
        Email Address
      </label>
      <div className="mt-2 flex items-center gap-3 border bg-[#f0f0f2] px-4 py-4">
        <Mail size={20} />
        <input
          id="email"
          className="w-full bg-transparent outline-none"
          placeholder="name@example.com"
          type="email"
          autoComplete="email"
          required
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
      </div>

      <label className="mt-5 block text-sm font-bold" htmlFor="password">
        Password
      </label>
      <div className="mt-2 flex items-center gap-3 border bg-[#f0f0f2] px-4 py-4">
        <Lock size={20} />
        <input
          id="password"
          className="w-full bg-transparent outline-none"
          placeholder="••••••••"
          type="password"
          autoComplete="current-password"
          required
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
      </div>

      {error ? <p className="mt-4 text-sm font-medium text-red-600">{error}</p> : null}

      <button
        type="submit"
        disabled={loading}
        className="mt-7 flex h-16 w-full items-center justify-center gap-2 rounded-full bg-brand-orange font-bold text-white shadow-soft disabled:opacity-70"
      >
        {loading ? "Logging in..." : "Login"} <ArrowRight size={18} />
      </button>
    </form>
  );
}
