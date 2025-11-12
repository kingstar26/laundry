# Fix: Images Not Appearing

## Problem
Images in `assets/images/services/` are not showing when you run the project.

## Solution Steps

### Step 1: Update pubspec.yaml (✅ Already Done)
The `pubspec.yaml` has been updated to explicitly include all image assets.

### Step 2: Run flutter pub get
After updating `pubspec.yaml`, you MUST run:
```bash
flutter pub get
```

### Step 3: Stop and Restart the App
**Important:** Hot reload won't pick up new assets! You need to:

1. **Stop the app completely** (press `q` in terminal or stop button in VS Code)
2. **Clean the build** (optional but recommended):
   ```bash
   flutter clean
   flutter pub get
   ```
3. **Restart the app**:
   ```bash
   flutter run -d chrome
   ```

### Step 4: Verify Image Files Exist
Make sure all these files exist in `assets/images/services/`:
- ✅ clothes.jpg
- ✅ blankets.jpg
- ✅ bedsheets.jpg
- ✅ duvets.jpg
- ✅ mats.jpg
- ✅ curtains.jpg
- ✅ towels.jpg

### Step 5: Check Image Paths
The service service is using these paths:
- `assets/images/services/clothes.jpg`
- `assets/images/services/blankets.jpg`
- `assets/images/services/bedsheets.jpg`
- etc.

Make sure the file names match exactly (case-sensitive on Linux/Mac).

## Troubleshooting

### If images still don't appear:

1. **Check browser console for errors**:
   - Open browser DevTools (F12)
   - Check Console tab for 404 errors
   - Check Network tab to see if images are being requested

2. **Verify asset paths in code**:
   - Check `lib/services/service_service.dart`
   - Paths should be: `assets/images/services/filename.jpg`

3. **For Flutter Web specifically**:
   - Assets are served from the `build/web/assets/` folder
   - After `flutter build web`, check if images are in `build/web/assets/assets/images/services/`
   - For development, run `flutter run -d chrome` (not `flutter build web`)

4. **Clear browser cache**:
   - Press `Ctrl+Shift+R` (Windows) or `Cmd+Shift+R` (Mac) to hard refresh
   - Or clear browser cache completely

5. **Check file permissions**:
   - Make sure image files are not corrupted
   - Try opening them in an image viewer to verify

6. **Verify pubspec.yaml syntax**:
   - Make sure there are no YAML syntax errors
   - Indentation must be exactly 2 spaces (not tabs)

## Quick Fix Command Sequence

Run these commands in order:

```bash
# 1. Clean previous builds
flutter clean

# 2. Get dependencies
flutter pub get

# 3. Run the app
flutter run -d chrome
```

## Expected Result

After following these steps:
- ✅ Images should appear in the Services screen
- ✅ Each service card should show its corresponding image
- ✅ If an image is missing, a placeholder will be shown

## Still Not Working?

If images still don't appear after following all steps:

1. Check the browser console (F12) for specific error messages
2. Verify the image files are valid JPG files
3. Try using PNG format instead: change extension to `.png` and update paths
4. Check if there are any special characters in file names
5. Make sure file names match exactly (case-sensitive)

## Alternative: Use Network Images

If local assets continue to have issues, you can temporarily use network images:
- Update `lib/services/service_service.dart`
- Change `imagePath` to `imageUrl` with a web URL
- Update the service model to support both

But local assets should work with the current setup!

