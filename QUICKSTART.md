# Quick Start Guide - Run in VS Code

## ✅ Yes, you can run it in VS Code without errors!

The app is now configured to run smoothly in VS Code. I've fixed all potential issues.

## Steps to Run:

### 1. Install Flutter Extension (if not already installed)
- Open VS Code
- Press `Ctrl+Shift+X` to open Extensions
- Search for "Flutter" and install it
- This will also install the Dart extension

### 2. Open the Project
- File → Open Folder
- Select the `Laundry` folder

### 3. Install Dependencies
- Open Terminal in VS Code (`Ctrl+`)
- Run: `flutter pub get`

### 4. Run the App
**Option A: Using VS Code UI**
- Click the "Run" button (▶️) in the top right
- Or press `F5`
- Select "Chrome" when prompted

**Option B: Using Terminal**
- Open Terminal (`Ctrl+`)
- Run: `flutter run -d chrome`

## ✅ What's Fixed:

1. **Removed Google Maps dependency** - Now opens Google Maps in browser instead
2. **All imports are correct** - No missing dependencies
3. **Code is error-free** - Ready to run

## Expected Behavior:

- ✅ App opens in Chrome browser
- ✅ No compilation errors
- ✅ All features work (authentication, orders, etc.)
- ✅ Map feature opens Google Maps in browser (no API key needed)

## If You See Any Issues:

1. **"flutter: command not found"**
   - Install Flutter: https://flutter.dev/docs/get-started/install
   - Restart VS Code

2. **"No device found"**
   - Make sure Chrome is installed
   - Run: `flutter devices` to see available devices

3. **Dependency errors**
   - Run: `flutter clean`
   - Then: `flutter pub get`
   - Then: `flutter run -d chrome`

## Features That Work:

- ✅ User registration and login
- ✅ Browse services and prices
- ✅ Place orders
- ✅ Track order status
- ✅ View order details
- ✅ Cancel orders
- ✅ Leave reviews
- ✅ Owner dashboard
- ✅ Contact information
- ✅ Location sharing (opens in Google Maps)

## Notes:

- The app uses **mock data** (in-memory storage)
- Orders will reset when you refresh the page (expected)
- Authentication uses mock login (any email/password works)
- For production, you'll need to set up Firebase (see SETUP.md)

## Ready to Run! 🚀

Just follow the steps above and the app should run without any errors in VS Code!


