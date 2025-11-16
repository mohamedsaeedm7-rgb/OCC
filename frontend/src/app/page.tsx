'use client';

import { useRouter } from 'next/navigation';
import { useEffect } from 'react';

export default function Home() {
  const router = useRouter();

  useEffect(() => {
    // Redirect to OCC dashboard
    router.push('/occ');
  }, [router]);

  return (
    <div className="flex min-h-screen items-center justify-center">
      <div className="text-center">
        <h1 className="text-2xl font-semibold">OCC-CMS Platform</h1>
        <p className="mt-2 text-muted-foreground">Redirecting to OCC...</p>
      </div>
    </div>
  );
}
