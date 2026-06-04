import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';

/// GpsTrackerService
/// Tracks the child's device location in the background.
/// Parents can see real-time location + location history on a map.
/// Also sends alerts when child leaves a safe zone (geofencing).
class GpsTrackerService {
  static final GpsTrackerService _instance = GpsTrackerService._internal();
  factory GpsTrackerService() => _instance;
  GpsTrackerService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Timer? _trackingTimer;

  // ── Request Permissions ────────────────────────────────────────────────
  Future<bool> requestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  // ── Start Background Tracking ──────────────────────────────────────────
  Future<void> startTracking(String childId) async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) return;

    // Start background service
    final service = FlutterBackgroundService();
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onBackgroundStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: 'kidguard_gps',
        initialNotificationTitle: '📍 KidGuard Location Active',
        initialNotificationContent: 'Tracking device location for safety',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: _onBackgroundStart,
        onBackground: _onIosBackground,
      ),
    );
    service.startService();

    // Also track every 5 minutes as backup
    _trackingTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _saveCurrentLocation(childId);
    });
  }

  @pragma('vm:entry-point')
  static void _onBackgroundStart(ServiceInstance service) async {
    Timer.periodic(const Duration(minutes: 3), (_) async {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        // Save to Firestore from background
        await FirebaseFirestore.instance
            .collection('locations')
            .add({
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
          'accuracy': position.accuracy,
        });
      } catch (_) {}
    });
  }

  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async => true;

  // ── Save Current Location to Firestore ────────────────────────────────
  Future<GpsLocation?> _saveCurrentLocation(String childId) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      final loc = GpsLocation(
        childId: childId,
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
        accuracy: position.accuracy,
      );

      await _db.collection('locations').doc(childId).collection('history').add(loc.toMap());

      // Update latest location
      await _db.collection('locations').doc(childId).set({
        ...loc.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return loc;
    } catch (e) {
      return null;
    }
  }

  // ── Get Live Location (Stream for parent dashboard) ───────────────────
  Stream<GpsLocation?> getLiveLocation(String childId) {
    return _db
        .collection('locations')
        .doc(childId)
        .snapshots()
        .map((snap) {
      if (!snap.exists) return null;
      final data = snap.data()!;
      return GpsLocation(
        childId: childId,
        latitude: data['latitude'] ?? 0.0,
        longitude: data['longitude'] ?? 0.0,
        timestamp: DateTime.parse(data['timestamp'] ?? DateTime.now().toIso8601String()),
        accuracy: data['accuracy'] ?? 0,
        address: data['address'] ?? '',
      );
    });
  }

  // ── Location History for parent ────────────────────────────────────────
  Future<List<GpsLocation>> getLocationHistory(String childId, {int days = 7}) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final snap = await _db
        .collection('locations')
        .doc(childId)
        .collection('history')
        .where('timestamp', isGreaterThan: since.toIso8601String())
        .orderBy('timestamp', descending: true)
        .limit(100)
        .get();

    return snap.docs.map((d) => GpsLocation(
      childId: childId,
      latitude: d['latitude'],
      longitude: d['longitude'],
      timestamp: DateTime.parse(d['timestamp']),
      accuracy: d['accuracy'] ?? 0,
    )).toList();
  }

  // ── Geofencing: Alert if child leaves safe zone ────────────────────────
  Future<void> setupGeofence({
    required String childId,
    required double centerLat,
    required double centerLng,
    required double radiusMeters, // e.g., 500 meters around home/school
  }) async {
    // Check every 5 minutes if child is within zone
    Timer.periodic(const Duration(minutes: 5), (_) async {
      final pos = await Geolocator.getCurrentPosition();
      final distance = Geolocator.distanceBetween(
        centerLat, centerLng, pos.latitude, pos.longitude,
      );
      if (distance > radiusMeters) {
        await _sendGeofenceAlert(childId, distance);
      }
    });
  }

  Future<void> _sendGeofenceAlert(String childId, double distance) async {
    // Send push notification to parent via Firebase Messaging
    await _db.collection('alerts').add({
      'childId': childId,
      'type': 'geofence_breach',
      'distance': distance.toStringAsFixed(0),
      'timestamp': FieldValue.serverTimestamp(),
      'message': 'Your child may have left the safe zone! ($distance meters away)',
    });
  }

  void stopTracking() {
    _trackingTimer?.cancel();
    FlutterBackgroundService().invoke('stopService');
  }
}
