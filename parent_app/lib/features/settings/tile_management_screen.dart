import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:file_picker/file_picker.dart' as fp;
import 'package:uuid/uuid.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/language_provider.dart';

class TileManagementScreen extends ConsumerWidget {
  final String childId;
  const TileManagementScreen({super.key, required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final repo = ref.watch(databaseRepositoryProvider);

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Text(
                      ParentStrings.customizeBoard(lang),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder<List<CommunicationTile>>(
                  stream: repo.tiles.watchAllTiles(childId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('${ParentStrings.errorPrefix(lang)}${snapshot.error}'));
                    }

                    final tiles = snapshot.data ?? [];
                    if (tiles.isEmpty) {
                      return Center(child: Text(ParentStrings.noData(lang)));
                    }

                    return _buildTileGrid(context, ref, tiles, lang);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTileGrid(BuildContext context, WidgetRef ref, List<CommunicationTile> tiles, AppLanguage lang) {
    // Group tiles by category
    final categories = TileCategory.values.where((c) => c != TileCategory.solution).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final catTiles = tiles.where((t) => t.category == cat).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                children: [
                  Text(
                    _getCategoryLabel(cat, lang).toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.6),
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                  onPressed: () => _showAddTileDialog(context, ref, cat, lang, childId),
                    icon: const Icon(Symbols.add_circle, color: GentleSanctuaryTheme.primary),
                  ),
                ],
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: catTiles.length,
              itemBuilder: (context, idx) {
                 final tile = catTiles[idx];
                 return _TileCard(tile: tile, lang: lang, childId: childId);
              },
            ),
          ],
        );
      },
    );
  }

  String _getCategoryLabel(TileCategory cat, AppLanguage lang) {
    switch (cat) {
      case TileCategory.need: return ParentStrings.catNeeds(lang);
      case TileCategory.feeling: return ParentStrings.catFeelings(lang);
      case TileCategory.solution: return ParentStrings.catSolutions(lang);
      case TileCategory.support: return ParentStrings.catSupport(lang);
    }
  }

  void _showAddTileDialog(BuildContext context, WidgetRef ref, TileCategory category, AppLanguage lang, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddTileSheet(category: category, lang: lang, childId: childId),
    );
  }
}

class _TileCard extends ConsumerWidget {
  final CommunicationTile tile;
  final AppLanguage lang;
  final String childId;
  const _TileCard({required this.tile, required this.lang, required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = switch (tile.category) {
      TileCategory.need => GentleSanctuaryTheme.secondary,
      TileCategory.feeling => GentleSanctuaryTheme.primary,
      TileCategory.solution => GentleSanctuaryTheme.success,
      TileCategory.support => GentleSanctuaryTheme.tertiary,
    };

    return GestureDetector(
      onTap: () => _showEditTileSheet(context, ref, tile, lang, childId),
      child: Container(
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (tile.imageUrl != null && tile.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: tile.imageUrl!.startsWith('http')
                  ? Image.network(
                      tile.imageUrl!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(Symbols.image_not_supported, color: color, size: 40),
                    )
                  : Image.file(
                      File(tile.imageUrl!),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(Symbols.image_not_supported, color: color, size: 40),
                    ),
              )
            else
              Icon(Symbols.image, color: color.withValues(alpha: 0.3), size: 40),
            const SizedBox(height: 12),
            Text(
              tile.label,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTileSheet(BuildContext context, WidgetRef ref, CommunicationTile tile, AppLanguage lang, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddTileSheet(tile: tile, category: tile.category, lang: lang, childId: childId),
    );
  }
}

class _AddTileSheet extends ConsumerStatefulWidget {
  final CommunicationTile? tile;
  final TileCategory category;
  final AppLanguage lang;
  final String childId;
  final String? parentTileId;
  const _AddTileSheet({this.tile, required this.category, required this.lang, required this.childId, this.parentTileId});

  @override
  ConsumerState<_AddTileSheet> createState() => _AddTileSheetState();
}

class _AddTileSheetState extends ConsumerState<_AddTileSheet> {
  late TextEditingController _labelController;
  String? _imagePath;
  String? _audioPath;
  bool _isSaving = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isPlaying = false;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.tile?.label);
    _imagePath = widget.tile?.imageUrl;
    _audioPath = widget.tile?.audioUrl;
    
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _labelController.dispose();
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = path.basename(image.path);
      final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
      
      setState(() {
        _imagePath = savedImage.path;
      });
    }
  }

  Future<void> _pickAudio() async {
    final result = await fp.FilePicker.pickFiles(
      type: fp.FileType.audio,
    );
    if (result != null && result.files.single.path != null) {
      if (_isPlaying) await _audioPlayer.stop();
      if (_isRecording) await _toggleRecord();
      setState(() {
        _audioPath = result.files.single.path;
      });
    }
  }

  Future<void> _toggleRecord() async {
    try {
      if (await Permission.microphone.request().isGranted) {
        if (_isPlaying) await _audioPlayer.stop();
        
        if (_isRecording) {
          final path = await _audioRecorder.stop();
          setState(() {
            _isRecording = false;
            if (path != null) _audioPath = path;
          });
        } else {
          final appDir = await getApplicationDocumentsDirectory();
          final fileName = 'record_${DateTime.now().millisecondsSinceEpoch}.m4a';
          final filePath = '${appDir.path}/$fileName';
          
          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path: filePath,
          );
          
          setState(() {
            _isRecording = true;
            _audioPath = null;
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Microphone permission denied')));
        }
      }
    } catch (e) {
      debugPrint('Recording error: $e');
    }
  }

  Future<void> _toggleAudio() async {
    if (_audioPath == null) return;
    
    if (_isPlaying) {
      await _audioPlayer.stop();
    } else {
      if (_audioPath!.startsWith('http')) {
        await _audioPlayer.play(UrlSource(_audioPath!));
      } else {
        await _audioPlayer.play(DeviceFileSource(_audioPath!));
      }
    }
  }

  Future<void> _save() async {
    if (_labelController.text.isEmpty) {
      print('TileManagementScreen: Cannot save, label is empty');
      return;
    }
    
    print('TileManagementScreen: Starting save process for label: ${_labelController.text}');
    setState(() => _isSaving = true);
    
    try {
      final repo = ref.read(databaseRepositoryProvider);
      
      String? finalImageUrl = widget.tile?.imageUrl;
      String? finalAudioUrl = widget.tile?.audioUrl;

      // Upload image if changed
      if (_imagePath != null && _imagePath != widget.tile?.imageUrl) {
        if (_imagePath!.startsWith('http')) {
          print('TileManagementScreen: Using existing image URL: $_imagePath');
          finalImageUrl = _imagePath;
        } else {
          final file = File(_imagePath!);
          if (await file.exists()) {
            print('TileManagementScreen: Uploading image from path: $_imagePath');
            final bytes = await file.readAsBytes();
            final ext = path.extension(_imagePath!).isNotEmpty ? path.extension(_imagePath!) : '.jpg';
            final fileName = 'tile_${DateTime.now().millisecondsSinceEpoch}$ext';
            finalImageUrl = await repo.tiles.uploadTileImage(fileName, bytes);
            print('TileManagementScreen: Image uploaded successfully: $finalImageUrl');
          } else {
            print('TileManagementScreen: Image file does not exist at path: $_imagePath');
          }
        }
      }

      // Upload audio if changed
      if (_audioPath != null && _audioPath != widget.tile?.audioUrl) {
        if (_audioPath!.startsWith('http')) {
          print('TileManagementScreen: Using existing audio URL: $_audioPath');
          finalAudioUrl = _audioPath;
        } else {
          final file = File(_audioPath!);
          if (await file.exists()) {
            print('TileManagementScreen: Uploading audio from path: $_audioPath');
            final bytes = await file.readAsBytes();
            final ext = path.extension(_audioPath!).isNotEmpty ? path.extension(_audioPath!) : '.m4a';
            final fileName = 'audio_${DateTime.now().millisecondsSinceEpoch}$ext';
            finalAudioUrl = await repo.tiles.uploadAudio(fileName, bytes);
            print('TileManagementScreen: Audio uploaded successfully: $finalAudioUrl');
          } else {
            print('TileManagementScreen: Audio file does not exist at path: $_audioPath');
          }
        }
      }

      // Create or update tile
      if (widget.tile != null && widget.tile!.isCustom) {
        print('TileManagementScreen: Updating existing custom tile: ${widget.tile!.id}');
        final updatedTile = widget.tile!.copyWith(
          label: _labelController.text,
          imageUrl: finalImageUrl,
          audioUrl: finalAudioUrl,
        );
        await repo.tiles.updateTile(updatedTile);
      } else {
        print('TileManagementScreen: Creating new custom tile for category: ${widget.category}');
        final color = switch (widget.category) {
          TileCategory.need => GentleSanctuaryTheme.secondary,
          TileCategory.feeling => GentleSanctuaryTheme.primary,
          TileCategory.solution => GentleSanctuaryTheme.success,
          TileCategory.support => GentleSanctuaryTheme.tertiary,
        };
        
        final newTile = CommunicationTile(
          id: const Uuid().v4(),
          label: _labelController.text,
          category: widget.category,
          imageUrl: finalImageUrl,
          audioUrl: finalAudioUrl,
          icon: widget.tile?.icon ?? Symbols.help,
          backgroundColor: color,
          foregroundColor: Colors.white,
          isCustom: true,
          originalTileId: widget.tile != null && !widget.tile!.isCustom ? widget.tile!.id : null,
          parentTileId: widget.parentTileId,
        );
        await repo.tiles.createTile(widget.childId, newTile);
      }
      
      print('TileManagementScreen: Save complete, popping sheet');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      print('TileManagementScreen: ERROR DURING SAVE: $e');
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving tile: $e'),
            backgroundColor: GentleSanctuaryTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _delete() async {
    if (widget.tile == null) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ParentStrings.deleteTile(widget.lang)),
        content: Text(ParentStrings.deleteConfirm(widget.lang)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(ParentStrings.cancel(widget.lang))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(ParentStrings.delete(widget.lang), style: const TextStyle(color: GentleSanctuaryTheme.error)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(databaseRepositoryProvider);
      await repo.tiles.deleteTile(widget.tile!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 40),
      decoration: const BoxDecoration(
        color: GentleSanctuaryTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.tile != null ? ParentStrings.editTile(lang) : ParentStrings.addTile(lang),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
              ),
              const Spacer(),
              if (widget.tile != null)
                IconButton(
                  onPressed: _delete,
                  icon: const Icon(Symbols.delete, color: GentleSanctuaryTheme.error),
                ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Image Picker Area
          Center(
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: GentleSanctuaryTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: GentleSanctuaryTheme.surfaceContainerHighest),
                  boxShadow: GentleSanctuaryTheme.ambientShadow,
                ),
                child: _imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: _imagePath!.startsWith('http')
                          ? Image.network(_imagePath!, fit: BoxFit.cover)
                          : Image.file(File(_imagePath!), fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Symbols.add_photo_alternate, size: 32, color: GentleSanctuaryTheme.primary),
                          const SizedBox(height: 8),
                          Text(ParentStrings.pickImage(lang), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Audio Picker Area
          Center(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GestureDetector(
                  onTap: _pickAudio,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: GentleSanctuaryTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: GentleSanctuaryTheme.surfaceContainerHighest),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Symbols.audiotrack, size: 24, color: _audioPath != null ? GentleSanctuaryTheme.success : GentleSanctuaryTheme.primary),
                        const SizedBox(width: 8),
                        Text(_audioPath != null ? "Audio Selected" : "Select Audio", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _toggleRecord,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _isRecording ? GentleSanctuaryTheme.error.withOpacity(0.1) : GentleSanctuaryTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _isRecording ? GentleSanctuaryTheme.error : GentleSanctuaryTheme.surfaceContainerHighest),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_isRecording ? Symbols.stop_circle : Symbols.mic, size: 24, color: _isRecording ? GentleSanctuaryTheme.error : GentleSanctuaryTheme.primary),
                        const SizedBox(width: 8),
                        Text(_isRecording ? "Recording..." : "Record", style: TextStyle(fontWeight: FontWeight.bold, color: _isRecording ? GentleSanctuaryTheme.error : null)),
                      ],
                    ),
                  ),
                ),
                if (_audioPath != null) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: _toggleAudio,
                    icon: Icon(_isPlaying ? Symbols.stop_circle : Symbols.play_circle),
                    color: GentleSanctuaryTheme.primary,
                    iconSize: 32,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Label Input
          Text(
            ParentStrings.tileLabel(lang).toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelController,
            decoration: InputDecoration(
              hintText: ParentStrings.labelHint(lang),
              filled: true,
              fillColor: GentleSanctuaryTheme.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          if (widget.category == TileCategory.feeling && widget.tile != null)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context); // Close the current sheet first
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => _ManageSolutionsSheet(
                      feelingTile: widget.tile!,
                      lang: lang,
                      childId: widget.childId,
                    ),
                  );
                },
                icon: const Icon(Symbols.list_alt, color: GentleSanctuaryTheme.primary),
                label: Text(
                  ParentStrings.manageSolutions(lang),
                  style: const TextStyle(fontWeight: FontWeight.w800, color: GentleSanctuaryTheme.primary, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: GentleSanctuaryTheme.primary, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            
          const SizedBox(height: 16),
          // Save Button
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: GentleSanctuaryTheme.onSurface,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: _isSaving 
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(ParentStrings.save(lang), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageSolutionsSheet extends ConsumerWidget {
  final CommunicationTile feelingTile;
  final AppLanguage lang;
  final String childId;

  const _ManageSolutionsSheet({
    required this.feelingTile,
    required this.lang,
    required this.childId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(databaseRepositoryProvider);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      decoration: const BoxDecoration(
        color: GentleSanctuaryTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ParentStrings.solutionsFor(lang, feelingTile.label),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
                ),
              ),
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => _AddTileSheet(
                      category: TileCategory.solution,
                      lang: lang,
                      childId: childId,
                      parentTileId: feelingTile.id,
                    ),
                  );
                },
                icon: const Icon(Symbols.add_circle, color: GentleSanctuaryTheme.primary, size: 32),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<CommunicationTile>>(
              stream: repo.tiles.watchSubTiles(childId, feelingTile.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('${ParentStrings.errorPrefix(lang)}${snapshot.error}'));
                }

                var tiles = snapshot.data ?? [];
                
                // fallback to default solutions if none exist
                if (tiles.isEmpty) {
                   tiles = CommunicationTile.defaultSolutions[feelingTile.originalTileId ?? feelingTile.id] ?? [];
                }

                if (tiles.isEmpty) {
                  return Center(child: Text(ParentStrings.noData(lang)));
                }

                return GridView.builder(
                  padding: const EdgeInsets.only(bottom: 40),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: tiles.length,
                  itemBuilder: (context, idx) {
                    final tile = tiles[idx];
                    return _TileCard(tile: tile, lang: lang, childId: childId);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
