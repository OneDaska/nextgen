# NextGen Dashboard

Production: https://nextgen.laineworkflow.online/nextgen.html

Hostinger deploys OneDaska/nextgen main. Use Node 24, pnpm install --frozen-lockfile, pnpm build and pnpm start. Next.js builds with Webpack for Hostinger compatibility. SQL and database migrations are managed separately and must not run during deployment.

All nine functions have five official KPIs. Assigned contributors read all active team results and reports, and edit only their own function. Agreed technology milestones still require administrator scoring setup. Prince’s Prospect Engagement KPI measures the percentage of his agreed monthly qualified prospect engagement target achieved, with a 90% threshold for full KPI credit.

## Security

- Sign-in and refresh tokens use host-only, Secure, HttpOnly, SameSite=Strict session cookies. Page JavaScript receives user details only. Existing browser tokens are discarded at upgrade; users sign in again.
- The backend proxy permits only the dashboard's fixed operations and checks request origin. Supabase independently enforces database roles and row-level security.
- Administrators must enroll a TOTP authenticator and verify it before accessing data. AAL2 and an active session are enforced by database access rules. Contributors retain their own function write scope.
- Existing shared temporary passwords are retired for accounts that had not completed setup. Use Set or reset my password from the sign-in page. Recovery email delivery and Auth redirect configuration require an operational email provider and production allowlist.
- Dashboard CSP blocks inline scripts, third-party connections, frames and plugins. Security headers prohibit framing and browser MIME sniffing.
- Files: PNG, PDF, DOC, DOCX and XLSX, maximum 1,000,000 bytes. Validated by the trusted nextgen-evidence Edge Function, with database-level quotas. Direct client file insertion and raw file-content selection are denied. Document links remain owner/admin scoped.
- Uploaded files are quarantined until a scanner returns a clean verdict for their SHA-256 digest. Pending and rejected files cannot be downloaded, even by administrators. This is separate from verification of the claimed KPI achievement.
- Limits: 20 attachments per KPI/month; 50 attachments per uploader/hour; 100 MB per uploader and 500 MB per workspace. Limits are serialized and include pending files. Plan retention/capacity before these limits are reached.

## Malware scanner configuration

The Supabase Edge Function needs EVIDENCE_SCANNER_URL and EVIDENCE_SCANNER_TOKEN, configured as server secrets. The scanner must accept an authenticated HTTPS POST of raw bytes with X-Content-SHA256, scan using an up-to-date malware engine, and return JSON with matching sha256 and status clean or infected. Never configure an endpoint that merely echoes a clean result. A missing, failing or mismatched scanner keeps the file quarantined. Pending files can be rescanned through their authenticated download endpoint once the scanner is configured. No third-party scanning subscription is assumed or purchased by this application.

Run pnpm test and pnpm build before publishing. Edge source is under supabase/functions/nextgen-evidence; deploy it separately with its internal user authentication enabled. No service-role key belongs in the repository or browser.

## Monthly scoring

Each function has five equally weighted KPIs. Each target met contributes 20 percentage points, and a missed target earns zero credit. Higher-is-better metrics require actual ≥ target, and lower-is-better metrics require actual ≤ target. Function cards show targets achieved (count and percentage) separately from KPIs updated (saved numeric actuals, including zero and missed targets). The team score averages all nine functions. Unreported and unconfigured KPIs contribute zero to monthly totals; individual entries keep Not reported or Scoring setup required labels. Reporting completion is displayed separately. Scores display up to one decimal place. Existing records are recalculated at display time without rewriting saved actuals or targets.

## Approved 48-hour setup invitations

Janet and Lawrencia can use individually issued, high-entropy, one-use setup invitations valid for exactly 48 hours from issuance. Only SHA-256 invitation digests are stored in a private, RLS-protected table. A service-only database function atomically checks expiry, use status, the pending-password flag and approved contributor identity before issuing a normal short-lived Auth recovery session. Tokens are consumed only after the member presses Continue, protecting against link previews. Normal Auth email expiry is unchanged. Page JavaScript receives user details only; tokens stay in Secure HttpOnly cookies. After setup the member signs in normally with email and password.

Members can remove their own mistakenly uploaded files or links from an active KPI in their assigned function. A confirmation precedes permanent removal. Database ownership and function-scope policies enforce removal. The backend accepts only single-ID deletion requests and returns IDs only.

KPI updates support N/A with a required reason. A valid N/A counts toward reporting completion, earns zero achievement points and retains the fixed five-KPI denominator. Saving a numeric result clears N/A. Contributors use the scoped nextgen_launch_save_na RPC with the same session, function and version checks as numeric saves.

Seasonal appearance defaults to Automatic: Christmas during December in Africa/Accra, Standard otherwise. Each device can choose Automatic, Christmas or Standard above the dashboard. This appearance preference is separate from shared KPI data. Decorations honour reduced-motion preferences and the seasonal banner is hidden for sign-in and printing.
