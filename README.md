# Portfolio — Netlify + Supabase Cloud Admin

## A. Publish with Netlify (laptop)
1. Extract this ZIP. Keep `index.html`, `admin.html`, `netlify.toml`, `supabase-config.js`, `supabase-setup.sql`, `README.md`, and the `netlify/` folder together.
2. Create a GitHub repository and upload the extracted files (not the ZIP itself).
3. In Netlify choose **Add new project / Add new app → Import an existing project → GitHub**, select the repository, leave Build command blank, set Publish directory to `.` and deploy.

## B. Create Supabase
1. Create a project at https://supabase.com.
2. Open **SQL Editor → New query**, paste all of `supabase-setup.sql`, and Run.
3. Open **Authentication → Users → Add user**, create your private admin email/password. Confirm the user if the dashboard offers that option.
4. Copy that user's UUID from Authentication → Users. Open SQL Editor and run: `insert into public.portfolio_admins (user_id) values ('PASTE-USER-UUID-HERE');`
5. Open Project Settings → API (or API Keys). Copy the Project URL and the **Publishable key** (legacy `anon` key is also supported).
6. Edit `supabase-config.js` locally and replace the two placeholder values. Do not use a `service_role` or Secret key. Commit and push this change to GitHub; Netlify will redeploy.

## C. Use the Cloud Admin
- Open `https://YOUR-SITE.netlify.app/admin.html` and sign in with the Supabase admin email/password.
- Profile content, projects, skills, job categories and album data are saved to the `portfolio_content` cloud record. Uploaded images go to the `portfolio-media` Storage bucket.
- The public website reads the same cloud record. Refresh the site after editing to see the latest content.

## D. Existing Netlify lead notifications
In Netlify → Site configuration → Environment variables, set `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`, and optionally `GOOGLE_APPS_SCRIPT_URL` as described in the original lead function. Redeploy after changing variables. Never put bot tokens in browser files.

## Security notes
- `supabase-config.js` contains only the Project URL and Publishable/anon key; these are public browser credentials. Security depends on the included Row Level Security policies and the `portfolio_admins` allowlist.
- Never expose the Supabase `service_role` or Secret key.
- Use a strong, unique admin password and keep it private. Do not enable public sign-ups.
- This package stores the portfolio content in one JSONB record for straightforward editing. For a larger site, normalize projects/gallery into separate tables later.
- Test with a private/incognito browser: public visitors should see the site but must not be able to write to the database or upload/delete images.
