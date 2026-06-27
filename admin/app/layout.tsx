import type { Metadata } from 'next';
import './globals.css';
import AdminLayout from './admin-layout';

export const metadata: Metadata = {
  title: "Admin — It's in Hà Nội",
  description: 'Admin panel for Hà Nội city guide',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="vi">
      <body>
        <AdminLayout>{children}</AdminLayout>
      </body>
    </html>
  );
}
