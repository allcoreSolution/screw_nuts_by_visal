import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../models/game_models.dart';
import '../../services/purchase_service.dart';
import '../../services/sound_service.dart';
import '../../state/game_store.dart';
import '../widgets/cartoon_icons.dart';
import '../widgets/developer_credit_badge.dart';
import 'themes_screen.dart';

/// Vibrant 3D Cartoon Settings Screen with outdoor sky-garden backdrop,
/// glossy blue SETTINGS banner + golden gear, golden-beveled warm-cream cards,
/// custom 3D icons, ON/OFF pill switches, trophy pill, and branded developer footer.
class SettingsScreen extends StatelessWidget {
  final GameStore store;
  const SettingsScreen({super.key, required this.store});

  Widget _goldenCard(List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFEA82), Color(0xFFF6B524), Color(0xFFD9800A)],
            stops: [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFB35D00), width: 1.8),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF9C4E00),
              offset: Offset(0, 4.0),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              offset: const Offset(0, 7),
              blurRadius: 12,
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(4.2),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFFEF8), Color(0xFFFFF6DE), Color(0xFFFFEEC6)],
              stops: [0.0, 0.55, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Container(
                    height: 1.2,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: const Color(0xFFE7D0A0).withValues(alpha: 0.72),
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingsRow({
    Key? key,
    required Widget leading,
    required String title,
    String? subtitle,
    Color titleColor = const Color(0xFF1F1B18),
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          SizedBox(width: 42, height: 38, child: Center(child: leading)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                    height: 1.15,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5A5248),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );

    if (onTap == null) {
      return KeyedSubtree(key: key, child: content);
    }
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: store.meta,
      builder: (context, _, _) {
        final allLevelsUnlocked = LevelTier.values.every(store.isTierFullyUnlocked);

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Bright 3D Outdoor Sky & Cartoon Garden Backdrop
              const RepaintBoundary(
                child: CustomPaint(
                  painter: _SettingsGardenBackdropPainter(),
                  child: SizedBox.expand(),
                ),
              ),

              // 2. Foreground Header + Scrollable Golden Cards + Star Credit Pill
              SafeArea(
                child: Column(
                  children: [
                    _buildTopHeader(context),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                        children: [
                          // Card 1: Audio & Vibration Toggles
                          _goldenCard([
                            _settingsRow(
                              key: const Key('sound_switch'),
                              leading: const _Settings3DIcon(kind: _IconKind.speaker),
                              title: 'Sound Effects',
                              trailing: _GlossyPillToggle(
                                value: store.soundEnabled,
                                onTop: const Color(0xFF6EF026),
                                onBottom: const Color(0xFF21A60E),
                                onRim: const Color(0xFF146605),
                                onChanged: (v) {
                                  store.toggleSound(v);
                                  SoundService.instance.playButtonTap();
                                },
                              ),
                              onTap: () {
                                store.toggleSound(!store.soundEnabled);
                                SoundService.instance.playButtonTap();
                              },
                            ),
                            _settingsRow(
                              key: const Key('haptics_switch'),
                              leading: const _Settings3DIcon(kind: _IconKind.vibration),
                              title: 'Vibration',
                              trailing: _GlossyPillToggle(
                                value: store.hapticsEnabled,
                                onTop: const Color(0xFF6EF026),
                                onBottom: const Color(0xFF21A60E),
                                onRim: const Color(0xFF146605),
                                onChanged: (v) {
                                  store.toggleHaptics(v);
                                  SoundService.instance.playButtonTap();
                                },
                              ),
                              onTap: () {
                                store.toggleHaptics(!store.hapticsEnabled);
                                SoundService.instance.playButtonTap();
                              },
                            ),
                          ]),

                          // Card 2: Theme & Restore Purchases
                          _goldenCard([
                            _settingsRow(
                              key: const Key('theme_tile'),
                              leading: const _Settings3DIcon(kind: _IconKind.palette),
                              title: 'Theme',
                              subtitle: store.activeTheme.name,
                              trailing: const _GlossyBlueChevron(),
                              onTap: () {
                                SoundService.instance.playButtonTap();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ThemesScreen(store: store),
                                  ),
                                );
                              },
                            ),
                            _settingsRow(
                              key: const Key('restore_tile'),
                              leading: const _Settings3DIcon(kind: _IconKind.restore),
                              title: 'Restore Purchases',
                              titleColor: const Color(0xFF103166),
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

                          // Card 3: Stats, Official Logo & Developer Info
                          _goldenCard([
                            _settingsRow(
                              leading: const _Settings3DIcon(kind: _IconKind.trophy),
                              title: 'Levels cleared',
                              trailing: _GoldenCounterPill(count: store.levelsWon),
                            ),
                            _settingsRow(
                              leading: const OnScrewNutsLogo(
                                key: Key('settings_app_logo'),
                                size: 40,
                                showShadow: false,
                              ),
                              title: 'OnScrewNuts',
                              titleColor: const Color(0xFF103166),
                              subtitle: 'Version 1.0.0',
                            ),
                            _settingsRow(
                              key: const Key('settings_developer_tile'),
                              leading: const _Settings3DIcon(kind: _IconKind.code),
                              title: 'Developer',
                              subtitle: kDeveloperCreditText,
                            ),
                            _settingsRow(
                              key: const Key('privacy_policy_tile'),
                              leading: const _Settings3DIcon(kind: _IconKind.privacy),
                              title: 'Privacy Policy',
                              subtitle: 'Local data & store compliance',
                              trailing: const _GlossyBlueChevron(),
                              onTap: () {
                                SoundService.instance.playButtonTap();
                                _showPrivacyPolicyDialog(context);
                              },
                            ),
                          ]),

                          // Card 4: Debug Unlock & Reset Controls
                          if (kDebugMode)
                            _goldenCard([
                              _settingsRow(
                                key: const Key('debug_unlock_all_tile'),
                                leading: const _Settings3DIcon(kind: _IconKind.padlock),
                                title: 'Unlock All Levels (Debug)',
                                subtitle: 'Instant access to all 6 tiers (1-500)',
                                trailing: _GlossyPillToggle(
                                  value: allLevelsUnlocked,
                                  onTop: const Color(0xFFB35CFF),
                                  onBottom: const Color(0xFF751BD6),
                                  onRim: const Color(0xFF470B8A),
                                  offTop: const Color(0xFF9F5AF2),
                                  offBottom: const Color(0xFF6A1BC2),
                                  offRim: const Color(0xFF420A80),
                                  onChanged: (_) => _triggerDebugUnlockAll(context),
                                ),
                                onTap: () => _triggerDebugUnlockAll(context),
                              ),
                              _settingsRow(
                                key: const Key('debug_reset_progress_tile'),
                                leading: const _Settings3DIcon(kind: _IconKind.reset),
                                title: 'Reset Level Progress (Debug)',
                                subtitle: 'Lock levels back to Level 1',
                                trailing: const _GlossyRedResetPill(),
                                onTap: () {
                                  SoundService.instance.playButtonTap();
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

                          // Bottom Golden Star Credit Pill matching reference
                          const SizedBox(height: 2),
                          const _GoldenStarFooterCredit(
                            key: Key('settings_developer_credit'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _triggerDebugUnlockAll(BuildContext context) {
    SoundService.instance.playButtonTap();
    store.unlockAllLevelsForDebug();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('All 500 levels unlocked!'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.privacy_tip_rounded, color: Color(0xFF1576ED)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Privacy Policy',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'OnScrewNuts (com.allcore.onscrewnuts) is developed by Vishal Chauhan.\n\n'
            '• Local Storage Only: Your game progress, unlocked levels, coins, stars, and sound '
            'preferences are stored locally on your device.\n\n'
            '• Personal Data: We do not collect, sell, or share personal information such as your '
            'name, email, contacts, or precise location.\n\n'
            '• Optional Services: If in-app purchases or ads are enabled via Google Play, Google '
            'handles billing and ad preferences under Google Privacy Policy.\n\n'
            '• Contact & Full Policy: Allcore Solution\n'
            'https://allcoresolution.github.io/PrivacyPolicyOnScrewNuts/',
            style: TextStyle(fontSize: 13.5, height: 1.45, color: Color(0xFF334155)),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              SoundService.instance.playButtonTap();
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1576ED),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('OK', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          // Left Golden-Rimmed Glossy 3D Blue Back Button
          GestureDetector(
            key: const Key('settings_back_btn'),
            onTap: () {
              SoundService.instance.playButtonTap();
              Navigator.of(context).pop();
            },
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFEE85), Color(0xFFE89812)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: const Color(0xFF9C4E00), width: 1.8),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFF7D3B00),
                    offset: Offset(0, 3.2),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.24),
                    offset: const Offset(0, 5),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF47B6FF), Color(0xFF1472E8), Color(0xFF0A45A8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 26,
                  shadows: [
                    Shadow(color: Color(0x9906245C), offset: Offset(0, 1.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Center Glossy 3D Royal-Blue SETTINGS Capsule Banner
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF44B4FF), Color(0xFF1876EB), Color(0xFF0B4AB5)],
                  stops: [0.0, 0.52, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF9AD5FF), width: 2.2),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFF072D75),
                    offset: Offset(0, 4.0),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: const Offset(0, 6),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 3,
                    left: 18,
                    right: 18,
                    height: 11,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.48),
                            Colors.white.withValues(alpha: 0.04),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const Text(
                    'SETTINGS',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(color: Color(0xFF072866), offset: Offset(-1.4, -1.4)),
                        Shadow(color: Color(0xFF072866), offset: Offset(1.4, -1.4)),
                        Shadow(color: Color(0xFF072866), offset: Offset(-1.4, 1.4)),
                        Shadow(color: Color(0xFF072866), offset: Offset(1.4, 1.4)),
                        Shadow(color: Color(0xFF051C4A), offset: Offset(0, 3.0)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Right Chunky 3D Golden Gear Emblem
          const SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(painter: _GoldenGearPainter()),
          ),
        ],
      ),
    );
  }
}

/// Chunky 3D Glossy ON/OFF Pill Switch (matches bright green Sound/Vibration & purple Debug switches).
class _GlossyPillToggle extends StatelessWidget {
  final bool value;
  final Color onTop;
  final Color onBottom;
  final Color onRim;
  final Color offTop;
  final Color offBottom;
  final Color offRim;
  final ValueChanged<bool> onChanged;

  const _GlossyPillToggle({
    required this.value,
    required this.onTop,
    required this.onBottom,
    required this.onRim,
    this.offTop = const Color(0xFFA6B0BD),
    this.offBottom = const Color(0xFF778291),
    this.offRim = const Color(0xFF4B5563),
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final top = value ? onTop : offTop;
    final bottom = value ? onBottom : offBottom;
    final rim = value ? onRim : offRim;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        width: 78,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 3.5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [top, bottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: rim, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: rim.withValues(alpha: 0.55),
              offset: const Offset(0, 2.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: value ? Alignment.centerLeft : Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(left: value ? 9 : 0, right: value ? 0 : 7),
                child: Text(
                  value ? 'ON' : 'OFF',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    shadows: [
                      Shadow(color: Color(0x88000000), offset: Offset(0, 1.2)),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFE6ECF5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  border: Border.all(color: rim.withValues(alpha: 0.45), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      offset: const Offset(0, 1.5),
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlossyBlueChevron extends StatelessWidget {
  const _GlossyBlueChevron();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF4AB8FF), Color(0xFF1575EB), Color(0xFF0A47B5)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: const Color(0xFF0A3D94), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0xFF09317A), offset: Offset(0, 2.4), blurRadius: 0),
        ],
      ),
      child: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
    );
  }
}

class _GoldenCounterPill extends StatelessWidget {
  final int count;
  const _GoldenCounterPill({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 74),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEE70), Color(0xFFFFC11E), Color(0xFFE68C00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFB35D00), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0xFFB35D00), offset: Offset(0, 2.6), blurRadius: 0),
        ],
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          '$count',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF422003),
            height: 1.05,
          ),
        ),
      ),
    );
  }
}

class _GlossyRedResetPill extends StatelessWidget {
  const _GlossyRedResetPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 34,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF666E), Color(0xFFE5222E), Color(0xFFB30C17)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF820710), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0xFF820710), offset: Offset(0, 2.6), blurRadius: 0),
        ],
      ),
      child: const Center(
        child: Text(
          'Reset',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(color: Color(0x885C040A), offset: Offset(0, 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldenStarFooterCredit extends StatelessWidget {
  const _GoldenStarFooterCredit({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF399), Color(0xFFFFCE47), Color(0xFFEB9B16)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF9C5200), width: 2.0),
          boxShadow: [
            const BoxShadow(
              color: Color(0xFF8C4500),
              offset: Offset(0, 3.2),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              offset: const Offset(0, 5),
              blurRadius: 8,
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_rounded,
              size: 19,
              color: Color(0xFFFFE53B),
              shadows: [
                Shadow(color: Color(0xFF7A3800), offset: Offset(-1, -1)),
                Shadow(color: Color(0xFF7A3800), offset: Offset(1, -1)),
                Shadow(color: Color(0xFF7A3800), offset: Offset(-1, 1)),
                Shadow(color: Color(0xFF7A3800), offset: Offset(1, 1)),
              ],
            ),
            SizedBox(width: 7),
            Flexible(
              child: Text(
                kDeveloperCreditText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFF421E03),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _IconKind { speaker, vibration, palette, restore, trophy, code, privacy, padlock, reset }

/// Custom glossy 3D cartoon icons matching each Settings row in the reference screenshot.
class _Settings3DIcon extends StatelessWidget {
  final _IconKind kind;
  const _Settings3DIcon({required this.kind});

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case _IconKind.speaker:
        return const _GlossyBlueBadgeIcon(icon: Icons.volume_up_rounded);
      case _IconKind.vibration:
        return const _GlossyBlueBadgeIcon(icon: Icons.vibration_rounded);
      case _IconKind.restore:
        return const _GlossyBlueBadgeIcon(icon: Icons.history_rounded);
      case _IconKind.code:
        return const _GlossyBlueBadgeIcon(icon: Icons.code_rounded);
      case _IconKind.privacy:
        return const _GlossyBlueBadgeIcon(icon: Icons.verified_user_rounded);
      case _IconKind.palette:
        return const SizedBox(
          width: 38,
          height: 36,
          child: CustomPaint(painter: _CartoonPalettePainter()),
        );
      case _IconKind.trophy:
        return const SizedBox(
          width: 38,
          height: 36,
          child: CustomPaint(painter: _CartoonTrophyPainter()),
        );
      case _IconKind.padlock:
        return Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: const LinearGradient(
              colors: [Color(0xFFC878FF), Color(0xFF8322E6)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(color: const Color(0xFF4A0D8F), width: 1.6),
            boxShadow: const [
              BoxShadow(color: Color(0xFF4A0D8F), offset: Offset(0, 2.2), blurRadius: 0),
            ],
          ),
          child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
        );
      case _IconKind.reset:
        return const Icon(
          Icons.autorenew_rounded,
          color: Color(0xFFE5222E),
          size: 32,
          shadows: [
            Shadow(color: Color(0x668C0810), offset: Offset(0, 2.0)),
          ],
        );
    }
  }
}

class _GlossyBlueBadgeIcon extends StatelessWidget {
  final IconData icon;
  const _GlossyBlueBadgeIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFF4DC4FF), Color(0xFF1576ED), Color(0xFF0B46B0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: Icon(
        icon,
        size: 31,
        color: Colors.white,
        shadows: const [
          Shadow(color: Color(0x66072866), offset: Offset(0, 2.0)),
        ],
      ),
    );
  }
}

class _CartoonPalettePainter extends CustomPainter {
  const _CartoonPalettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.48, size.height * 0.56);
    final oval = Rect.fromCenter(center: c, width: size.width * 0.86, height: size.height * 0.72);
    // Drop shadow
    canvas.drawOval(
      oval.shift(const Offset(0, 2.2)),
      Paint()..color = const Color(0xFF9C5500).withValues(alpha: 0.45),
    );
    // Warm wooden palette body
    canvas.drawOval(
      oval,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFE57F), Color(0xFFF6B72E), Color(0xFFD9820B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(oval),
    );
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF8C4600),
    );
    // Paint dots (red, green, blue, yellow)
    final dots = [
      (Offset(c.dx - 8, c.dy - 5), const Color(0xFFEF233C)),
      (Offset(c.dx + 1, c.dy - 8), const Color(0xFF22C55E)),
      (Offset(c.dx + 9, c.dy - 2), const Color(0xFF2563EB)),
      (Offset(c.dx - 7, c.dy + 5), const Color(0xFFF97316)),
    ];
    for (final d in dots) {
      canvas.drawCircle(d.$1, 3.2, Paint()..color = d.$2);
    }
    // Thumb hole
    canvas.drawCircle(
      Offset(c.dx + 4, c.dy + 6),
      3.4,
      Paint()..color = const Color(0xFFFFF6DE),
    );
    // Diagonal blue paintbrush across top-right
    canvas.save();
    canvas.translate(c.dx + 4, c.dy - 4);
    canvas.rotate(-0.78);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-12, -2.5, 24, 5), const Radius.circular(2.5)),
      Paint()..color = const Color(0xFF1D7AF2),
    );
    canvas.drawCircle(const Offset(-12, 0), 3.2, Paint()..color = const Color(0xFFEF233C));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CartoonTrophyPainter extends CustomPainter {
  const _CartoonTrophyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFF8C4500);
    final goldFill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF59D), Color(0xFFFFC11E), Color(0xFFDB7A00)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    // Left & right handles
    final handlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = const Color(0xFFE6900C);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - 10, 13), width: 11, height: 12),
      math.pi / 2,
      math.pi,
      false,
      handlePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + 10, 13), width: 11, height: 12),
      -math.pi / 2,
      math.pi,
      false,
      handlePaint,
    );

    // Cup body
    final cup = Path()
      ..moveTo(cx - 11, 5)
      ..lineTo(cx + 11, 5)
      ..quadraticBezierTo(cx + 10, 21, cx, 23)
      ..quadraticBezierTo(cx - 10, 21, cx - 11, 5)
      ..close();
    canvas.drawPath(cup, goldFill);
    canvas.drawPath(cup, outline);

    // Stem + Base pedestal
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, 26), width: 5, height: 6), goldFill);
    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 31), width: 18, height: 6),
      const Radius.circular(3),
    );
    canvas.drawRRect(base, goldFill);
    canvas.drawRRect(base, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoldenGearPainter extends CustomPainter {
  const _GoldenGearPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.45;
    final innerR = size.width * 0.34;
    final gearPath = Path();
    const teeth = 8;
    for (int i = 0; i < teeth * 4; i++) {
      final a = (i / (teeth * 4)) * math.pi * 2;
      final isOuter = (i % 4 == 1 || i % 4 == 2);
      final r = isOuter ? outerR : innerR;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        gearPath.moveTo(pt.dx, pt.dy);
      } else {
        gearPath.lineTo(pt.dx, pt.dy);
      }
    }
    gearPath.close();

    // 3D bottom extrusion
    canvas.drawPath(
      gearPath.shift(const Offset(0, 3.0)),
      Paint()..color = const Color(0xFF9C4E00),
    );
    // Glossy golden fill
    canvas.drawPath(
      gearPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF385), Color(0xFFFFBE18), Color(0xFFDB7A00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      gearPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFF8C4300),
    );
    // Center hole
    canvas.drawCircle(c, size.width * 0.14, Paint()..color = const Color(0xFF6B3409));
    canvas.drawCircle(
      c,
      size.width * 0.14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFD84D),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cheerful 3D Cartoon Sky & Lush Green Garden Backdrop matching the uploaded Settings reference.
class _SettingsGardenBackdropPainter extends CustomPainter {
  const _SettingsGardenBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Bright sunny blue sky gradient
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF28A4FF), Color(0xFF72D2FF), Color(0xFFC5F0FF), Color(0xFF7FD94B)],
          stops: [0.0, 0.34, 0.70, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // 2. Soft fluffy white clouds along top-left & top-right
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    for (final c in [
      (Offset(w * 0.08, h * 0.14), 34.0),
      (Offset(w * 0.18, h * 0.16), 24.0),
      (Offset(w * 0.94, h * 0.15), 36.0),
      (Offset(w * 0.84, h * 0.17), 24.0),
    ]) {
      canvas.drawCircle(c.$1, c.$2, cloudPaint);
    }

    // 3. Soft sunlit cartoon green foliage / trees framing left & right edges
    final deepGreen = Paint()..color = const Color(0xFF2AA324).withValues(alpha: 0.78);
    final brightGreen = Paint()..color = const Color(0xFF62D42E).withValues(alpha: 0.85);
    final limeHighlight = Paint()..color = const Color(0xFFA2F24A).withValues(alpha: 0.65);

    for (final b in [
      (Offset(-10, h * 0.36), 54.0),
      (Offset(14, h * 0.42), 38.0),
      (Offset(w + 10, h * 0.38), 52.0),
      (Offset(w - 14, h * 0.48), 40.0),
      (Offset(-8, h * 0.76), 56.0),
      (Offset(w + 8, h * 0.78), 56.0),
    ]) {
      canvas.drawCircle(b.$1, b.$2, deepGreen);
      canvas.drawCircle(b.$1.translate(0, -8), b.$2 * 0.78, brightGreen);
      canvas.drawCircle(b.$1.translate(-4, -15), b.$2 * 0.45, limeHighlight);
    }

    // 4. Warm wooden garden fence pickets peeking on bottom-right & bottom-left
    final fencePaint = Paint()..color = const Color(0xFFC97B35).withValues(alpha: 0.75);
    for (final x in [w * 0.03, w * 0.92, w * 0.97]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, h * 0.60, 14, h * 0.22), const Radius.circular(6)),
        fencePaint,
      );
    }

    // 5. Lush rolling green grass hills along the bottom
    final hillPath = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.25, h * 0.82, w * 0.50, h * 0.87)
      ..quadraticBezierTo(w * 0.78, h * 0.92, w, h * 0.85)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      hillPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7CE835), Color(0xFF3CB018), Color(0xFF1F7A0A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, h * 0.82, w, h * 0.18)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
