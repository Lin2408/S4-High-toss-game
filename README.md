# S4-High-toss-game

## Overview
Phone Altitude Game is an **individual university Flutter project** that implements a multiplayer mobile game where two players compete by tossing their phones and comparing the maximum altitude reached.

The app uses the device's **accelerometer sensor** to track motion and calculate altitude-related values, while **Firebase Realtime Database** is used to synchronize player state and results in real time.

## Project Type
- **Individual university project**
- Focus: Flutter mobile development, sensor data handling, and real-time multiplayer synchronization

## Main Features
- **Join game lobby** and wait for another player
- **Real-time matchmaking** (game starts when 2 players are connected)
- **Accelerometer-based tracking** using device sensors
- **Altitude calculation** from motion/sensor data
- **Countdown timer** before winner evaluation
- **Winner determination** by comparing both players’ maximum altitude values
- **Firebase real-time synchronization** for shared game state and updates

## Tech Stack
- **Flutter** (Dart)
- **Firebase Core**
- **Firebase Realtime Database**
- **sensors_plus** (accelerometer access)
- **Material Design UI**


## Project Structure
This project uses a **simple/single-file architecture** for the main gameplay logic:

- `main.dart`
  - `JoinGamePage`
  - `GamePage`
  - game state logic
  - Firebase synchronization
  - sensor handling / altitude updates

Additional files:
- `firebase_options.dart` (FlutterFire-generated config)
- platform folders (`android`, `ios`, `web`, etc.)

## Real-Time Database (Firebase)
The app uses **Firebase Realtime Database** for multiplayer synchronization.

Typical usage in this project:
- player join status
- player altitude updates
- listeners for join events and live data changes


## How It Works (Game Flow)
1. Player joins the lobby
2. App waits for a second player
3. Game starts when two players are present
4. Sensor data is tracked during gameplay
5. Maximum altitude values are compared
6. Winner is displayed after countdown/result evaluation

## How to Run (Please Verify Local Setup)

### Prerequisites
- Flutter SDK
- Dart SDK
- A configured Firebase project
- Android device/emulator (recommended for sensor testing)

### Install dependencies
```bash
flutter pub get
