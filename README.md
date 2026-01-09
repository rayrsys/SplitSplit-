# SlipSplit iOS

An AI-powered bill splitting app for iOS that uses Google's Generative AI to parse receipts and automatically calculate how much each person owes.

## Features

- 📸 **Receipt Scanning**: Take a photo of your receipt or upload from gallery
- 🤖 **AI Parsing**: Automatically extract items, prices, tax, and totals using Google's Gemini AI
- 👥 **Group Management**: Add multiple people to split the bill
- 🎯 **Flexible Splitting**:
  - Split by item (assign specific items to people)
  - Split equally among all people
- 💰 **Smart Tip Calculation**:
  - Manually adjust tip percentage
  - Split tip equally or proportionally
- 📊 **Detailed Summary**: See a breakdown of items, tax, and tip for each person

## Setup Instructions

### 1. Install Dependencies

This project uses Swift Package Manager. You need to add the Google Generative AI SDK:

1. Open `SlipSplit.xcodeproj` in Xcode
2. Go to **File** → **Add Package Dependencies**
3. Enter the package URL: `https://github.com/google/generative-ai-swift`
4. Select the latest version and click **Add Package**
5. Make sure `GoogleGenerativeAI` is added to your target

### 2. Get Your Own Google AI API Key

**IMPORTANT**: You MUST get your own API key - this app will not work without it!

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click **"Create API Key"**
4. Copy the generated API key
5. **Keep this key private** - never share it or commit it to version control!

The API is free to use with generous limits for personal projects. Learn more at [Google AI for Developers](https://ai.google.dev/).

### 3. Configure the API Key

You have two options to add your API key:

#### Option A: Create Config.swift (Quick & Easy)
1. In the `SlipSplit/` folder, you'll find `Config.swift.example`
2. **Copy** this file and rename it to `Config.swift`:
   ```bash
   cp SlipSplit/Config.swift.example SlipSplit/Config.swift
   ```
3. Open the new `Config.swift` file
4. Find the line: `return "YOUR_GOOGLE_AI_API_KEY_HERE"`
5. Replace it with your actual API key:
   ```swift
   return "your-actual-api-key-here"
   ```
6. **Note**: `Config.swift` is in `.gitignore`, so your key won't be committed to Git!

#### Option B: Use Environment Variable (Recommended - More Secure)
1. In Xcode, go to **Product** → **Scheme** → **Edit Scheme**
2. Select **Run** in the left sidebar
3. Go to the **Arguments** tab
4. Under **Environment Variables**, click the **+** button and add:
   - Name: `GOOGLE_AI_API_KEY`
   - Value: Your actual API key (paste it here)
5. Click **Close**

This way your API key stays on your local machine and won't be committed to Git.

### 4. Add Camera Permissions

The app needs camera and photo library access:

1. In Xcode, select the **SlipSplit** target
2. Go to the **Info** tab
3. Add these privacy descriptions:
   - **Privacy - Camera Usage Description**: "We need access to your camera to take photos of receipts"
   - **Privacy - Photo Library Usage Description**: "We need access to your photos to select receipt images"

If you don't see the Info tab, you may need to create an Info.plist file:
1. Right-click on the SlipSplit folder in Xcode
2. New File → Property List
3. Name it `Info.plist`
4. Add the privacy keys above

### 5. Build and Run

1. Select a simulator or device
2. Press **Cmd + R** to build and run

## Project Structure

```
SlipSplit/
├── Models.swift                    # Data models (Person, Item, ReceiptData, etc.)
├── AIService.swift                 # Google AI integration for receipt parsing
├── Config.swift                    # Configuration (API keys)
├── BillSplitterViewModel.swift     # Main business logic and state management
├── ContentView.swift               # Main app navigation
├── ReceiptUploaderView.swift       # Camera/photo picker interface
├── ParsingView.swift               # Loading state during AI parsing
├── BillEditorView.swift            # Main editing interface
└── SummaryView.swift               # Final bill summary
```

## How It Works

1. **Upload**: User takes a photo or selects an image of a receipt
2. **Parse**: Google's Gemini AI analyzes the image and extracts:
   - Item names and prices
   - Subtotal
   - Tax
   - Total
3. **Edit**: User can:
   - Add people to the group
   - Choose split method (by item or equally)
   - Assign items to specific people
   - Adjust tip percentage
   - Choose how to split the tip (equal or proportional)
4. **Summary**: App calculates and displays:
   - Items total for each person
   - Tax share for each person
   - Tip share for each person
   - Total amount owed by each person

## Technologies Used

- **SwiftUI**: Modern UI framework
- **Google Generative AI SDK**: Receipt parsing with Gemini
- **Combine**: Reactive state management with ObservableObject
- **PhotosUI**: Camera and photo library access

## Currency

Currently configured for South African Rand (ZAR). To change the currency:
1. Search for `currencyCode = "ZAR"` in the codebase
2. Replace with your preferred currency code (e.g., "USD", "EUR", "GBP")

## Notes

- The app requires an active internet connection to use the AI parsing feature
- Receipt images should be clear and well-lit for best results
- The AI can handle various receipt formats, but results may vary

## License

This project is for educational purposes.
