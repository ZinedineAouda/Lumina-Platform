import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_core/shared_core.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uuid/uuid.dart';
import '../../core/providers/pairing_provider.dart';
import '../../core/providers/sensory_settings_provider.dart';
import '../../core/providers/language_provider.dart';
import 'glassmorphic_speech_bar.dart';
import 'action_confirmation_popup.dart';

class ActionGrid extends ConsumerStatefulWidget {
  final List<CommunicationTile> tiles;
  final VoidCallback? onInteraction;

  const ActionGrid({super.key, required this.tiles, this.onInteraction});

  @override
  ConsumerState<ActionGrid> createState() => _ActionGridState();
}

class _ActionGridState extends ConsumerState<ActionGrid> {
  final Map<int, bool> _pressedTiles = {};
  String _lastTappedLabel = '';
  Color _lastTappedColor = Colors.transparent;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    final currentLanguage = ref.read(languageProvider);
    // Note: Most TTS engines support ar-XA or ar-SA for Arabic
    await _tts.setLanguage(
      (currentLanguage.languageCode == 'ar' || currentLanguage.languageCode == 'dz') ? 'ar-SA' : 'en-US',
    );
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _tts.stop();
    super.dispose();
  }

  /// Plays the tile's audio (or TTS) exactly 2 times, waiting for each completion.
  Future<void> _playTwice(CommunicationTile tile) async {
    final currentLanguage = ref.read(languageProvider);
    final localizedLabel = tile.getLocalizedLabel(currentLanguage.languageCode);

    for (int i = 0; i < 2; i++) {
      if (tile.audioUrl != null && tile.audioUrl!.isNotEmpty) {
        try {
          await _audioPlayer.stop();
          await Future.delayed(const Duration(milliseconds: 80));

          final completer = Completer<void>();
          late StreamSubscription sub;
          sub = _audioPlayer.onPlayerComplete.listen((_) {
            if (!completer.isCompleted) completer.complete();
            sub.cancel();
          });

          await _audioPlayer.play(UrlSource(tile.audioUrl!));
          await completer.future.timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              sub.cancel();
            },
          );
        } catch (e) {
          debugPrint('Error playing audio (pass ${i + 1}): $e');
        }
      } else {
        // TTS fallback
        try {
          await _tts.stop();
          // Ensure language is correct if it changed
          await _tts.setLanguage(
            (currentLanguage.languageCode == 'ar' || currentLanguage.languageCode == 'dz') ? 'ar-SA' : 'en-US',
          );

          final completer = Completer<void>();
          _tts.setCompletionHandler(() {
            if (!completer.isCompleted) completer.complete();
          });
          await _tts.speak(localizedLabel);
          await completer.future.timeout(
            const Duration(seconds: 10),
            onTimeout: () {},
          );
        } catch (e) {
          debugPrint('Error playing TTS (pass ${i + 1}): $e');
        }
      }

      // Brief pause between plays
      if (i < 1) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  Future<void> _handleTileTap(CommunicationTile tile) async {
    if (_isProcessing) return; // Prevent double-taps during processing
    _isProcessing = true;

    final currentLanguage = ref.read(languageProvider);
    final localizedLabel = tile.getLocalizedLabel(currentLanguage.languageCode);

    HapticFeedback.mediumImpact();

    setState(() {
      _lastTappedLabel = localizedLabel;
      _lastTappedColor = tile.foregroundColor;
    });

    widget.onInteraction?.call();

    // Log the action asynchronously so it reaches the parent immediately
    unawaited(() async {
      try {
        final pairingState = ref.read(pairingStateProvider);
        final childId = pairingState.childId;

        if (childId != null) {
          final action = ActionItem(
            id: const Uuid().v4(),
            childId: childId,
            category: () {
              switch (tile.category) {
                case TileCategory.need:
                  return ActionCategory.need;
                case TileCategory.feeling:
                  return ActionCategory.feeling;
                case TileCategory.solution:
                  return ActionCategory.solution;
                case TileCategory.support:
                  return ActionCategory.support;
              }
            }(),
            iconName: CommunicationTile.nameFromIcon(tile.icon),
            colorHex:
                '#${tile.foregroundColor.value.toRadixString(16).substring(2).padLeft(6, '0')}',
            labelKey: tile.label,
            intensity: ActionIntensity.medium,
            isAcknowledged: false,
            createdAt: DateTime.now().toUtc(),
            imageUrl: tile.imageUrl,
            audioUrl: tile.audioUrl,
            labelAr: tile.labelAr,
          );

          await ref.read(databaseRepositoryProvider).actions.logAction(action);
        }
      } catch (e) {
        debugPrint('Action logging failed: $e');
      }
    }());

    if (!mounted) {
      _isProcessing = false;
      return;
    }

    // For FEELINGS (top-level): navigate to solutions sub-screen
    if (tile.category == TileCategory.feeling) {
      _playTwice(tile); // Start audio but don't wait for top-level feeling
      context.pushNamed(
        'feeling_detail',
        pathParameters: {'id': tile.id},
        queryParameters: {'label': localizedLabel},
      );
      _isProcessing = false;
      return;
    }

    // For NEEDS and SOLUTIONS: play sound 2x and wait at least 3s before going home
    final sensorySettings = ref.read(sensorySettingsProvider);
    final hasAudio =
        (tile.audioUrl != null && tile.audioUrl!.isNotEmpty) ||
        tile.label.isNotEmpty;

    if (hasAudio) {
      // Create a task that plays audio twice
      final audioTask = _playTwice(tile);

      // Show popup for at least 3 seconds
      final popupTask = ActionConfirmationPopup.show(
        context,
        tile: tile,
        languageCode: currentLanguage.languageCode,
        duration: const Duration(seconds: 3),
        isReducedMotion: sensorySettings.isReducedMotion,
      );

      // Wait for BOTH: audio to finish AND at least 3s of popup
      await Future.wait([audioTask, popupTask]);
    } else {
      // If no sound, wait 3 seconds with popup then go home
      await ActionConfirmationPopup.show(
        context,
        tile: tile,
        languageCode: currentLanguage.languageCode,
        duration: const Duration(seconds: 3),
        isReducedMotion: sensorySettings.isReducedMotion,
      );
    }

    _isProcessing = false;
  }

  @override
  Widget build(BuildContext context) {
    final displayTiles = widget.tiles;
    final sensorySettings = ref.watch(sensorySettingsProvider);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: GridView.builder(
            padding: const EdgeInsets.only(bottom: 100, top: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: displayTiles.length,
            itemBuilder: (context, index) {
              final tile = displayTiles[index];
              final isPressed = _pressedTiles[index] ?? false;
              final reducedMotion = sensorySettings.isReducedMotion;

              final scale = isPressed ? 0.95 : 1.0;
              final duration = reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200);

              final tileForegroundColor = sensorySettings.isHighContrast
                  ? Colors.black
                  : tile.foregroundColor;

              final currentLanguage = ref.watch(languageProvider);
              final localizedLabel = tile.getLocalizedLabel(
                currentLanguage.languageCode,
              );

              return Semantics(
                label: 'Choose $localizedLabel',
                hint: 'Double tap to select $localizedLabel',
                button: true,
                onTap: () => _handleTileTap(tile),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) =>
                        setState(() => _pressedTiles[index] = true),
                    onTapCancel: () =>
                        setState(() => _pressedTiles[index] = false),
                    onTapUp: (_) =>
                        setState(() => _pressedTiles[index] = false),
                    onTap: () => _handleTileTap(tile),
                    child: AnimatedScale(
                      scale: scale,
                      duration: duration,
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: reducedMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: sensorySettings.isHighContrast
                              ? Colors.white
                              : tile.backgroundColor.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(
                            GentleSanctuaryTheme.cardBorderRadius,
                          ),
                          boxShadow: sensorySettings.isHighContrast
                              ? null
                              : GentleSanctuaryTheme.ambientShadow,
                          border: sensorySettings.isHighContrast
                              ? Border.all(color: Colors.black, width: 3)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                margin: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: sensorySettings.isHighContrast
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(20),
                                  border: sensorySettings.isHighContrast
                                      ? Border.all(
                                          color: Colors.black,
                                          width: 1,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child:
                                        tile.imageUrl != null &&
                                            tile.imageUrl!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: tile.imageUrl!,
                                            placeholder: (context, url) =>
                                                const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                            errorWidget:
                                                (context, url, error) => Icon(
                                                  tile.icon,
                                                  size: 56,
                                                  color: tileForegroundColor,
                                                  semanticLabel:
                                                      '$localizedLabel icon',
                                                ),
                                            fit: BoxFit.contain,
                                          )
                                        : Icon(
                                            tile.icon,
                                            size: 64,
                                            color: tileForegroundColor,
                                            semanticLabel:
                                                '$localizedLabel icon',
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                tile.getLocalizedLabel(
                                  currentLanguage.languageCode,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: tileForegroundColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 22,
                                      letterSpacing: -0.5,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // ── Glassmorphic Speech Bar ─────────────────────────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: GlassmorphicSpeechBar(
            text: _lastTappedLabel,
            accentColor: _lastTappedColor,
            onClear: () => setState(() => _lastTappedLabel = ''),
          ),
        ),
      ],
    );
  }
}
