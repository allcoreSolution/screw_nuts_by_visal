import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/purchase_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/glossy_button.dart';
import 'themes_screen.dart';

/// Sound, vibration, theme and purchase-restore settings.
class SettingsScreen extends StatelessWidget {
  final GameStore store;
  const SettingsScreen({super.key, required this.store});

  Widget _card(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.outlineDark, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.boardCreamBg, AppTheme.boardCreamDark],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: OutlinedGameText('SETTINGS', fontSize: 26, strokeWidth: 4.5),
                          ),
                        ),
                        const SizedBox(width: 46),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        _card([
                          SwitchListTile(
                            key: const Key('sound_switch'),
                            value: store.soundEnabled,
                            onChanged: store.toggleSound,
                            title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.w700)),
                            secondary: const Icon(Icons.volume_up_rounded, color: AppTheme.outlineDark),
                            activeThumbColor: AppTheme.greenButtonTop,
                          ),
                          SwitchListTile(
                            key: const Key('haptics_switch'),
                            value: store.hapticsEnabled,
                            onChanged: store.toggleHaptics,
                            title: const Text('Vibration', style: TextStyle(fontWeight: FontWeight.w700)),
                            secondary: const Icon(Icons.vibration_rounded, color: AppTheme.outlineDark),
                            activeThumbColor: AppTheme.greenButtonTop,
                          ),
                        ]),
                        _card([
                          ListTile(
                            key: const Key('theme_tile'),
                            leading: const Icon(Icons.palette_rounded, color: AppTheme.outlineDark),
                            title: const Text('Theme', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(store.activeTheme.name),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              SoundService.instance.playButtonTap();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => ThemesScreen(store: store)),
                              );
                            },
                          ),
                          ListTile(
                            key: const Key('restore_tile'),
                            leading: const Icon(Icons.restore_rounded, color: AppTheme.outlineDark),
                            title: const Text('Restore Purchases', style: TextStyle(fontWeight: FontWeight.w700)),
                            onTap: () async {
                              SoundService.instance.playButtonTap();
                              final messenger = ScaffoldMessenger.of(context);
                              final n = await PurchaseService.instance.restore();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    n > 0
                                        ? 'Restored $n purchase(s).'
                                        : 'No purchases to restore.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ]),
                        _card([
                          ListTile(
                            leading: const Icon(Icons.emoji_events_rounded, color: AppTheme.outlineDark),
                            title: const Text('Levels cleared', style: TextStyle(fontWeight: FontWeight.w700)),
                            trailing: Text(
                              '${store.levelsWon}',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                          ),
                          const ListTile(
                            leading: Icon(Icons.info_outline_rounded, color: AppTheme.outlineDark),
                            title: Text('OnScrewNuts', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('Version 1.0.0'),
                          ),
                        ]),
                        if (kDebugMode)
                          _card([
                            ListTile(
                              key: const Key('debug_unlock_all_tile'),
                              leading: const Icon(Icons.lock_open_rounded, color: Color(0xFF7E22CE)),
                              title: const Text(
                                'Unlock All Levels (Debug)',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: const Text('Instant access to Easy through Legend (1-95)'),
                              onTap: () {
                                store.unlockAllLevelsForDebug();
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('All levels (1-95) unlocked!'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                              },
                            ),
                            ListTile(
                              key: const Key('debug_reset_progress_tile'),
                              leading: const Icon(Icons.restart_alt_rounded, color: Color(0xFFDC2626)),
                              title: const Text(
                                'Reset Level Progress (Debug)',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: const Text('Lock levels back to Level 1'),
                              onTap: () {
                                store.resetProgressForDebug();
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Progress reset to Level 1.'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                              },
                            ),
                          ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
