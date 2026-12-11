const PRODUCTION_ORIGINS: ReadonlySet<string> = new Set([
  "https://solar-system-3d-viz.web.app",
  "https://solar-system-3d-viz.firebaseapp.com",
]);

/** `flutter run -d chrome` picks a new port each time. */
const LOCAL_ORIGIN = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

/**
 * Browsers always send Origin on these requests; the Android and Windows apps and
 * the weekly live check do not, so a missing one is allowed. This only stops other
 * websites from using the chat. The rate limiter is what protects the quota.
 */
export function isAllowedOrigin(origin: string | null): boolean {
  return origin === null || PRODUCTION_ORIGINS.has(origin) || LOCAL_ORIGIN.test(origin);
}

export function corsHeaders(origin: string | null): Record<string, string> {
  if (origin === null || !isAllowedOrigin(origin)) return { Vary: "Origin" };
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Max-Age": "86400",
    Vary: "Origin",
  };
}
