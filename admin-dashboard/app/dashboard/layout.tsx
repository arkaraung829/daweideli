import Link from 'next/link';

const nav = [
  ['/dashboard', '📊 Dashboard'],
  ['/dashboard/orders', '📋 Orders'],
  ['/dashboard/drivers', '🏍 Drivers & KYC'],
  ['/dashboard/pricing', '💲 Pricing'],
];

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="layout">
      <aside className="side">
        <div className="brand">📦 DaweiDeli</div>
        {nav.map(([href, label]) => (
          <Link key={href} href={href}>
            {label}
          </Link>
        ))}
      </aside>
      <main className="main">{children}</main>
    </div>
  );
}
