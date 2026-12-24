# Sognare Log Book

Production log for Sognare chocolates: product, manufacturing date, tempering date, lot no., expiry, encoder sign and supervisor sign. The lot no. and expiry fill in on their own from the two dates.

## Install it

Open https://logbook.sognarechocolates.com in Chrome or Edge (computer) or Chrome/Safari (phone), then choose **Install app** or **Add to Home Screen**. It opens like a normal app and works without internet after the first visit.

## Lot no. and expiry

Expiry is 1 year minus 1 day from the tempering date: tempered 12/18/2026 expires 12/17/2027. A 02/29 tempering date expires on 02/28 of the next year.

Made 09/09/2026 gives **I-20960927** (the tempering date doesn't change the lot no.):

| Part | Meaning |
|---|---|
| I | Month made, A for January to L for December |
| 2 | Tens digit of the year made (2026 gives 2, 2030 gives 3) |
| 09 | Day made |
| 6 | Last digit of the year made |
| 09 | Month made (one year on, same month) |
| 27 | Year made plus 1 |

Several products made the same day share the base lot no. The first product keeps it as is (**I-20960927**); every other product made that day gets the next number on the end: **I-20960927-2**, **I-20960927-3**. Entering the same product again that day reuses its lot and shows a warning, since it's probably a double entry. The log, printout and log file list each day's lots in order (base, -2, -3). Search the base lot no. to list every product of that day.

## First time on the tablet

1. Press **Signatures** and add each encoder and supervisor once: name, role, an optional 4 to 6 number PIN, and their signature.
2. Press **Log file** and save a file such as `Sognare Log Book.csv` in Documents or Downloads. From then on every save, sign, unlock and delete rewrites that file, so it always holds the whole log (oldest first). It opens in Excel or Google Sheets. If the browser asks again for permission, tap **Log file** to allow it. Needs Chrome or Edge (Android tablets need Chrome 132 or newer); Safari on iPad can't keep a log file, so use Export to Excel there.

## Using it

1. Tap a saved product (or type a new one; it is added to the saved products when the entry is saved), check both dates, pick the encoder, type their PIN if they have one, and press **Save entry**. Pick "Someone else" to type a name and sign by hand.
2. The supervisor presses **Sign** on the entry, picks their name (and PIN) and presses **Sign entry**. The entry locks once signed.
3. To change a signed entry, press **Unlock** first. The supervisor then signs again.

## Print, Excel and backups

- **Print** gives an A4 landscape page with both signatures and a "Reviewed by" line, for the entries on screen (filter by month first for a monthly sheet). Choose "Save as PDF" in the print box for a PDF.
- **Export to Excel** saves a .csv.
- **Back up** saves everything, signatures included, as a .json file. **Restore** loads a backup, on this device or another one.

## Where the data is

Entries are always saved on the device first, so the app works without internet.

**Sync:** no email or password. On a new tablet or phone, press **Sync**, type a name for the device (like "Kitchen tablet") and press **Register this device**. It shows a 4-letter code. On any device that already syncs, open **Sync**: the new device is listed with its code. Check the codes match and press **Approve**. The Sync button shows "(1 waiting)" when a device is asking. **Remove** takes a device off; **Forget this device** takes the device you're holding off.

Entries, saved signatures and product presets then sync through the Sognare Supabase project (tables `lb_entries`, `lb_people`, `lb_products`) with every approved device, every 30 seconds and right after each change. Offline changes wait and go up when the device is back online. If two devices change the same entry, the later change wins. Deleted entries are marked deleted, never erased, so the delete reaches every device.

Each device signs in as its own anonymous Supabase user (Authentication, Sign In / Providers: "Allow anonymous sign-ins" and "Allow new users to sign up" are on). The database rules let a device read or write the log only once its row in `lb_devices` is approved, and only an approved device can approve another. **Roles:** each approved device is a *supervisor* device or an *employee* device. Employee devices add, edit and delete unsigned entries. Only a supervisor device signs as supervisor, unlocks signed entries, and approves, removes or changes devices. A new device always joins as an employee. To hand the supervisor role to a new phone: on the old supervisor phone, open Sync, press **Make supervisor** on the new phone, then **Make employee** on the old one (or Remove it). The database enforces all of it: `lb_is_supervisor()` decides who can approve and change devices, and the `lb_entries_guard` trigger drops any supervisor sign, unlock or change to a signed entry that comes from an employee device (the device then pulls the true version back).

Clearing the browser's site data loses the device's key, so it has to register again.

The very first device has to be approved in the Supabase SQL editor:
`update public.lb_devices set approved = true, approved_at = now() where code = 'ABCD';`

The database setup is in `supabase/logbook.sql`. Public sign-ups are switched off in the project.

The Back up button still turns dark when a backup is due (every 7 days).

## Sognare Sales

The shop's sales and inventory program is in `sales/` and opens at https://logbook.sognarechocolates.com/sales/. See `sales/README.md`.

## Updating the app

Change the files, bump `CACHE_VERSION` in `service-worker.js`, and push to `main`. GitHub Actions checks the app and only then puts it live.
