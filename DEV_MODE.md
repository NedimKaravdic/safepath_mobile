# Development Mode Authentication

## Overview

The app is now configured for **Development Mode** authentication, which allows you to test login functionality without needing an SMS provider. This matches the web app's dev mode behavior.

## How It Works

### Phone Login (Dev Mode)

1. Enter a phone number with country code (e.g., `+15551234567`)
2. Tap "Send OTP"
3. A message will appear: "Dev Mode: Use code 123456 to sign in"
4. Enter the OTP code: **123456**
5. Tap "Verify OTP"
6. You'll be logged in automatically

### Behind the Scenes - Deterministic Credentials

The app creates a **unique dev account** for each phone number:

**Example 1:** Phone `+15551234567`

- Email: `5551234567@dev.safepath.local`
- Password: `dev-+15551234567`

**Example 2:** Phone `+14165551234`

- Email: `4165551234@dev.safepath.local`
- Password: `dev-+14165551234`

**How it works:**

1. Extract country code (e.g., `+1`)
2. Remove non-digit characters from phone number
3. Email = `{phone_digits}@dev.safepath.local`
4. Password = `dev-{country_code}{phone_digits}`

### First-Time vs Returning Users

- **First login:** App creates a new account with `signUp()`
- **Subsequent logins:** App signs in with existing account using `signInWithPassword()`
- This matches the web app's behavior exactly

## UI Features

- **Dev Mode Indicator**: "Development Mode - Use OTP: 123456" shown at the top
- **Helper Text**: "Include country code (e.g., +1 for US)"
- **OTP Helper Text**: Reminds you to use 123456
- **Auto-Fill Button**: Click the paste icon to automatically fill in 123456
- **Color-Coded Messages**: Orange notifications indicate dev mode

## Quick Test Flow

### Option 1: Phone Login

1. Run the app: `flutter run`
2. Enter phone number: `+15551234567`
3. Tap "Send OTP"
4. Click the paste icon 📋 or type: `123456`
5. Tap "Verify OTP"
6. ✅ Account created/logged in!

### Option 2: Direct Email Login

1. Tap "Use Email Login (Dev Mode)"
2. Tap "Fill Dev Credentials" (uses +15551234567 example)
3. Tap "Sign In"
4. ✅ Logged in!

## Testing Multiple Accounts

You can test with different phone numbers - each creates a unique account:

- `+15551111111` → `5551111111@dev.safepath.local` / `dev-+15551111111`
- `+15552222222` → `5552222222@dev.safepath.local` / `dev-+15552222222`
- `+14165551234` → `4165551234@dev.safepath.local` / `dev-+14165551234`

## Matching Web App Behavior

This implementation exactly matches the web app:

```typescript
// Web app code
const normalized = phoneNumber.replace(/[^0-9]/g, "");
const devEmail = `${normalized}@dev.safepath.local`;
const devPassword = `dev-${countryCode}${normalized}`;

// Try sign in first, then sign up if needed
```

```dart
// Flutter app code (same logic)
final normalized = number.replaceAll(RegExp(r'[^0-9]'), '');
final devEmail = '$normalized@dev.safepath.local';
final devPassword = 'dev-$countryCode$normalized';

// Try signInWithPassword first, then signUp if needed
```

## Code Changes

### `lib/services/auth_service.dart`

- `sendOtpToPhone()`: Simulates sending OTP (no actual SMS)
- `verifyOtp()`: Checks if code is 123456, then signs in with dev credentials

### `lib/screens/phone_login_screen.dart`

- Added dev mode indicator
- Shows helpful hint messages
- Added auto-fill button for OTP
- Color-coded feedback

## Production Setup

When you're ready for production with real SMS:

1. Configure SMS provider in Supabase dashboard
2. Update `sendOtpToPhone()` to use real Supabase OTP
3. Update `verifyOtp()` to use real Supabase verification
4. Remove dev mode UI indicators

## Benefits

✅ No SMS provider needed for development
✅ Fast testing without waiting for SMS
✅ No SMS costs during development
✅ Same authentication flow as production
✅ Easy to test multiple times
✅ Works offline (no external dependencies)

---

**Note**: This is a development-only configuration. For production, implement proper SMS OTP verification.
