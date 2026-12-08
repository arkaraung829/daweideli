import Link from 'next/link';

const nav = [
  ['/dashboard', '📊 Dashboard'],
  ['/dashboard/dispatch', '🗺 Live dispatch'],
  ['/dashboard/orders', '📋 Orders'],
  ['/dashboard/drivers', '🏍 Drivers & KYC'],
  ['/dashboard/customers', '👤 Customers'],
  ['/dashboard/disputes', '⚠️ Disputes'],
  ['/dashboard/pricing', '💲 Pricing'],
  ['/dashboard/payouts', '💵 Payouts'],
  ['/dashboard/promotions', '🎟 Promotions'],
  ['/dashboard/reports', '📈 Reports'],
  ['/dashboard/announcements', '📢 Announcements'],
  ['/dashboard/settings', '⚙️ Settings'],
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
