# AI Based Virtual Fashion Stylist

A comprehensive full-stack application that acts as a virtual personal stylist. The system manages your wardrobe, provides outfit recommendations using AI, and allows for body profile analysis.

![Project Banner](https://raw.githubusercontent.com/FahadKhalique804/AI-based-Virtual-Fashion-Stylist/main/AIVFS.png)

[![Python](https://img.shields.io/badge/Python-3.10+-3776AB?style=flat&logo=python&logoColor=white)](https://www.python.org/)
[![Flask](https://img.shields.io/badge/Flask-2.x-000000?style=flat&logo=flask&logoColor=white)](https://flask.palletsprojects.com/)
[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev/)
[![OpenCV](https://img.shields.io/badge/OpenCV-4.x-5C3EE8?style=flat&logo=opencv&logoColor=white)](https://opencv.org/)
[![Computer Vision](https://img.shields.io/badge/AI-Computer%20Vision-blueviolet?style=flat)](https://github.com/topics/computer-vision)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## Project Structure

The project is divided into two main components:

- **Fashion_Stylist_Backend**: A Python Flask-based API handling the logic, database interactions, and AI models.
- **Fashion_Stylist_Frontend**: A Flutter mobile application (likely targeting Android/iOS) for the user interface.

## Tech Stack

- **Backend**: 
  - Python 3.x
  - Flask (Web Framework)
  - MySQL (Database)
  - OpenCV, NumPy, Pandas, Scikit-learn, Ultralytics (AI/ML & Data Processing)
- **Frontend**: 
  - Flutter (Dart)
  - Provider (State Management)
  - Http (API Communication)

## Setup & Installation

### Prerequisites

- [Python 3.x](https://www.python.org/downloads/)
- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- [MySQL Server](https://dev.mysql.com/downloads/mysql/)

### 1. Backend Setup

1.  Navigate to the backend directory:
    ```bash
    cd Fashion_Stylist_Backend
    ```

2.  **Database Configuration**:
    - Create a MySQL database named `fashion_app`.
    - Create the following tables using your schema: `user`, `category`, `wardrobe`, `outfit`, `body_profile`.

3.  **Environment Variables**:
    - Create a `.env` file in the `Fashion_Stylist_Backend` directory.
    - Add the following configuration (update with your local DB credentials):
      ```env
      DB_HOST=localhost
      DB_USER=root
      DB_PASSWORD=your_password
      DB_NAME=fashion_app
      JWT_SECRET=your_jwt_secret_key
      ```

4.  **Install Dependencies**:
    ```bash
    pip install -r requirements.txt
    ```

5.  **Run the Server**:
    ```bash
    python app.py
    ```
    The server will start at `http://0.0.0.0:5000` (accessible via `localhost:5000` locally, or your machine's IP address from other devices).

### 2. Frontend Setup

1.  Navigate to the frontend directory:
    ```bash
    cd Fashion_Stylist_Frontend
    ```

2.  **Configure API URL**:
    - Open `lib/services/api.dart`.
    - Find the `static const String baseUrl` line.
    - Update `http://192.168.1.2:5000` to your machine's generic IP address (e.g., your LAN IP) if running on a physical device, or use `10.0.2.2:5000` for Android Emulator.
      ```dart
      static const String baseUrl = "http://<YOUR_IP_ADDRESS>:5000";
      ```

3.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

4.  **Run the App**:
    Ensure you have an emulator running or a physical device connected.
    ```bash
    flutter run
    ```
    *Note: If `lib/main.dart` appears empty or missing, please check your project files or restore the entry point to run the application.*

## Key Features

- **User Authentication**: Secure Sign Up and Login functionality.
- **Wardrobe Management**: Upload and categorize your clothing items (`/wardrobe`).
- **Outfit Creation**: Combine items to create outfits.
- **AI Recommendation**: Get outfit suggestions based on your wardrobe (`/recommendation`).
- Body Profile: Upload and analyze body profile images.

## Project Structure

```bash
AI-based-Virtual-Fashion-Stylist/
│
├── Fashion_Stylist_Backend/    # Flask Backend
│   ├── app.py                  # Entry point
│   ├── routes/                 # API routes (user, wardrobe, etc.)
│   ├── models/                 # Database models
│   ├── static/                 # Uploaded images
│   ├── requirements.txt        # Python dependencies
│   └── ...
│
├── Fashion_Stylist_Frontend/   # Flutter Frontend
│   ├── lib/
│   │   ├── main.dart           # Entry point
│   │   ├── services/           # API services
│   │   ├── screens/            # UI Screens
│   │   └── ...
│   ├── pubspec.yaml            # Flutter dependencies
│   └── ...
│
├── AIVFS.png                   # Project banner/logo
└── readme.md                   # Project documentation
```

## Use Cases

1.  **Personal Wardrobe Digitization**: Users can take photos of their clothes and upload them to create a digital closet, organized by category (tops, bottoms, shoes, etc.).
2.  **Smart Outfit Planning**: The application helps users visualize outfit combinations without physically trying them on.
3.  **AI Styling Assistant**: Users struggling with "what to wear" can receive automated recommendations based on color theory and style matching from their own wardrobe.
4.  **Fashion Retail Integration**: (Potential extension) Retailers could suggest items that match a user's existing wardrobe.

## Contributing

Contributions are welcome! If you'd like to improve this project, please follow these steps:

1.  **Fork the Repository**: Click the "Fork" button at the top right of this page.
2.  **Clone your Fork**:
    ```bash
    git clone https://github.com/your-username/AI-based-Virtual-Fashion-Stylist.git
    ```
3.  **Create a Branch**:
    ```bash
    git checkout -b feature/AmazingFeature
    ```
4.  **Make Changes**: Implement your feature or fix.
5.  **Commit your Changes**:
    ```bash
    git commit -m 'Add some AmazingFeature'
    ```
6.  **Push to the Branch**:
    ```bash
    git push origin feature/AmazingFeature
    ```
7.  **Open a Pull Request**: Submit your changes for review.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details. (Note: A LICENSE file currently needs to be added to the repository).

