import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: 'key',
      appId: '1:788279258614:android:7dd4e579683e6fd01debd7',
      messagingSenderId: '788279258614',
      projectId: 'techcase-cd844',
      storageBucket: 'myapp-b9yt18.appspot.com',
      databaseURL:
          'https://techcase-cd844-default-rtdb.europe-west1.firebasedatabase.app',
    ),
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phone Altitude Game',
      home: JoinGamePage(),
    );
  }
}

class JoinGamePage extends StatefulWidget {
  @override
  _JoinGamePageState createState() => _JoinGamePageState();
}

class _JoinGamePageState extends State<JoinGamePage> {
  late DatabaseReference _playersRef;
  bool waitingForPlayer = false;
  bool gameStarted = false;
  int playersJoined = 0;
  String? playerId;

  @override
  void initState() {
    super.initState();
    FirebaseDatabase database = FirebaseDatabase.instance;
    _playersRef = database.ref().child('players555');
    _playersRef.onChildAdded.listen((event) {
      setState(() {
        playersJoined++;
        if (playersJoined >= 2) {
          gameStarted = true;
          startAltitudeTracking();
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => GamePage(playerId: playerId!)),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Join Game'),
      ),
      body: Center(
        child: gameStarted
            ? Text('Game has started!')
            : waitingForPlayer
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Waiting for another player...'),
                      SizedBox(height: 20),
                      Text('Number of joined players: $playersJoined'),
                    ],
                  )
                : ElevatedButton(
                    onPressed: () {
                      setState(() {
                        waitingForPlayer = true;
                      });
                      joinGame();
                    },
                    child: Text('Join Game'),
                  ),
      ),
    );
  }

  void joinGame() {
    // Store player ID after joining
    playerId = _playersRef.push().key;
    // Set join information for the player under their own node
    _playersRef.child(playerId!).set({'joined': true});
  }

  void startAltitudeTracking() {
    accelerometerEvents.listen((AccelerometerEvent event) {
      // Calculate altitude
      double altitude = _calculateAltitude(event.z);
      // Compare altitude with previous data in Firebase Realtime Database
      _compareAltitude(altitude);
    });
  }

  double _calculateAltitude(double accelerationZ) {
    double standardGravity = 9.81;
    double conversionFactor = 0.5;
    double altitudeChange = accelerationZ * conversionFactor;
    double altitude = altitudeChange * standardGravity;

    // Keep only the last two decimal places
    altitude = double.parse(altitude.toStringAsFixed(2));

    return altitude;
  }

  void _compareAltitude(double newAltitude) {
    _playersRef.child(playerId!).child('altitude').once().then((snapshot) {
      double? previousAltitude = snapshot.snapshot.value as double?;

      if (previousAltitude == null || newAltitude > previousAltitude) {
        // Print the change in altitude
        print(
            'Altitude updated: Previous: $previousAltitude, New: $newAltitude');

        // Update altitude data in Firebase if new altitude is greater
        _playersRef.child(playerId!).update({'altitude': newAltitude});
      }
    });
  }
}

class GamePage extends StatefulWidget {
  final String playerId;

  GamePage({required this.playerId});

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late DatabaseReference _playersRef;
  late StreamController<double> _altitudeStreamController;
  late Timer _timer;
  double _altitude = 0.0;
  bool _isWinner = false;
  int _countdown = 3;
  bool _altitudeAvailable = false; 
  bool _gameStarted = false;

  double _finalAltitudePlayer1 = 0.0;
  double _finalAltitudePlayer2 = 0.0;

  @override
  void initState() {
    super.initState();
    _altitudeStreamController = StreamController<double>();
    _playersRef = FirebaseDatabase.instance.ref().child('players1');
    _startAltitudeStreaming();
    _startCountdown();
  }

  void _startAltitudeStreaming() {
    _playersRef
        .child(widget.playerId)
        .child('altitude')
        .onValue
        .listen((event) {
      final dynamic value = event.snapshot.value;
      if (value != null) {
        final double altitude = double.tryParse(value.toString()) ?? 0.0;
        setState(() {
          _altitude = altitude;
          _altitudeAvailable = true; // Update altitude availability
        });
      }
    });
  }

  void _startCountdown() {
    const oneSecond = Duration(seconds: 1);
    _timer = Timer.periodic(oneSecond, (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
        _gameStarted = true;
        _determineWinner(); 
      }
    });
  }

  void _determineWinner() {
    print('determined called');
    // Fetch altitude data for both players from Firebase
    _playersRef.once().then((event) {
      DataSnapshot snapshot = event.snapshot;
      Map<dynamic, dynamic>? playersData =
          snapshot.value as Map<dynamic, dynamic>?;

      if (playersData != null && playersData.length == 2) {
        // Extract altitudes for both players
        double altitude1 =
            (playersData.values.toList()[0]['altitude'] as double?) ?? 0.0;
        double altitude2 =
            (playersData.values.toList()[1]['altitude'] as double?) ?? 0.0;

        // Determine the winner based on altitude comparison
        if (altitude1 > altitude2) {
          print('Player 1 wins');
          setState(() {
            _isWinner = widget.playerId == playersData.keys.toList()[0];
            _finalAltitudePlayer1 = altitude1;
            _finalAltitudePlayer2 = altitude2;
            _altitudeAvailable = true;
          });
        } else {
          print('Player 2 wins');
          setState(() {
            _isWinner = widget.playerId == playersData.keys.toList()[1];
            _finalAltitudePlayer1 = altitude2;
            _finalAltitudePlayer2 = altitude1;
            _altitudeAvailable = true;
          });
        }
      }
    }).catchError((error) {
      print("Error retrieving data: $error");
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _altitudeStreamController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Game Page'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome to the game!'),
            SizedBox(height: 20),
            _gameStarted
                ? (_altitudeAvailable
                    ? (_isWinner
                        ? Text(
                            'You win! Final Altitude: $_finalAltitudePlayer1')
                        : Text(
                            'You lose. Final Altitude: $_finalAltitudePlayer2'))
                    : Text('Waiting for altitude data...'))
                : (_countdown > 0
                    ? Text('Countdown: $_countdown')
                    : Text('Game has started!')),
          ],
        ),
      ),
    );
  }
}
