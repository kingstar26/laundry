# Setup Guide - Chuka Town Laundry Website

## Quick Start

1. **Install Flutter** (if not already installed)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the App**
   ```bash
   flutter run -d chrome
   ```

## Configuration Steps

### 1. Update Laundry Location

Edit `lib/services/location_service.dart`:
```dart
static const double laundryLatitude = -0.3333; // Replace with actual latitude
static const double laundryLongitude = 37.6500; // Replace with actual longitude
```

### 2. Update Contact Information

Edit `lib/screens/contact/contact_screen.dart`:
- Update phone number: `+254700000000`
- Update email: `info@chukalaundry.com`
- Update social media links
- Update business hours

### 3. Update Service Prices

Edit `lib/services/service_service.dart`:
- Update service prices as needed
- Update service descriptions
- Add/remove services
- Update service images (update image URLs)

### 4. Customize Business Information

Edit `lib/screens/about/about_screen.dart`:
- Update business description
- Update location information
- Update features and services

## Testing the App

### Customer Flow:
1. Register/Login (email or phone)
2. Browse services
3. Place an order
4. Add delivery location (optional)
5. Pay for order
6. Track order status
7. Leave a review

### Owner Flow:
1. Login as owner (use the "Login as Owner" option)
2. View all orders in dashboard
3. Update order status
4. View customer details and delivery addresses

## New Features

### Order Cancellation
- Customers can cancel orders that are in "pending" or "confirmed" status
- Cancel button appears in order details and dashboard
- Confirmation dialog prevents accidental cancellations

### Order Progress Timeline
- Visual timeline showing order progress
- Shows: Pending → Confirmed → Washing → Drying → Ironing → Completed → Delivered
- Active steps are highlighted in blue

### Map View
- View delivery locations on Google Maps
- Shows both laundry location and customer delivery location
- Requires Google Maps API key (see configuration below)

### Google Maps Configuration

To enable the map view feature:

1. Get a Google Maps API key:
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select existing one
   - Enable "Maps JavaScript API"
   - Create an API key
   - Restrict the key to your domain (for production)

2. Add API key to the app:
   - For web: Add the API key to `web/index.html`
   - Update the script tag with your API key:
   ```html
   <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY"></script>
   ```

3. Update location coordinates in `lib/services/location_service.dart`

## Next Steps

### Backend Integration (Recommended)
1. Set up Firebase:
   - Create Firebase project
   - Enable Authentication (Email/Phone)
   - Enable Firestore
   - Add Firebase config files

2. Update Services:
   - Replace mock data in `auth_service.dart` with Firebase Auth
   - Replace mock data in `order_service.dart` with Firestore
   - Replace mock data in `service_service.dart` with Firestore
   - Replace mock data in `review_service.dart` with Firestore

### Payment Integration
1. Choose payment gateway:
   - M-Pesa (Safaricom) - for Kenya
   - Stripe - for cards
   - Flutterwave - for Africa
   - Paystack - for Nigeria/Kenya

2. Update `lib/services/payment_service.dart`:
   - Add payment gateway SDK
   - Implement payment methods
   - Handle payment callbacks

### Deployment
1. Build for web:
   ```bash
   flutter build web
   ```

2. Deploy to hosting:
   - Firebase Hosting
   - Netlify
   - Vercel
   - Any static hosting service

## Troubleshooting

### Issue: Dependencies not installing
**Solution**: Run `flutter pub get` again. If issues persist, try `flutter clean` then `flutter pub get`

### Issue: Location services not working
**Solution**: 
- For web: Location services require HTTPS
- Check browser permissions for location access
- For production: Deploy with HTTPS

### Issue: Images not loading
**Solution**: 
- Check image URLs in `service_service.dart`
- Use reliable image hosting (Firebase Storage, Cloudinary, etc.)
- Add error handling for failed image loads

## Support

For issues or questions:
- Check the README.md file
- Review the code comments
- Contact: info@chukalaundry.com

