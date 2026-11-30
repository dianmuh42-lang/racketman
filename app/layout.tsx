import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "RACKETMAN | Repair. Tune. Play Better.",
  description: "Professional padel racket repair, restoration and performance tuning. Give your racket another game.",
  icons: {
    icon: "/favicon.svg",
    shortcut: "/favicon.svg",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className="antialiased">{children}</body>
    </html>
  );
}
