# Sognare Sales

Scan products on the shop tablet, total the sale and check the day's sales and stock.

**Now:** one shop tablet, with Gid checking from a phone. **Likely next:** a second tablet. **Not planned:** card payments, official receipts, several shops.

**Built on:** plain HTML and JavaScript with no build step. Sales are stored on the device (IndexedDB) so selling works without internet. Sync uses the Sognare Supabase project and the Log Book's device approval. The camera reads codes with jsQR 1.4.0 and codes are drawn with qrcode-generator 2.0.4, both in `vendor/`.

## Set up

1. Open https://logbook.sognarechocolates.com/sales/ on the tablet and choose **Add to Home Screen**. Open it from that icon each time.
2. In **Products**, press Edit on each product and type its price. A product without a price can't be sold.
3. Press **Print QR codes** and type how many labels you need for each product. Print the 10% discount code from the same list and keep it at the counter.
4. In **Settings**, set a manager PIN. It locks Day, Products and Settings. Write down the recovery code it shows.

To look at it on the laptop first, open `index.html` in this folder with Chrome. That copy keeps its own sales.

## Each day

1. **Open:** in Day, press **Enter start count** and type how many of each product you have. The numbers already there are what was left the day before. Change only the ones that are wrong.
2. **Sell:** press Start camera, scan a product and tap how many you're selling. Scanning it again adds one more. Scan the 10% code to take 10% off one unit of the highest priced product in the sale. Check the total and press **Finish sale**. If a code won't scan, use **Tap a product instead**.
3. **New stock, damage or free taste:** press **Add or take out** and type the reason.
4. **Close:** press **Count what's left** and type what is on the shelf. Difference shows what is missing (-) or extra (+). Print the day or export it to Excel.

## Wrong sales

A finished sale can't be edited or erased. Press **Void** beside it in Day and type the reason. It leaves the totals, its products go back into stock and the sale stays on the list with the reason. Then ring up the right sale.

## See the day on your phone

1. Run `supabase/sales.sql` once in the Sognare project's SQL editor.
2. Open Sales on the tablet and on the phone. In Settings, type a name for the device and press **Register this device**.
3. On the supervisor's phone, open the Log Book, press **Sync**, find each code and press **Approve**.

Approved devices share products, sales and stock entries every 30 seconds. An approved Sales device can also read the Log Book since both use the same approval. The server refuses any change to a saved sale except voiding it, and refuses every change to a saved stock entry.

The manager PIN works on one device at a time. Set it on each one.

## Backups

**Back up** in Settings saves a .json file with everything. **Restore** adds what a device is missing. Until sync is set up, the tablet holds the only copy. Back up every week.

## Changing the program

Bump `CACHE_VERSION` in `service-worker.js` and add new files to its list. `node --test sales/test/logic.test.js` checks the sums. The files:

| File | Job |
|---|---|
| `js/logic.js` | Totals, discount and stock sums |
| `js/store.js` | Saving, starter products, backup |
| `js/sync.js` | Supabase |
| `js/scan.js` | Camera |
| `js/sell.js`, `js/day.js`, `js/products.js`, `js/settings.js` | One screen each |
| `js/ui.js`, `js/app.js` | Shared pieces, start-up |
