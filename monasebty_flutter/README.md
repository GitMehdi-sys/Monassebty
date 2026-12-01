# Monasebty Flutter Client

Complete Flutter application for **Monasebty (مناسبتي)** — the wedding planning & vendor marketplace platform — built with Material 3, multilingual EN / FR / AR (RTL) support, local Laayoune beta fallback, and full integration with the Node.js/Express `backend/`.

## Connecting to the Backend

1. Start the backend server from the repository root:
   ```bash
   cd ../backend
   # Configure .env (PORT=5000, FRONTEND_URL=http://localhost:5173, MONGO_URI=..., JWT_SECRET=...)
   npm run dev
   ```
2. Run the Flutter app (Linux desktop, Chrome web, Android, or iOS):
   ```bash
   flutter pub get
   flutter run -d linux   # or -d chrome / mobile device
   ```
3. **Server Settings**: Tap the **API Live / Beta / Offline** pill in the app header to configure:
   - **Backend Base URL**: defaults to `http://localhost:5000` (set to `http://10.0.2.2:5000` on Android emulator or your machine's LAN IP on physical devices).
   - **Trusted Origin Header**: defaults to `http://localhost:5173` to match `backend/.env` `FRONTEND_URL` for `requireTrustedOrigin`.
   - **HTTP-only Cookie Persistence**: Handled automatically via `dio` + `PersistCookieJar` (`cookie_jar` / `dio_cookie_manager`) on native platforms and `withCredentials: true` on Web.

## Implemented Features & Endpoints

- **Public Discovery (`/api/public/*`)**: Home hero, 7s auto-rotating spotlight carousel, category discovery, search & trending chips, multi-filter paginated catalog (category, city, budget range, refund policy, deals), service details & packages, WhatsApp availability inquiries, wedding card details, interactive **Card Studio** (`/api/public/card/:id/edit`), contact inquiry form (`/api/public/contact`), and persistent wedding assistant chatbot (`/api/public/chatbot`).
- **Authentication (`/users/*`, `/vendor/*`, `/admins/*`, `/auth/*`)**:
  - Couple Sign In & Sign Up with 6-digit phone OTP verification
  - Vendor Login, Forgot Password OTP/Reset, and Multi-step Vendor Registration (category, details, brand icon upload `< 250KB`, OTP)
  - Admin Login & Password Reset
- **Couple Dashboard (`/dashboard/user/*`)**: Overview KPIs, Wedding Budget Estimator drawer/sheet + Convert to Bookings, Bookings list + cancel/WhatsApp, and verified star Reviews.
- **Vendor Dashboard (`/vendor/dashboard/*` & `/vendor/*`)**: Stats & earnings, Services CRUD (multi-photo upload, packages builder, working schedule, category specs), Card Templates CRUD, and Bookings status management (`confirmed`, `completed`, `canceled`).
- **Admin Control Panel (`/dashboard/admin/*` & `/admins/*`)**: Platform KPIs, Vendor onboarding approval/rejection, Services & Cards moderation (approve, reject, revert), Bookings cancellation, Review moderation, and User block/unblock.
