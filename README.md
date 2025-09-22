# MY DEAR ATTENDER
*With a Mother's Touch*

A comprehensive Flutter mobile application connecting elderly people and patients with mobility constraints to verified attendants for hospital visits, checkups, and daily support services.

## 🎯 Project Overview

MY DEAR ATTENDER is designed to bridge the gap between those who need care assistance and qualified attendants. The app provides a scalable, modern, and user-friendly platform for booking various care services with a primary focus on attender services for elderly and mobility-constrained individuals.

## 🌟 Core Features

### Main Service (USP)
- **Attender Service**: Professional attendants for elderly & patients with mobility constraints
- Hospital visit assistance and medical appointment support
- Safe transportation and emergency protocols
- Hourly, half-day, and full-day booking options

### Secondary Services
- **Home Hairstyling**: Professional styling for women & kids
- **Laundry Service**: Pickup, wash, iron, and delivery
- **Babysitting**: Trusted care for children up to 10 years
- **Home Tuition**: Subject and concept-based learning

## 🔧 Technical Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Auth, Firestore, Storage, Cloud Functions)
- **State Management**: Provider
- **UI Framework**: Material Design with custom theming
- **Payment Integration**: Razorpay
- **Messaging**: Firebase Cloud Messaging
- **Calendar**: Table Calendar
- **Maps & Location**: Geolocator

## 📱 App Architecture

### Modular Structure
The app is built with a modular architecture allowing team members to work independently:

```
lib/
├── core/
│   ├── constants/
│   ├── models/
│   └── services/
├── features/
│   ├── authentication/     # Tamilnilavan.K
│   ├── home/              # Sowndharya.K
│   ├── booking/           # Priya
│   ├── payment/           # Priya
│   ├── communication/     # Varnika
│   ├── attender/          # Tamilnilavan.K
│   ├── admin/             # Varnika
│   └── feedback/          # Sowndharya.K
└── main.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- Firebase account
- Razorpay account (for payments)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd my_dear_attender_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project
   - Add Android/iOS apps to your Firebase project
   - Download and add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Enable Authentication, Firestore, Storage, and Cloud Messaging

4. **Configure Razorpay**
   - Sign up for Razorpay account
   - Get API keys and update in `payment_screen.dart`

5. **Run the app**
   ```bash
   flutter run
   ```

## 📊 Database Structure (Firestore)

### Collections

#### Users Collection
```json
{
  "user_id": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "age": "number",
  "address": "string",
  "emergency_contact": "string",
  "role": "user|attender",
  "profile_image": "string",
  "health_notes": ["array"],
  "is_active": "boolean",
  "created_at": "timestamp",
  "updated_at": "timestamp"
}
```

#### Attenders Collection
```json
{
  "attender_id": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "skills": ["array"],
  "services": ["array"],
  "verification_status": "pending|verified|rejected",
  "rating": "number",
  "total_ratings": "number",
  "hourly_rate": "number",
  "half_day_rate": "number",
  "full_day_rate": "number",
  "is_available": "boolean",
  "available_days": ["array"],
  "available_time_start": "string",
  "available_time_end": "string"
}
```

#### Bookings Collection
```json
{
  "booking_id": "string",
  "user_id": "string",
  "attender_id": "string",
  "service_type": "string",
  "duration_type": "hourly|half_day|full_day",
  "booking_date": "timestamp",
  "time_slot": "string",
  "status": "pending|confirmed|in_progress|completed|cancelled",
  "amount": "number",
  "special_instructions": "string",
  "address": "string",
  "service_details": "object"
}
```

## 👥 Team Module Assignment

| Module | Screens | Assigned To |
|--------|---------|-------------|
| **Authentication & Onboarding** | Splash, Login/Signup, Profile Setup | Tamilnilavan.K |
| **Home & Service Selection** | Home Dashboard, Service Details | Sowndharya.K |
| **Booking & Scheduling** | Calendar, Booking Form, Confirmation | Priya |
| **Payment & Pricing** | Gateway, Pricing, Payment Results | Priya |
| **Communication & Support** | Chat, SOS, Support | Varnika |
| **Attender Module** | Dashboard, Schedule, Earnings | Tamilnilavan.K |
| **Admin & Analytics** | Verification, Reports, Analytics | Varnika |
| **Feedback & Ratings** | Feedback Form, Rating System | Sowndharya.K |

## 🔄 User Flow

### For Users (Care Seekers)
1. **Registration**: Sign up with email/phone → Complete profile setup
2. **Service Selection**: Browse services → Select attender service or others
3. **Booking**: Choose attender → Select date/time → Confirm booking
4. **Payment**: Secure payment via Razorpay or cash on service
5. **Service**: Real-time chat with attender → Service completion
6. **Feedback**: Rate and review the service

### For Attenders (Care Providers)
1. **Registration**: Sign up → Submit documents → Wait for verification
2. **Profile Setup**: Add skills, set rates, availability
3. **Dashboard**: View bookings, earnings, schedule
4. **Service Management**: Accept/reject bookings → Start/complete services
5. **Communication**: Chat with users → Emergency protocols

### For Admins
1. **Dashboard**: Monitor platform metrics and user activity
2. **Verification**: Review and approve/reject attender applications
3. **Analytics**: Track bookings, revenue, user satisfaction
4. **Support**: Handle user complaints and system issues

## 🎨 UI/UX Design

The app follows the Figma design specifications with:
- **Accessibility**: Large fonts and clear navigation for elderly users
- **Modern Design**: Clean, intuitive interface with consistent theming
- **Color Scheme**: Primary blue (#2E7D9A) with service-specific accent colors
- **Typography**: Poppins font family for readability
- **Responsive**: Optimized for various screen sizes

## 🔐 Security Features

- **Firebase Authentication**: Secure user authentication
- **Data Encryption**: All sensitive data encrypted in transit and at rest
- **Verification System**: Thorough background checks for attenders
- **Emergency Protocols**: SOS button and emergency contact system
- **Payment Security**: PCI-compliant payment processing via Razorpay

## 📈 Scalability Features

- **Modular Architecture**: Easy to add new services and features
- **Cloud Infrastructure**: Firebase provides automatic scaling
- **Microservices Ready**: Structured for future API separation
- **Multi-platform**: Flutter enables iOS and Android from single codebase

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 📦 Build & Deployment

### Android APK
```bash
flutter build apk --release
```

### iOS IPA
```bash
flutter build ios --release
```

### Firebase Hosting (Web)
```bash
flutter build web
firebase deploy
```

## 🔧 Configuration

### Environment Variables
Create a `.env` file in the root directory:
```
RAZORPAY_KEY_ID=your_razorpay_key_id
FIREBASE_PROJECT_ID=your_firebase_project_id
```

### Firebase Security Rules
```javascript
// Firestore Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /bookings/{bookingId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 🐛 Known Issues & Limitations

1. **Offline Support**: Limited offline functionality (planned for v2.0)
2. **Real-time Location**: GPS tracking for attenders (planned for v2.0)
3. **Video Calling**: In-app video calls (planned for v2.0)
4. **Multi-language**: Currently English only (planned for v2.0)

## 🚀 Future Enhancements

- [ ] Real-time GPS tracking for attenders
- [ ] In-app video/voice calling
- [ ] AI-powered attender matching
- [ ] Multi-language support
- [ ] Offline mode capabilities
- [ ] Advanced analytics dashboard
- [ ] Integration with healthcare systems
- [ ] Subscription-based pricing models

## 📞 Support & Contact

- **Email**: tamilnilavan@student.tce.edu
- **Phone**: +91-8925775915 (Emergency: 24/7)
- **Website**: www.mydearattender.com

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 Changelog

### Version 1.0.0 (Current)
- Initial release with core functionality
- User and attender registration/authentication
- Service booking and payment integration
- Real-time chat and support system
- Admin dashboard and verification system
- Feedback and rating system

---

**Built with ❤️ by the MY DEAR ATTENDER Team**

*With a Mother's Touch - Connecting care, one service at a time.*
