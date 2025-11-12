# Running the App in VS Code

## Prerequisites

1. **Install Flutter Extension in VS Code**:
   - Open VS Code
   - Go to Extensions (Ctrl+Shift+X)
   - Search for "Flutter" and install it
   - This will also install the Dart extension

2. **Verify Flutter Installation**:
   - Open Terminal in VS Code (Ctrl+`)
   - Run: `flutter doctor`
   - Make sure Flutter is properly installed

## Running the App

### Method 1: Using VS Code UI

1. **Open the Project**:
   - Open VS Code
   - File → Open Folder
   - Select the `Laundry` folder

2. **Install Dependencies**:
   - Open Terminal (Ctrl+`)
   - Run: `flutter pub get`

3. **Run the App**:
   - Click on the "Run" button in VS Code (top right)
   - Or press F5
   - Select "Chrome" as the device
   - The app will open in your default browser

### Method 2: Using Terminal

1. **Open Terminal in VS Code** (Ctrl+`)

2. **Run these commands**:
   ```bash
   flutter pub get
   flutter run -d chrome
   ```

## Troubleshooting

### If you see dependency errors:

1. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

### If you see Google Maps errors:

The Google Maps feature requires an API key. For now, you can:
- The app will still work without Google Maps
- Map features will show an error, but other features work fine
- To fix: See SETUP.md for Google Maps API key configuration

### If you see Firebase errors:

The app uses mock data by default, so Firebase errors won't affect functionality:
- Authentication uses mock data
- Orders are stored in memory (will reset on refresh)
- This is expected behavior for testing

### Common Issues:

1. **"No device found"**:
   - Make sure Chrome is installed
   - Run: `flutter devices` to see available devices

2. **"SDK not found"**:
   - Make sure Flutter is installed
   - Run: `flutter doctor` to check installation

3. **"Pub get failed"**:
   - Check your internet connection
   - Try: `flutter pub cache repair`
   - Then: `flutter pub get`

## Recommended VS Code Settings

Add this to your `.vscode/settings.json`:

```json
{
  "dart.flutterSdkPath": "C:\\path\\to\\flutter",
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": {
    "source.fixAll": true
  }
}
```

## Running in Debug Mode

1. Set breakpoints in your code
2. Press F5 or click "Run and Debug"
3. Select "Flutter" as the debugger
4. The app will pause at breakpoints

## Hot Reload

While the app is running:
- Press `r` in the terminal for hot reload
- Press `R` for hot restart
- Press `q` to quit

## Browser Compatibility

The app works best in:
- Chrome (recommended)
- Edge
- Firefox
- Safari (macOS)

## Next Steps

Once the app is running:
1. Test the registration/login
2. Browse services
3. Place an order
4. Check the dashboard
5. Test owner login

For production deployment, see README.md and SETUP.md


