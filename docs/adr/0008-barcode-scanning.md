# ADR 0008: Barcodes read on the phone, matched to the user's own foods

- Status: accepted
- Date: 24 Dec 2026
- Context: FR-LOG-13, "The user can scan a packaged food's barcode on the phone,
  offline, to find a food they saved before."

## Decisions

1. **Local only.** A scan looks in the phone's own database. A new barcode is set up
   once: add the food from its label, or pick a food saved before.
2. **`mobile_scanner` with Google's ML Kit reader built into the app.** It works offline
   from the first scan. It's free, with no account, key or scan limit.
3. **Barcodes have a table of their own** (`food_barcodes`, schema 9), with the barcode as
   the primary key. A food can have several (a single bar and its box), and the database
   itself guarantees a barcode opens only one food. A column on `foods` could do neither.
4. **One stored form: 13 digits.** The same pack can be read as a 12-digit UPC-A or as an
   EAN-13 starting with 0. Shorter codes get zeros in front and UPC-E is expanded, so
   both reads find the same food. The check digit is verified, which drops misreads.
5. **A frame counts only when one product is in view.** With two packs side by side the
   camera keeps looking instead of guessing.
6. **A wrong match can be fixed where it's seen.** The amount sheet has "Wrong Food?"
   after a scan.
7. **The camera sits behind an interface** (`BarcodeCamera`), so the whole flow is tested
   without a phone. Only the thin `mobile_scanner` wrapper isn't.

## Options not taken

- **The reader downloaded by Google Play Services:** about 0.6 MB, by its
  README, but the first scan would need internet.
- **`flutter_zxing`:** open source with no Google code, but much less used, and it brings
  more packages.
- **Open Food Facts lookup:** a possible second step. A 100-product sample of its
  Malaysian products had full nutrition for 63, and the site often returned errors, so
  it can only be an extra on top of this.

## Consequences

- **The dev APK grew from 26.2 to 42.2 MB.** The reader brings native code for three
  processor types, and all three are packed even into an arm64 build. About 9 of the
  16 MB is for types an arm64 phone never uses, so an arm64-only package would win that
  back.
- The app now declares the **camera permission**. Android then also asks for it before a
  label or meal photo, which used to open the camera app without asking. Someone who
  refuses can still choose photos from the gallery, and the message says so.
- ML Kit reads barcodes on the phone, but it sends Google **diagnostics** such as the phone
  model, app version, speed and errors
  ([what it collects](https://developers.google.com/ml-kit/android-data-disclosure)). The
  privacy policy has to say so before this ships.
- Supermarket labels for weighed items (codes starting with 2) can contain the weight or
  price, so each pack may count as a new barcode.
- A phone on schema 9 can't go back to an older version of the app.
