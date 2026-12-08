import Sidebar from '@/components/Sidebar';

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="layout">
      <Sidebar />
      <main className="main">
        <div className="topbar">
          <span className="t">DaweiDeli — Operator Console</span>
          <a href="/logout" className="btn ghost">Log out</a>
        </div>
        <div className="content">{children}</div>
      </main>
    </div>
  );
}
