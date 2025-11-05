# SCAN-IT! 🧾

An AI-powered expense tracking application built with Flutter. Automatically scan receipts and track your expenses with intelligent categorization.

## Features

- 📸 **Receipt Scanning**: Scan receipts using your device camera or gallery
- 🤖 **AI-Powered OCR**: Uses Google Gemini AI to extract expense details (vendor, amount, date, category)
- 💰 **Expense Tracking**: Track and manage your expenses locally
- 📊 **Budget Management**: Set budgets by category and track your spending
- 📈 **Summary Dashboard**: View spending summaries and insights
- 🇵🇭 **Philippine Receipt Support**: Optimized for local Philippine receipts

## Screenshots

- Login/Signup screens
- Dashboard with spending overview
- Receipt scanning interface
- Expense review and editing
- Budget management
- Expense summary

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Google Gemini API key (free tier available)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/YOUR_USERNAME/SCAN-IT.git
cd SCAN-IT
```

2. Install dependencies:
```bash
flutter pub get
```

3. Set up your API key:
   - Copy `lib/constants/api_keys.dart.example` to `lib/constants/api_keys.dart`
   - Replace `YOUR_GEMINI_API_KEY_HERE` with your actual Gemini API key
   - Get your API key from: https://makersuite.google.com/app/apikey

4. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── constants/          # App constants (colors, API keys)
├── models/            # Data models (Expense)
├── screens/           # App screens (Login, Dashboard, etc.)
├── services/          # Business logic (Receipt Scanner, Parser)
├── state/             # State management (AppState)
├── utils/             # Utility functions
├── widgets/           # Reusable widgets
└── main.dart          # App entry point
```

## Technologies Used

- **Flutter** - UI framework
- **Dart** - Programming language
- **Google Gemini AI** - Receipt OCR and categorization
- **image_picker** - Camera/gallery access
- **Provider** - State management

## Features in Detail

### Receipt Scanning
- Supports both camera and gallery
- Automatically detects vendor, amount, date, and category
- Optimized for Philippine receipts (Peso currency, local stores)

### Expense Management
- Add expenses manually or via receipt scanning
- Edit and delete expenses
- Filter by category and date

### Budget Tracking
- Set total budget that distributes across categories
- View budget progress with visual indicators
- Real-time updates

### Summary & Insights
- Total spending overview
- Category-wise breakdown
- Recent transactions list

## Security Note

⚠️ **Important**: Never commit your API keys to the repository. The `api_keys.dart` file is excluded from git. Always use the example file template.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Authors

- Zet and Noel

---

Made with ❤️ using Flutter
