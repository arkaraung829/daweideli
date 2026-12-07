import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'DaweiDeli Admin',
  description: 'Operator dashboard for DaweiDeli',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
