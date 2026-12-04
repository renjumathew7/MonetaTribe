MONETATRIBE WINDOWS DESKTOP APP

Build the Windows installer
1. Install Node.js LTS (npm is included with the standard Windows installer).
2. Open PowerShell in this project folder.
3. Run: npm install
4. Run: npm run dist:win
5. Share the generated MonetaTribe Setup 1.1.2.exe with Windows users. The current installer is in `windows-standalone/v1.1.2/`.

Users run the installer once. It creates Start menu and desktop shortcuts, and MonetaTribe opens in its own app window without needing the website address.

The desktop app opens the published MonetaTribe site in its own window, so website updates appear in the Windows app after it reloads. It requires internet access. The Supabase publishable key in supabase-config.js is intended for client apps; never package a service_role or other secret key.

New account confirmation and password-reset emails return to the published public web URL. Users can complete that step in their browser, then open the desktop app and sign in.

The installer is unsigned. Windows may show a publisher verification prompt until Nayron Labs signs the installer with a code-signing certificate.

Before using Chat, run supabase-family-chat-migration.sql in the Supabase Dashboard SQL Editor. To allow editing and deleting your own messages, also run supabase-family-chat-delete-migration.sql. See README-SUPABASE.txt for access and data-retention behavior.
