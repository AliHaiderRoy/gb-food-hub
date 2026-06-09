import { ToastProvider } from "@/components/toast-provider";
import { ToastViewport } from "@/components/toast-viewport";
import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "GB FoodHub",
  description: "Food ordering, restaurant dashboard, admin panel, and POS for Gilgit Baltistan.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>
        <ToastProvider>
          {children}
          <ToastViewport />
        </ToastProvider>
      </body>
    </html>
  );
}
