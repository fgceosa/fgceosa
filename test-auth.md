# QoreBit Authentication Integration Test

## What I've Updated

### 1. ✅ Updated AuthService.ts
- Added `apiSignIn` function to handle login with FastAPI OAuth2 format
- Added `apiSignUp` function to handle user registration
- Added `apiTestToken` and `apiGetCurrentUser` functions
- Added proper TypeScript types for backend responses

### 2. ✅ Updated validateCredential.ts
- Replaced mock data with real backend API calls
- Now calls `apiSignIn` to get access token from backend
- Uses `apiTestToken` to validate and get user information
- Transforms backend response to NextAuth format

### 3. ✅ Updated auth.config.ts
- Modified JWT callback to store backend access token
- Updated session callback to include access token for API calls
- Maintains authority/role mapping based on backend `is_superuser` field

### 4. ✅ Updated signup API route
- Updated `/api/auth/sign-up/route.ts` to use real backend
- Added proper error handling for backend responses
- Returns structured response matching frontend expectations

### 5. ✅ Updated backend CORS settings
- Added `http://localhost:3000` to CORS origins for Next.js dev server
- Restarted backend to apply new CORS settings

## Test Credentials

### Existing Admin User (Created by backend init)
- **Email**: admin@example.com
- **Password**: changethis
- **Role**: Admin (is_superuser: true)

### Test User (Created via signup)
- **Email**: test@example.com
- **Password**: testpassword123
- **Role**: User (is_superuser: false)

## Testing Steps

### 1. Test Backend Directly
```bash
# Test login endpoint
curl -X POST "http://localhost:8000/api/v1/login/access-token" \
     -H "Content-Type: application/x-www-form-urlencoded" \
     -d "username=admin@example.com&password=changethis"

# Expected: {"access_token":"...", "token_type":"bearer"}

# Test signup endpoint
curl -X POST "http://localhost:8000/api/v1/users/signup" \
     -H "Content-Type: application/json" \
     -d '{"email":"newuser@example.com","password":"newpassword123","full_name":"New User"}'

# Expected: {"email":"newuser@example.com", "is_active":true, "is_superuser":false, "full_name":"New User", "id":"..."}
```

### 2. Test Frontend
1. **Start Frontend**: Run `./run-frontend-local.sh`
2. **Navigate to**: http://localhost:3000/sign-in
3. **Test Login**: Use admin@example.com / changethis
4. **Test Signup**: Navigate to http://localhost:3000/sign-up
5. **Test Signout**: After successful login, test signout functionality

## Backend API Endpoints Used

- `POST /api/v1/login/access-token` - Login with email/password
- `POST /api/v1/login/test-token` - Validate token and get user info
- `GET /api/v1/users/me` - Get current user information
- `POST /api/v1/users/signup` - Register new user
- `POST /api/v1/password-recovery/{email}` - Password recovery (implemented)
- `POST /api/v1/reset-password/` - Reset password (implemented)

## Expected Flow

### Login Flow
1. User enters credentials in frontend form
2. Redux action calls `onSignInWithCredentials`
3. Server action calls `validateCredential`
4. `validateCredential` calls backend `apiSignIn` (OAuth2 format)
5. Backend returns access token
6. Frontend calls `apiTestToken` to get user info
7. User data stored in NextAuth session with access token
8. User redirected based on role (admin/user)

### Signup Flow
1. User fills signup form
2. Frontend calls `/api/auth/sign-up`
3. API route calls backend `apiSignUp`
4. Backend creates user and returns user data
5. Frontend shows success message
6. User can now login with new credentials

### Signout Flow
1. User clicks signout
2. NextAuth `signOut` function called
3. Session cleared from browser
4. User redirected to login page

## Troubleshooting

### Network Error
- ✅ **Fixed**: Added `http://localhost:3000` to CORS origins
- ✅ **Fixed**: Backend restarted to apply CORS changes

### API Format Issues
- ✅ **Fixed**: Updated login to use OAuth2 form data format
- ✅ **Fixed**: Updated all API calls to match FastAPI expectations

### Token Storage
- ✅ **Fixed**: Backend access token stored in NextAuth JWT
- ✅ **Fixed**: Token available in session for authenticated API calls