import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "GB FoodHub",
  description: "Food ordering, restaurant dashboard, admin panel, and POS for Gilgit Baltistan."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}

