import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Static export for Firebase Hosting: the dashboard is an authenticated SPA
  // that reads Firestore/Auth/Storage directly from the browser.
  output: "export",
  turbopack: {
    root: __dirname,
  },
};

export default nextConfig;
