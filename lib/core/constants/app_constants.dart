// ─────────────────────────────────────────────────────────────────────────────
// Kite Connect Personal API Credentials
// Get yours at: https://developers.kite.trade/apps
//
// Redirect URL to set in Kite Developer Console:
//   https://YOUR_GITHUB_USERNAME.github.io/kite-callback/
//
// Replace YOUR_GITHUB_USERNAME below with your actual GitHub username.
// ─────────────────────────────────────────────────────────────────────────────
const String kKiteApiKey = 'sr3m3y4gbtxy3z0z';
const String kKiteApiSecret = 'y5wzwddritwfgadwlxxpgfmhffc5nuvy';

// Your GitHub Pages redirect URL — update with your GitHub username
const String kKiteRedirectUrl = 'https://manishAnaya.github.io/kite-callback/';

// Kite API base URLs (do not change)
const String kKiteBaseUrl = 'https://api.kite.trade';
const String kKiteLoginUrl = 'https://kite.zerodha.com/connect/login';

// Deep link scheme — must match AndroidManifest.xml and Info.plist
const String kDeepLinkScheme = 'kiteportfolio';
const String kDeepLinkHost = 'callback';

// Claude AI (optional — for AI Analysis feature)
// ⚠️ In production, proxy this through a backend — never ship raw API keys
const String kClaudeApiKey = 'YOUR_CLAUDE_API_KEY';
const String kClaudeModel = 'claude-sonnet-4-20250514';
const int kClaudeMaxTokens = 1000;

// Kite API version
const String kKiteApiVersion = '3';
