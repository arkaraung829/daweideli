'use client';
import Link from 'next/link';
import { usePathname } from 'next/navigation';

const nav: [string, string][] = [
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

export default function Sidebar() {
  const path = usePathname();
  return (
    <aside className="side">
      <div className="brand">📦 DaweiDeli</div>
      {nav.map(([href, label]) => {
        const active =
          href === '/dashboard' ? path === href : path.startsWith(href);
        return (
          <Link
            key={href}
            href={href}
            style={
              active
                ? { background: 'rgba(255,255,255,.16)', color: '#fff' }
                : undefined
            }
          >
            {label}
          </Link>
        );
      })}
    </aside>
  );
}
