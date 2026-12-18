# Sognare Log Book

Production log for Sognare chocolates: product, manufacturing date, tempering date, lot no., expiry, encoder sign and supervisor sign. The lot no. and expiry fill in on their own from the two dates.

## Install it

Open the site in Chrome or Edge (computer) or Chrome/Safari (phone), then choose **Install app** or **Add to Home Screen**. It opens like a normal app and works without internet after the first visit.

## Lot no. and expiry

Expiry is 1 year minus 1 day from the tempering date: tempered 12/18/2026 expires 12/17/2027. A 02/29 tempering date expires on 02/28 of the next year.

Made 12/15/2026 and tempered 12/18/2026 gives **L-21561227**:

| Part | Meaning |
|---|---|
| L | Month made, A for January to L for December |
| 2 | Tens digit of the year made (2026 gives 2, 2030 gives 3) |
| 15 | Day made |
| 6 | Last digit of the year made |
| 12 | Month of expiry |
| 27 | Year of expiry |

## Using it

1. Type the product, both dates and the encoder name. The encoder signs in the box and presses **Save entry**.
2. The supervisor presses **Sign** on the entry, types a name and signs. The entry locks once signed.
3. To change a signed entry, press **Unlock** first. The supervisor then signs again.

## Print, Excel and backups

- **Print** gives an A4 landscape page with both signatures and a "Reviewed by" line, for the entries on screen (filter by month first for a monthly sheet). Choose "Save as PDF" in the print box for a PDF.
- **Export to Excel** saves a .csv.
- **Back up** saves everything, signatures included, as a .json file. **Restore** loads a backup, on this device or another one.

## Where the data is

Entries are saved on the device the app is used on, not on GitHub and not online. Clearing the browser's site data or uninstalling the app deletes them. The Back up button turns dark when a backup is due (every 7 days): save the file to Google Drive.

## Updating the app

Change the files, bump `CACHE_VERSION` in `service-worker.js`, and push to `main`. GitHub Actions checks the app and only then puts it live.
