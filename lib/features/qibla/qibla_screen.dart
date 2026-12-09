import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/qibla/qibla.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/readable_width.dart';
import 'qibla_dial.dart';

/// Within this many degrees, the reader is facing the Qibla.
const _aligned = 3.0;

enum _Locate { locating, ready, denied, deniedForever, serviceOff, failed }

/// A compass that points to the Kaaba. The location is read once (city
/// accuracy is plenty), kept on the device for next time, and never sent
/// anywhere.
class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with WidgetsBindingObserver {
  static const _latKey = 'qibla.latitude';
  static const _lngKey = 'qibla.longitude';
  static const _geomagnetic = MethodChannel('quran_app/geomagnetic');

  _Locate _status = _Locate.locating;
  ({double lat, double lng})? _place;

  /// Magnetic north to true north here (Android reports magnetic headings;
  /// iOS already reports true ones).
  double _declination = 0;

  StreamSubscription<CompassEvent>? _compass;
  bool _hasCompass = true;

  /// The true heading, unwrapped (it can pass 360), so the dial turns the
  /// short way round instead of spinning back past zero.
  double? _heading;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final prefs = ref.read(sharedPreferencesProvider);
    final lat = prefs.getDouble(_latKey);
    final lng = prefs.getDouble(_lngKey);
    if (lat != null && lng != null) {
      _place = (lat: lat, lng: lng);
      _status = _Locate.ready;
      unawaited(_loadDeclination());
    }
    unawaited(_locate());
    _listenToCompass();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _compass?.cancel();
    super.dispose();
  }

  /// The compass is read only while the app is on screen (the sensor costs
  /// battery). Back from the system settings (location turned on, or
  /// allowed): try to locate again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_compass == null && _hasCompass) _listenToCompass();
        if (_place == null) unawaited(_locate());
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        unawaited(_compass?.cancel());
        _compass = null;
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  void _listenToCompass() {
    final events = FlutterCompass.events;
    if (events == null) {
      _hasCompass = false;
      return;
    }
    _compass = events.listen(
      (event) {
        final raw = event.heading;
        if (raw == null) {
          if (_hasCompass && mounted) setState(() => _hasCompass = false);
          return;
        }
        final heading = (raw + (Platform.isAndroid ? _declination : 0)) % 360;
        final previous = _heading;
        final next = previous == null
            ? heading
            : previous + turnTowards(previous % 360, heading);
        if (mounted) setState(() => _heading = next);
      },
      onError: (Object _) {
        // The sensor cannot be read: say so, and point by the bearing alone.
        if (_hasCompass && mounted) setState(() => _hasCompass = false);
      },
    );
  }

  Future<void> _locate() async {
    if (_place == null) setState(() => _status = _Locate.locating);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _fail(_Locate.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return _fail(_Locate.denied);
        case LocationPermission.deniedForever:
          return _fail(_Locate.deniedForever);
        case LocationPermission.whileInUse ||
            LocationPermission.always ||
            LocationPermission.unableToDetermine:
          break;
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 20),
            ),
          );
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setDouble(_latKey, position.latitude);
      await prefs.setDouble(_lngKey, position.longitude);
      if (!mounted) return;
      setState(() {
        _place = (lat: position.latitude, lng: position.longitude);
        _status = _Locate.ready;
      });
      await _loadDeclination();
    } on Object {
      _fail(_Locate.failed);
    }
  }

  /// A saved place still works when a fresh fix fails.
  void _fail(_Locate status) {
    if (!mounted || _place != null) return;
    setState(() => _status = status);
  }

  Future<void> _loadDeclination() async {
    final place = _place;
    if (!Platform.isAndroid || place == null) return;
    try {
      final value = await _geomagnetic.invokeMethod<double>('declination', {
        'latitude': place.lat,
        'longitude': place.lng,
      });
      if (value != null && mounted) setState(() => _declination = value);
    } on Object {
      // Without it the needle is off by the local declination (a few
      // degrees at most in most places).
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = _place;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.qibla)),
      body: place == null
          ? _LocationMessage(status: _status, onRetry: _locate)
          : _compassView(context, place),
    );
  }

  Widget _compassView(BuildContext context, ({double lat, double lng}) place) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bearing = qiblaBearing(place.lat, place.lng);
    final distance = distanceToKaabaKm(place.lat, place.lng);
    final heading = _heading;
    final turn = heading == null ? null : turnTowards(heading % 360, bearing);
    final aligned = turn != null && turn.abs() <= _aligned;
    if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
    _wasAligned = aligned;

    final String status;
    if (!_hasCompass) {
      status = l10n.qiblaNoCompass('${bearing.round()}');
    } else if (turn == null) {
      status = l10n.qiblaBearing('${bearing.round()}');
    } else if (aligned) {
      status = l10n.qiblaFacing;
    } else if (turn > 0) {
      status = l10n.qiblaTurnRight('${turn.round()}');
    } else {
      status = l10n.qiblaTurnLeft('${(-turn).round()}');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24).withSafeBottom(context),
      children: readableChildren([
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.w800,
            color: aligned ? scheme.primary : scheme.onSurface,
          ),
          child: Text(
            status,
            key: const ValueKey('qibla-status'),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = math.min(constraints.maxWidth - 16, 340.0);
              return QiblaDial(
                size: size,
                heading: _hasCompass ? (heading ?? 0) : 0,
                bearing: bearing,
                aligned: aligned,
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: _Fact(
                    icon: Icons.explore_outlined,
                    text: l10n.qiblaBearing('${bearing.round()}'),
                  ),
                ),
                Expanded(
                  child: _Fact(
                    icon: Icons.place_outlined,
                    text: l10n.qiblaDistance('${distance.round()}'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: scheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.qiblaCalibrate,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Why there is no compass yet, and the way forward.
class _LocationMessage extends StatelessWidget {
  const _LocationMessage({required this.status, required this.onRetry});

  final _Locate status;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (status == _Locate.locating) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.qiblaLocating),
          ],
        ),
      );
    }
    final (message, label, action) = switch (status) {
      _Locate.serviceOff => (
        l10n.qiblaLocationOff,
        l10n.qiblaOpenSettings,
        () async {
          await Geolocator.openLocationSettings();
        },
      ),
      _Locate.deniedForever => (
        l10n.qiblaNeedsLocation,
        l10n.qiblaOpenSettings,
        () async {
          await Geolocator.openAppSettings();
        },
      ),
      _Locate.denied => (l10n.qiblaNeedsLocation, l10n.qiblaAllow, onRetry),
      _ => (l10n.qiblaNeedsLocation, l10n.tryAgain, onRetry),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.explore_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: action, child: Text(label)),
            if (status == _Locate.serviceOff ||
                status == _Locate.deniedForever) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
            ],
          ],
        ),
      ),
    );
  }
}
