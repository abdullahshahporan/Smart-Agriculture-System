import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

/// Model class for weather data
class WeatherData {
  final double humidity;
  final double moisture;
  final double temperature;
  final int lastUpdated;

  WeatherData({
    required this.humidity,
    required this.moisture,
    required this.temperature,
    required this.lastUpdated,
  });

  factory WeatherData.fromJson(Map<dynamic, dynamic> json) {
    return WeatherData(
      humidity: (json['humidity'] ?? 0).toDouble(),
      moisture: (json['moisture'] ?? 0).toDouble(),
      temperature: (json['temperature'] ?? 0).toDouble(),
      lastUpdated: json['lastUpdated'] ?? 0,
    );
  }

  // Default values for when data is not available
  factory WeatherData.defaultValues() {
    return WeatherData(
      humidity: 0.0,
      moisture: 0.0,
      temperature: 0.0,
      lastUpdated: 0,
    );
  }

  @override
  String toString() {
    return 'WeatherData(humidity: $humidity, moisture: $moisture, temperature: $temperature, lastUpdated: $lastUpdated)';
  }
}

/// Model class for system status
class SystemStatus {
  final int motor;
  final int submersible;
  final int nightLight;
  final int pestControlLight;
  final int lastUpdated;

  SystemStatus({
    required this.motor,
    required this.submersible,
    required this.nightLight,
    required this.pestControlLight,
    required this.lastUpdated,
  });

  factory SystemStatus.fromJson(Map<dynamic, dynamic> json) {
    return SystemStatus(
      motor: json['motor'] ?? 0,
      submersible: json['submersible'] ?? 0,
      nightLight: json['nightLight'] ?? 0,
      pestControlLight: json['pestControlLight'] ?? 0,
      lastUpdated: json['lastUpdated'] ?? 0,
    );
  }

  factory SystemStatus.defaultValues() {
    return SystemStatus(
      motor: 0,
      submersible: 0,
      nightLight: 0,
      pestControlLight: 0,
      lastUpdated: 0,
    );
  }

  @override
  String toString() {
    return 'SystemStatus(motor: $motor, submersible: $submersible, nightLight: $nightLight, pestControlLight: $pestControlLight)';
  }
}

/// Firebase service to handle real-time database operations
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  DatabaseReference? _database;
  bool _isInitialized = false;

  /// Initialize the database reference
  void _initDatabase() {
    if (!_isInitialized) {
      try {
        // Get database instance with explicit URL
        final db = FirebaseDatabase.instance;

        // Set database URL explicitly
        db.databaseURL = 'https://smart-agriculture-system-25807-default-rtdb.firebaseio.com';

        // Get reference
        _database = db.ref();

        // Enable offline persistence for better reliability
        try {
          db.setPersistenceEnabled(true);
          db.setPersistenceCacheSizeBytes(10000000);
        } catch (e) {
          print('⚠️ Persistence already enabled or not supported: $e');
        }

        _isInitialized = true;
        print('✅ Firebase Database initialized successfully');
        print('📍 Database URL: ${db.databaseURL}');
      } catch (e) {
        print('❌ Error initializing Firebase Database: $e');
        rethrow;
      }
    }
  }

  /// Get weather data as a stream for real-time updates
  Stream<WeatherData> getWeatherStream() {
    try {
      _initDatabase();

      if (_database == null) {
        throw Exception('Database not initialized');
      }

      print('🔄 Setting up weather stream listener...');

      return _database!.child('weather').onValue.map((event) {
        try {
          print('📡 Received data event from Firebase');
          print('Event snapshot exists: ${event.snapshot.exists}');
          print('Event snapshot value: ${event.snapshot.value}');

          if (event.snapshot.exists && event.snapshot.value != null) {
            final value = event.snapshot.value;

            // Handle different data types
            Map<dynamic, dynamic> data;
            if (value is Map) {
              data = value;
            } else {
              print('⚠️ Unexpected data type: ${value.runtimeType}');
              return WeatherData.defaultValues();
            }

            print('✅ Weather data parsed: $data');
            final weatherData = WeatherData.fromJson(data);
            print('✅ WeatherData object: $weatherData');
            return weatherData;
          } else {
            print('⚠️ No data found at /weather path');
            print('⚠️ Check if data exists in Firebase Console');
            return WeatherData.defaultValues();
          }
        } catch (e, stackTrace) {
          print('❌ Error parsing weather data: $e');
          print('Stack trace: $stackTrace');
          return WeatherData.defaultValues();
        }
      }).handleError((error, stackTrace) {
        print('❌ Stream error: $error');
        print('Stack trace: $stackTrace');
        throw error;
      });
    } catch (e, stackTrace) {
      print('❌ Error setting up stream: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get weather data once (for one-time fetch)
  Future<WeatherData> getWeatherData() async {
    _initDatabase();

    if (_database == null) {
      throw Exception('Database not initialized');
    }

    try {
      print('🔍 Fetching weather data from Firebase...');
      final snapshot = await _database!.child('weather').get();

      print('Snapshot exists: ${snapshot.exists}');
      print('Snapshot value: ${snapshot.value}');

      if (snapshot.exists && snapshot.value != null) {
        final value = snapshot.value;

        // Handle different data types
        Map<dynamic, dynamic> data;
        if (value is Map) {
          data = value;
        } else {
          print('⚠️ Unexpected data type: ${value.runtimeType}');
          return WeatherData.defaultValues();
        }

        print('✅ Weather data fetched: $data');
        return WeatherData.fromJson(data);
      } else {
        print('⚠️ No weather data exists in database');
        return WeatherData.defaultValues();
      }
    } catch (e, stackTrace) {
      print('❌ Error fetching weather data: $e');
      print('Stack trace: $stackTrace');
      return WeatherData.defaultValues();
    }
  }
  Future<double> getLastSessionWaterUsage() async {
    try {
      final snapshot = await FirebaseDatabase.instance.ref('water/lastSession').get();
      if (snapshot.exists && snapshot.value != null) {
        return (snapshot.value as num).toDouble();
      } else {
        print('⚠️ No data found for lastSession');
        return 0.0; // Default value if no data exists
      }
    } catch (e) {
      print('❌ Error fetching lastSession: $e');
      return 0.0; // Default value in case of error
    }
  }
  Stream<double> getWaterUsageStream() {
    return FirebaseDatabase.instance
        .ref('water/lastSession') // Ensure the correct Firebase path
        .onValue
        .map((event) => (event.snapshot.value as num).toDouble());
  }
  Future<void> updateSystemMode(String mode) async {
    try {
      // Initialize Firebase Database
      final DatabaseReference database = FirebaseDatabase.instance.ref();

      // Update the mode field in systemStatus
      await database.child('systemStatus').update({'mode': mode});

      // Optionally, update the lastUpdated timestamp
      await database.child('systemStatus').update({
        'lastUpdated': DateTime.now().millisecondsSinceEpoch,
      });

      print('✅ Mode updated to $mode successfully');
    } catch (e) {
      print('❌ Error updating mode: $e');
    }
  }

  /// Get system status as a stream for real-time updates
  Stream<SystemStatus> getSystemStatusStream() {
    try {
      _initDatabase();

      if (_database == null) {
        throw Exception('Database not initialized');
      }

      print('🔄 Setting up system status stream listener...');

      return _database!.child('systemStatus').onValue.map((event) {
        try {
          print('📡 Received system status from Firebase');

          if (event.snapshot.exists && event.snapshot.value != null) {
            final value = event.snapshot.value;

            Map<dynamic, dynamic> data;
            if (value is Map) {
              data = value;
            } else {
              print('⚠️ Unexpected data type: ${value.runtimeType}');
              return SystemStatus.defaultValues();
            }

            print('✅ System status: $data');
            final systemStatus = SystemStatus.fromJson(data);
            print('✅ SystemStatus object: $systemStatus');
            return systemStatus;
          } else {
            print('⚠️ No system status found');
            return SystemStatus.defaultValues();
          }
        } catch (e, stackTrace) {
          print('❌ Error parsing system status: $e');
          print('Stack trace: $stackTrace');
          return SystemStatus.defaultValues();
        }
      }).handleError((error, stackTrace) {
        print('❌ System status stream error: $error');
        print('Stack trace: $stackTrace');
        throw error;
      });
    } catch (e, stackTrace) {
      print('❌ Error setting up system status stream: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Update a specific device status in Firebase
  Future<bool> updateDeviceStatus(String deviceKey, int value) async {
    try {
      _initDatabase();

      if (_database == null) {
        throw Exception('Database not initialized');
      }

      print('🔄 Updating $deviceKey to $value in Firebase...');

      await _database!.child('systemStatus/$deviceKey').set(value);

      // Also update lastUpdated timestamp
      await _database!.child('systemStatus/lastUpdated').set(DateTime.now().millisecondsSinceEpoch);

      print('✅ Successfully updated $deviceKey to $value');
      return true;
    } catch (e, stackTrace) {
      print('❌ Error updating device status: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Get last update time as DateTime
  DateTime getLastUpdateTime(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Test database connection
  Future<bool> testConnection() async {
    try {
      _initDatabase();
      if (_database == null) {
        print('❌ Database not initialized');
        return false;
      }

      print('🔍 Testing database connection...');
      final snapshot = await _database!.child('weather').get().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Connection timeout after 10 seconds');
        },
      );

      print('✅ Database connection successful');
      print('Data exists: ${snapshot.exists}');
      return true;
    } catch (e) {
      print('❌ Database connection failed: $e');
      return false;
    }
  }

}
