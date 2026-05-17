import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_core/shared_core.dart';
import 'language_provider.dart';
import '../localization/child_strings.dart';

class PairingState {
  final String? childId;
  final bool isLoading;
  final String? error;

  PairingState({this.childId, this.isLoading = true, this.error});

  bool get isPaired => childId != null;

  PairingState copyWith({String? childId, bool? isLoading, String? error}) {
    return PairingState(
      childId: childId ?? this.childId,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PairingNotifier extends StateNotifier<PairingState>
    with WidgetsBindingObserver {
  PairingNotifier(this._ref) : super(PairingState()) {
    WidgetsBinding.instance.addObserver(this);
    init();
  }

  final Ref _ref;
  StreamSubscription? _childSubscription;
  Timer? _heartbeatTimer;
  Timer? _verificationTimer;
  int _missingVerificationCount = 0;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _childSubscription?.cancel();
    _heartbeatTimer?.cancel();
    _verificationTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[Pairing] App resumed, re-verifying pairing status...');
      _verifyPairingStatus();
    }
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    await _verifyPairingStatus();
  }

  Future<void> _verifyPairingStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // Ensure device ID exists
    String? deviceId = prefs.getString('device_unique_id');
    if (deviceId == null) {
      deviceId = Uuid().v4();
      await prefs.setString('device_unique_id', deviceId);
      debugPrint('[Pairing] Generated new device ID: $deviceId');
    }

    final childId = prefs.getString('child_id');
    final repo = _ref.read(databaseRepositoryProvider);

    if (childId != null) {
      try {
        final child = await repo.children.getChild(childId);
        if (child == null || child.parentId == null) {
          debugPrint(
            '[Pairing] Child record not found or parent unlinked. Unpairing...',
          );
          await unpair();
          return;
        }

        state = state.copyWith(childId: childId, isLoading: false);

        _setupSubscription(childId);
        _startHeartbeat(childId);
        _startPeriodicVerification(childId);
      } catch (e) {
        debugPrint('[Pairing] Error verifying status: $e');
        state = state.copyWith(childId: childId, isLoading: false);
        _setupSubscription(childId);
        _startHeartbeat(childId);
        _startPeriodicVerification(childId);
      }
    } else {
      state = state.copyWith(childId: null, isLoading: false);
    }
  }

  void _setupSubscription(String childId) {
    _childSubscription?.cancel();
    final repo = _ref.read(databaseRepositoryProvider);
    _childSubscription = repo.children
        .watchChild(childId)
        .listen(
          (child) {
            if (child == null || child.parentId == null) {
              debugPrint(
                '[Pairing] Real-time child profile missing. Waiting for verification before unpairing...',
              );
              _handleMissingChildVerification();
            } else {
              _missingVerificationCount = 0;
            }
          },
          onDone: () {
            debugPrint(
              '[Pairing] Child profile stream closed. Keeping local pairing until HTTP verification fails repeatedly.',
            );
          },
          onError: (e) {
            debugPrint('[Pairing] Stream error: $e');
          },
        );
  }

  void _startPeriodicVerification(String childId) {
    _verificationTimer?.cancel();
    _verificationTimer = Timer.periodic(const Duration(seconds: 15), (
      timer,
    ) async {
      if (state.childId != null) {
        final repo = _ref.read(databaseRepositoryProvider);
        try {
          final child = await repo.children.getChild(state.childId!);
          if (child == null || child.parentId == null) {
            debugPrint('[Pairing] Periodic check: Child record missing.');
            await _handleMissingChildVerification();
          } else {
            _missingVerificationCount = 0;
          }
        } catch (e) {
          debugPrint('[Pairing] Periodic check failed: $e');
        }
      }
    });
  }

  void _startHeartbeat(String childId) {
    _heartbeatTimer?.cancel();
    final repo = _ref.read(databaseRepositoryProvider);
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (
      timer,
    ) async {
      if (state.childId != null) {
        try {
          await repo.children.updateLastSeen(state.childId!);
        } catch (e) {
          debugPrint('[Pairing] Heartbeat failed, will retry: $e');
        }
      }
    });
  }

  Future<bool> verifyAndPair(String code, String name) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = _ref.read(databaseRepositoryProvider);
      final prefs = await SharedPreferences.getInstance();
      final deviceId = prefs.getString('device_unique_id');

      final child = await repo.children
          .verifyAndLinkCode(code, name, deviceId: deviceId)
          .timeout(const Duration(seconds: 15));
      if (child != null) {
        await prefs.setString('child_id', child.id);
        state = state.copyWith(childId: child.id, isLoading: false);
        _setupSubscription(child.id);
        _startHeartbeat(child.id);
        _startPeriodicVerification(child.id);
        return true;
      }
      return false; 
    } on AppException catch (e) {
      final lang = _ref.read(languageProvider);
      final String msg;
      if (e.code == AppErrorCode.invalidPairingCode ||
          e.code == AppErrorCode.expiredPairingCode) {
        msg = ChildStrings.invalidCode(lang);
      } else {
        msg = e.customMessage ?? ChildStrings.connectionError(lang);
      }
      state = state.copyWith(error: msg, isLoading: false);
      return false;
    } catch (e) {
      final lang = _ref.read(languageProvider);
      state = state.copyWith(
        error: '${ChildStrings.connectionError(lang)}: $e', 
        isLoading: false
      );
      return false;
    }
  }

  Future<void> _handleMissingChildVerification() async {
    _missingVerificationCount++;
    if (_missingVerificationCount >= 3) {
      debugPrint(
        '[Pairing] Child profile missing after repeated checks. Unpairing...',
      );
      await unpair();
    }
  }

  Future<void> unpair() async {
    debugPrint('[Pairing] Executing unpair process...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('child_id');
    _heartbeatTimer?.cancel();
    _childSubscription?.cancel();
    _verificationTimer?.cancel();
    _missingVerificationCount = 0;
    state = PairingState(childId: null, isLoading: false);
    debugPrint(
      '[Pairing] Unpairing complete. State: isPaired=${state.isPaired}',
    );
  }
}

final pairingStateProvider =
    StateNotifierProvider<PairingNotifier, PairingState>((ref) {
      return PairingNotifier(ref);
    });
