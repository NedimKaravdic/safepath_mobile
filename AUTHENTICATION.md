# SafePath Mobile - Supabase Authentication

This Flutter app is now integrated with Supabase authentication using the credentials from your Lovable project.

## Features

- **Phone Login (SMS OTP)**: Production-ready phone authentication with SMS verification
- **Email/Password Login**: Development mode authentication for testing
- **Auto-authentication**: Automatically checks and maintains user session
- **Secure Configuration**: Supabase credentials stored in a dedicated config file

## Supabase Configuration

- **Base URL**: `https://ggvinfwbpiujqmvrdiwt.supabase.co`
- **Anon Key**: Configured in `lib/config/supabase_config.dart`

## Project Structure

```
lib/
├── main.dart                          # App entry point with Supabase initialization
├── config/
│   └── supabase_config.dart          # Supabase credentials
├── services/
│   └── auth_service.dart             # Authentication service wrapper
└── screens/
    ├── phone_login_screen.dart       # Phone OTP login UI
    ├── email_login_screen.dart       # Email/password login UI (dev mode)
    └── home_screen.dart              # Home screen after authentication
```

## Authentication Flows

### 1. Phone Login (SMS OTP)

1. User enters phone number with country code (e.g., `+15551234567`)
2. Tap "Send OTP"
3. Enter the 6-digit code received via SMS
4. Tap "Verify OTP"
5. User is authenticated and redirected to home screen

### 2. Email/Password Login (Dev Mode)

1. Navigate to "Use Email Login (Dev Mode)"
2. Tap "Fill Dev Credentials" to auto-fill:
   - Email: `707792946@dev.safepath.local`
   - Password: `dev-+1707792946`
3. Tap "Sign In"
4. User is authenticated and redirected to home screen

## Running the App

```bash
# Install dependencies
flutter pub get

# Run on your preferred platform
flutter run

# Or specific platforms:
flutter run -d chrome          # Web
flutter run -d macos           # macOS
flutter run -d ios             # iOS (requires Mac)
flutter run -d android         # Android
```

## Key Components

### AuthService (`lib/services/auth_service.dart`)

Provides methods for:

- `sendOtpToPhone(phoneNumber)`: Send SMS OTP to phone
- `verifyOtp(phoneNumber, token)`: Verify the OTP code
- `signInWithEmailPassword(email, password)`: Dev mode email login
- `signOut()`: Sign out current user
- `isAuthenticated()`: Check authentication status
- `currentUser`: Get current user details
- `authStateChanges`: Stream of auth state changes

### AuthWrapper (`lib/main.dart`)

- Automatically checks authentication state
- Redirects authenticated users to home screen
- Shows login screen for unauthenticated users

## Important Notes

1. **Phone Format**: Always include country code (e.g., `+1` for US)
2. **SMS OTP**: Requires valid phone number and active SMS service on Supabase
3. **Dev Mode**: Use email/password for testing without SMS costs
4. **Session Persistence**: User sessions are automatically persisted across app restarts
5. **Error Handling**: All authentication errors are caught and displayed to users

## Testing

### Test Phone Login

- Use a real phone number (SMS will be sent)
- Check your phone for the OTP code
- Enter the 6-digit code to authenticate

### Test Email Login (Dev Mode)

- Use the "Fill Dev Credentials" button
- Or manually enter the dev credentials
- This bypasses SMS requirements for testing

## Security

- Anon key is public and safe for client-side use
- All authentication is handled securely by Supabase
- Session tokens are managed automatically by the SDK
- Never commit sensitive credentials to version control

## Next Steps

1. Add user profile management
2. Implement password reset functionality
3. Add social authentication (Google, Apple, etc.)
4. Customize UI to match your brand
5. Add proper error handling and validation
6. Implement deep linking for password reset emails

## Troubleshooting

### OTP Not Received

- Check phone number format (include country code)
- Verify SMS service is configured in Supabase dashboard
- Check Supabase logs for errors

### Email Login Not Working

- Verify the dev account exists in Supabase
- Check email format
- Ensure password is correct

### Build Errors

- Run `flutter clean`
- Run `flutter pub get`
- Restart your IDE
- Check Flutter version compatibility

## Resources

- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth)
- [Flutter Documentation](https://flutter.dev/docs)
