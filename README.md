# SamplePOSApp

SwiftUI demo **point-of-sale** app: browse a sample menu, add items to a cart, check out with **Adyen POS Mobile (TEST)** via **Tap to Pay on iPhone** or an **NYC1 card reader**. Card reader pairing lives under **Settings**, not on the main POS flow.

## Requirements

- Xcode 15+ (iOS 17+ deployment target)
- Apple Developer account with **Tap to Pay on iPhone** entitlement for on-device Tap to Pay
- **Backend** that implements Adyen **POST /sessions** (or equivalent) for the SDK registration flow — the app only calls **your** URL, never Adyen directly from the device for session creation
- Access to Adyen’s **TEST** POS Mobile SDK binaries (SwiftPM resolves `AdyenPOSPackage`). If package resolution fails with **401** on the Adyen CDN, confirm your network and Adyen TEST SDK access per [Adyen’s iOS POS docs](https://docs.adyen.com/point-of-sale/ipp-mobile/)

## Clone and run

1. Open `SamplePOSApp.xcodeproj` in Xcode.
2. Wait for Swift Package Manager to resolve **AdyenPOSPackage** (local) and **TerminalAPIKit** (remote).
3. Set your **team** and a unique **bundle ID** in the SamplePOSApp target (Signing & Capabilities).
4. In the app **Settings** tab, enter your **Sessions API URL** (HTTPS). The app sends:

   ```http
   POST <your-url>
   Content-Type: application/json

   {"setupToken":"<token from SDK>"}
   ```

   Your server should call Adyen’s `/sessions` and return JSON:

   ```json
   { "sdkData": "<value from Adyen>" }
   ```

   Adjust the app’s `POSPaymentService` if your API shape differs.

5. Optional: enable **Warm up SDK on launch** to reduce latency before the first Tap to Pay transaction.
6. For **card reader**: open **Settings → Card reader device management**, pair your NYC1 reader, then at checkout choose **Card reader**.

## Project layout

| Area | Description |
|------|-------------|
| `App/` | Entry point, `AppSettings` (UserDefaults) |
| `Models/` | `Product`, `CartStore` |
| `Services/` | `POSPaymentService` — Terminal API payment request + `PaymentServiceDelegate` |
| `Features/Catalog` | Menu grid |
| `Features/Cart` | Line items, quantities, checkout entry |
| `Features/Checkout` | Total, Tap to Pay vs reader, pay action |
| `Features/Settings` | Backend URL, currency, warm-up, `DeviceManagementView` |
| `AdyenPOSPackage/` | Local SPM wrapper for Adyen TEST xcframeworks (version pinned in `Package.swift`) |

## Push to your public repository

This folder is intended to be the **root** of a new git repo:

```bash
cd SamplePOSApp
git init
git add .
git commit -m "Initial SamplePOSApp"
git remote add origin <your-public-repo-url>
git push -u origin main
```

## Disclaimer

Sample code only. **TEST environment.** Not production-ready. You are responsible for PCI scope, backend security, and Adyen contract terms.
