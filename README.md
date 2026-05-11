# dawai

Dawai App - Flutter Frontend 📱

This repository contains the Frontend source code for the "Dawai" application, built using the Flutter framework. The application is designed to help users identify medications and access medical details using either a smart camera scanner or manual search.

✨ Key Features

•Smart AI Scanner: A custom camera interface optimized for capturing medication packaging, featuring automatic flash control and voice guidance.

•Autocomplete Search: An advanced search bar that provides real-time medicine suggestions using the RawAutocomplete widget for a seamless user experience.

•Text-to-Speech (TTS) Integration: Automatically reads out medication details (Name, Uses, Side Effects) to assist visually impaired users or the elderly

•Voice Guidance: Provides instant audio instructions the moment the camera is opened to guide the user.

•API Integration: Secure communication with a remote Backend server to send images (Multipart Requests) and receive JSON medical data

•State Management: Utilizes the Provider package to manage application state and maintain a history of scanned medications.•Authentication Flow: Secure User 

Login, Registration, and Password Recovery (OTP-based) system.

•Authentication Flow: Secure User Login, Registration, and Password Recovery (OTP-based) system.

🛠 Tech Stack

  •Language: Dart
  
  •Framework: Flutter SDK
  
  •Major Packages: 
  
         •camera: For low-level camera control.
	 
         •http: For REST API communication.
	 
         •flutter_tts: For Arabic/English text-to-speech.
	 
         •provider: For efficient state management.
	 
         •google_fonts: For modern typography (Tajawal & Lalezar).
	 
         •permission_handler: For managing Android/iOS runtime permissions.
         
📂 File Structure Highlights

    •home.dart: The main dashboard featuring the camera card and search functionality.
    
    •forgot_password_screens.dart: Handles the complete password recovery flow (Email verification -> OTP -> Reset).
    
    •chatbot.dart: Integration with an AI-driven medical assistant.
    
    •favorite_provider.dart: Logic for saving and managing scanned medication history. 

🚀 How to Run1.Prerequisites:

     1.Ensure you have the Flutter SDK installed on your machine.
     
     2.Clone & Install:
     
        Shell Script
	
            flutter pub get
	    
     3.Run the App:
     
        Shell Script
	
            flutter run
    
📂 Project Structure

This is the directory layout for the Dawai application:

lib/

├── main.dart                 # Application entry point & Theme data

├── pages/                    # UI Screens│   ├── home.dart             # Main dashboard & Camera logic

│   ├── login.dart            # User authentication (Sign In)

│   ├── register.dart         # User registration (Sign Up)

│   ├── chatbot.dart          # AI Medical assistant interface

│   ├── forgot_password_screens.dart # Email verification, OTP, & Password Reset

│   └── medication_history.dart # Displaying saved scans

├── providers/                # State Management

│   └── favorite_provider.dart # Logic for history & favorites

├── models/                   # Data Models

│   └── medication_record.dart # Structure for medicine data

└── assets/                   # Images and Icons

   ├── top.png               # Background design elements
    
   └── logo.png              # App branding


🛠 System Modules & Workflows

1. Authentication Flow (forgot_password_screens.dart)
   
    •Step 1 (Verify Email): Users enter their registered email. The app calls /forgot-password to trigger an OTP.
   
    •Step 2 (OTP Verification): Users enter the 6-digit code received via email. Validated through /verify-otp.
   
    •Step 3 (Password Reset): Users set a new password, which is securely updated via /reset-password.
   
3. Medication Scanning Workflow (home.dart)
   
   •Camera Initialization: Uses CameraController with ResolutionPreset.high.
   
   •Audio Assistance: Instant voice prompts using flutter_tts to guide users during the scan.
   
   •Backend Processing: Images are sent as MultipartRequest. The backend returns Arabic names, medical uses, and side effects.
   
5. Search & Autocomplete

   •Uses RawAutocomplete for a dynamic "Search as you type" experience.
   
   •Fetches suggestions from the /autocomplete endpoint to minimize user typing errors.
   
🌐 Backend Integration 

The app connects to a high-performance backend hosted on Railway:

   •Base URL: https://dawai-backend-production-546b.up.railway.app
   
   •Endpoints:•POST /scan: Image recognition.
   
   •POST /search: Manual medicine lookup.
   
   •GET /autocomplete: Real-time search suggestions.
   
   •POST /forgot-password: Password recovery triggers.
   
📦 Installation & Build

 Prerequisites 
 
  •Flutter SDK (v3.0.0 or higher)
  
  •Android Studio / VS Code
  
  •Physical Android/iOS device (for Camera testing)

Installation

1.Clone the project:

    Shell Script
    
       git clone https://github.com/your-username/dawai_app.git
       
2.Install dependencies:

   Shell Script
   
       flutter pub get


Generating APK (Release Version)

To generate a single, universal APK for all Android devices:

    Shell Script
    
        sh
	
        flutter build apk --release
	
The APK will be located at: build/app/outputs/flutter-apk/app-release.apk





       











    







    
