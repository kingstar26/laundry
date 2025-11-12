# Chuka Town Laundry - Professional Laundry Service Website

A comprehensive Flutter web application for a laundry service business located in Chuka Town, near Chuka University.

## Features

### Customer Features
- **User Authentication**: Register and login using email or phone number
- **Service Catalog**: Browse services with images and pricing
  - Regular Clothes
  - Blankets
  - Bedsheets
  - Duvets
  - Mats & Rugs
  - Curtains
  - Towels
- **Order Placement**: Place orders with multiple items
- **Order Tracking**: Real-time order status updates
- **Home Delivery**: 
  - Location sharing
  - Automatic delivery fee calculation based on distance
  - Delivery address input
- **Online Payment**: Payment integration (M-Pesa, Cards, etc.)
- **Reviews & Ratings**: Leave reviews and ratings for completed orders
- **Order History**: View all past orders
- **Dashboard**: Personal dashboard with order management

### Owner Features
- **Owner Dashboard**: Manage all orders
- **Order Status Updates**: Update order status (pending, washing, drying, completed, etc.)
- **Order Management**: View customer details, delivery addresses, and order items
- **Statistics**: View order statistics and counts
- **Order Filtering**: Filter orders by status

### General Features
- **Contact Information**: Customer care number, email, and social media links
- **Location Services**: Share location for delivery
- **Responsive Design**: Beautiful, modern UI that works on all devices
- **Notifications**: Email and SMS notifications (integration ready)
- **Social Media Integration**: Links to Facebook, Twitter, Instagram, WhatsApp, LinkedIn

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- Chrome browser for testing
- (Optional) Firebase account for backend services

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Laundry
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run -d chrome
```

### Building for Web

To build the app for web deployment:

```bash
flutter build web
```

The built files will be in the `build/web` directory. You can deploy these files to any web hosting service.

## Project Structure

```
lib/
├── models/           # Data models (User, Order, Service, Review)
├── providers/        # State management (Auth, Order, Service)
├── screens/          # UI screens
│   ├── auth/        # Login and Register screens
│   ├── dashboard/   # Customer and Owner dashboards
│   ├── order/       # Order placement and details
│   ├── services/    # Services and pricing
│   ├── reviews/     # Reviews and ratings
│   └── contact/     # Contact information
├── services/         # Business logic services
├── router/           # Navigation routing
└── main.dart         # App entry point
```

## Configuration

### Update Location Coordinates

Edit `lib/services/location_service.dart` and update the laundry location coordinates:

```dart
static const double laundryLatitude = -0.3333; // Your actual latitude
static const double laundryLongitude = 37.6500; // Your actual longitude
```

### Update Contact Information

Edit `lib/screens/contact/contact_screen.dart` and update:
- Phone number
- Email address
- Social media links
- Business hours

### Payment Integration

The app includes a payment service placeholder. To integrate real payments:

1. For M-Pesa (Kenya): Integrate with Safaricom M-Pesa API
2. For Cards: Integrate with Stripe, Flutterwave, or Paystack
3. Update `lib/services/payment_service.dart` with your payment gateway

### Firebase Integration (Optional)

To use Firebase for backend services:

1. Create a Firebase project
2. Enable Authentication (Email/Phone)
3. Enable Firestore database
4. Add Firebase configuration files
5. Update services to use Firebase instead of mock data

## Technologies Used

- **Flutter**: UI framework
- **Provider**: State management
- **GoRouter**: Navigation and routing
- **Material Design 3**: Modern UI design
- **Geolocator**: Location services
- **URL Launcher**: Phone calls, SMS, emails, web links
- **Cached Network Image**: Image loading and caching
- **Intl**: Date and time formatting

## New Features Added

- ✅ **Order Cancellation**: Customers can cancel pending/confirmed orders
- ✅ **Order Progress Timeline**: Visual timeline showing order status progression
- ✅ **Map View**: View delivery locations on Google Maps
- ✅ **Enhanced Order Management**: Better UI for order tracking and management

## Features to Add

- [ ] Firebase backend integration
- [ ] Real payment gateway integration (M-Pesa, Stripe)
- [ ] Push notifications
- [ ] Email/SMS notifications
- [ ] Image upload for clothes
- [ ] Order scheduling
- [ ] Promotions and discounts
- [ ] Loyalty program
- [ ] Multi-language support
- [ ] Advanced analytics
- [ ] Google Maps API key configuration

## License

This project is open source and available under the MIT License.

## Support

For support, contact:
- Phone: +254 700 000 000
- Email: info@chukalaundry.com
- Location: Chuka Town, Near Chuka University, Kenya

