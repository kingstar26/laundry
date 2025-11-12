# Fix Images on Windows - Step by Step

## How to Stop and Restart Flutter App on Windows

### Method 1: Using VS Code (Easiest)

1. **Stop the App**:
   - Look for the "Stop" button in VS Code (square icon in the top right)
   - Or press `Ctrl+C` in the terminal where Flutter is running
   - Or click the terminal and press `Ctrl+C` twice

2. **Run these commands in PowerShell**:
   ```powershell
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

### Method 2: Using PowerShell Terminal

1. **Stop the running app**:
   - If Flutter is running, press `Ctrl+C` in that terminal
   - Press it twice if needed to fully stop

2. **Run these commands**:
   ```powershell
   cd C:\Users\njeng\Desktop\Laundry
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

### Method 3: Close and Restart VS Code Terminal

1. **Close the terminal** in VS Code (trash icon or close the terminal panel)
2. **Open a new terminal** (Ctrl+`)
3. **Run**:
   ```powershell
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

## Important Notes for Windows:

- ✅ Use `Ctrl+C` to stop Flutter (not 'q')
- ✅ 'q' only works in the Flutter app's interactive terminal session
- ✅ In PowerShell, use `flutter clean` and `flutter pub get`
- ✅ Then restart with `flutter run -d chrome`

## Quick Fix (Copy and Paste):

```powershell
# Stop any running Flutter process (press Ctrl+C if app is running)
# Then run these commands:

flutter clean
flutter pub get
flutter run -d chrome
```

## After Running:

1. The app will open in Chrome
2. Go to the Services page
3. Images should now appear
4. If not, press `Ctrl+Shift+R` in Chrome to hard refresh

## Troubleshooting:

If `flutter clean` gives an error:
- Make sure no Flutter process is running
- Close all terminals
- Open a new terminal
- Try again

If images still don't appear:
- Check browser console (F12) for errors
- Verify images exist in `assets/images/services/` folder
- Make sure file names match exactly (case-sensitive)

