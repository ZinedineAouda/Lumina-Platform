import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_core/shared_core.dart';
import 'dart:async';
import 'pairing_provider.dart';
import '../../main.dart'; // Often where shared providers might be if not in shared_core

class SensorySettings {
  final bool isHighContrast;
  final bool isReducedMotion;

  SensorySettings({
    this.isHighContrast = false,
    this.isReducedMotion = false,
  });

  SensorySettings copyWith({
    bool? isHighContrast,
    bool? isReducedMotion,
  }) {
    return SensorySettings(
      isHighContrast: isHighContrast ?? this.isHighContrast,
      isReducedMotion: isReducedMotion ?? this.isReducedMotion,
    );
  }
}

class SensorySettingsNotifier extends Notifier<SensorySettings> {
  StreamSubscription<Child?>? _childSubscription;

  @override
  SensorySettings build() {
    _loadSettings();
    _listenToPairingChanges();
    return SensorySettings();
  }

  void _listenToPairingChanges() {
    // Listen for pairing state changes to start/stop watching remote settings
    ref.listen<PairingState>(pairingStateProvider, (previous, next) {
      if (next.childId != previous?.childId) {
        _setupRemoteSync(next.childId);
      }
    });

    // Initial setup if already paired
    final pairingState = ref.read(pairingStateProvider);
    if (pairingState.isPaired) {
      _setupRemoteSync(pairingState.childId);
    }
  }

  void _setupRemoteSync(String? childId) {
    _childSubscription?.cancel();
    if (childId == null) return;

    _childSubscription = ref
        .read(databaseRepositoryProvider)
        .children
        .watchChild(childId)
        .listen((child) {
      if (child != null) {
        // Only update if remote values are different from local state
        // to avoid unnecessary rebuilds or loops.
        if (child.isHighContrast != state.isHighContrast ||
            child.isReducedMotion != state.isReducedMotion) {
          debugPrint('[Sensory] Remote sync: updating local settings from DB');
          _updateLocalState(
            isHighContrast: child.isHighContrast,
            isReducedMotion: child.isReducedMotion,
          );
        }
      }
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = SensorySettings(
      isHighContrast: prefs.getBool('is_high_contrast') ?? false,
      isReducedMotion: prefs.getBool('is_reduced_motion') ?? false,
    );
  }

  Future<void> _updateLocalState({bool? isHighContrast, bool? isReducedMotion}) async {
    final prefs = await SharedPreferences.getInstance();
    if (isHighContrast != null) {
      await prefs.setBool('is_high_contrast', isHighContrast);
    }
    if (isReducedMotion != null) {
      await prefs.setBool('is_reduced_motion', isReducedMotion);
    }
    state = state.copyWith(
      isHighContrast: isHighContrast,
      isReducedMotion: isReducedMotion,
    );
  }

  Future<void> toggleHighContrast() async {
    final newValue = !state.isHighContrast;
    await _updateLocalState(isHighContrast: newValue);
    await _pushToRemote();
  }

  Future<void> toggleReducedMotion() async {
    final newValue = !state.isReducedMotion;
    await _updateLocalState(isReducedMotion: newValue);
    await _pushToRemote();
  }

  Future<void> _pushToRemote() async {
    final pairingState = ref.read(pairingStateProvider);
    if (pairingState.isPaired) {
      try {
        await ref.read(databaseRepositoryProvider).children.updateSensorySettings(
              pairingState.childId!,
              isHighContrast: state.isHighContrast,
              isReducedMotion: state.isReducedMotion,
            );
      } catch (e) {
        debugPrint('[Sensory] Error pushing to remote: $e');
      }
    }
  }
}

final sensorySettingsProvider =
    NotifierProvider<SensorySettingsNotifier, SensorySettings>(() {
  return SensorySettingsNotifier();
});
