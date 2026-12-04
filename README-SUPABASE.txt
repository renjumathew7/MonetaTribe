MonetaTribe - Supabase Edition

Files:
- index.html
- style.css
- script.js
- supabase-config.js

Important:
The HTML loads the Supabase JavaScript v2 library first, then the public project configuration, then script.js.
The browser uses only the Supabase Project URL and Publishable key. Never put a Secret/service_role key in browser code.

Family profiles:
Before using Create a Family or Join a Family, run `supabase-family-migration.sql` once in the Supabase Dashboard SQL Editor. It creates the family/membership tables, secure RPC functions, and shared-budget row access policies. Run `supabase-family-members-migration.sql` as well to enable the Profile member list, Admin restrictions, and Exit Family. Run `supabase-delete-family-migration.sql` to install the Admin-only Delete Family action. These migrations define database behavior; they do not delete budget rows when run. Family members have full access until the Admin restricts them; restricted members can view budgets and add expense transactions only. Confirming Delete Family in the app permanently removes that family's shared budgets, pockets, and transactions; personal budgets remain. Each account can belong to one family at a time. Family invite codes are six digits and remain with the family unless the family is deleted.

Family Chat:
After the family and family-members migrations, run `supabase-family-chat-migration.sql` once in the Supabase Dashboard SQL Editor. It creates an RLS-protected messages table and enables Realtime for family chat. Current family members, including restricted members, can read and send text messages. Messages remain visible to other members if someone leaves; deleting the family deletes its chat messages through the family foreign key cascade.

To let a user edit or delete their own chat messages, run `supabase-family-chat-delete-migration.sql` after the chat migration. It grants access only to update message bodies or delete messages belonging to that sender while they remain a member of that family. Running the migration does not delete existing messages or budget data.

Run locally:
1. Extract the whole ZIP to a folder.
2. Open that folder in VS Code.
3. Start Live Server from index.html.
4. Log in using your confirmed Supabase email and password.

The Supabase JavaScript library is loaded from jsDelivr, so an internet connection is required.

Pocket icons:
Run supabase-pocket-icons-migration.sql once in the Supabase Dashboard SQL Editor to add the Pocket icon field. This is an additive change and keeps existing budgets, Pockets, and transactions. The app uses it to persist the selected icon for Personal and Family budgets.

Family constraint fix & Realtime sync:
Run supabase-family-fix-constraints-migration.sql once in the Supabase Dashboard SQL Editor. This drops the legacy composite foreign key constraint (envelopes_budget_id_user_id_fkey) that caused foreign key errors when other family members saved shared budgets, and enables Supabase Realtime for instant multi-device transaction updates.
