import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/tactile_button.dart';
import 'arena_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    this.matchHistory = const [],
    this.onMatchCompleted,
  });

  final List<MatchResult> matchHistory;
  final ValueChanged<MatchResult>? onMatchCompleted;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const List<String> _p1Avatars = ['🦊', '🦁', '🐱', '🤖'];
  static const List<String> _p2Avatars = ['🐼', '🐨', '🐲', '🐻'];

  GameMode _selectedMode = GameMode.passAndPlay;
  CardThemePack _selectedTheme = CardThemePack.animals;
  GridSizeOption _selectedGrid = GridSizeOption.classic4x4;
  TurnDurationOption _selectedDuration = TurnDurationOption.fifteenSeconds;

  String _p1Avatar = '🦊';
  String _p2Avatar = '🐲';
  late final TextEditingController _p1NameController;
  late final TextEditingController _p2NameController;
  final FocusNode _p1Focus = FocusNode();
  final FocusNode _p2Focus = FocusNode();

  String? _roomCode;
  final List<MatchResult> _localHistory = [];

  @override
  void initState() {
    super.initState();
    _p1NameController = TextEditingController(text: 'Kurnaz Tilki');
    _p2NameController = TextEditingController(text: 'Ateş Ejderi');
    _localHistory.addAll(widget.matchHistory);
  }

  @override
  void dispose() {
    _p1NameController.dispose();
    _p2NameController.dispose();
    _p1Focus.dispose();
    _p2Focus.dispose();
    super.dispose();
  }

  void _selectMode(GameMode mode) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedMode = mode;
      if (mode == GameMode.onlineRoom && _roomCode == null) {
        _roomCode = _generateRoomCode();
      }
      if (mode == GameMode.randomMatch && _p2NameController.text == 'Ateş Ejderi') {
        _p2NameController.text = 'Siber Rakip';
        _p2Avatar = '🐼';
      } else if (mode == GameMode.passAndPlay && _p2NameController.text == 'Siber Rakip') {
        _p2NameController.text = 'Ateş Ejderi';
        _p2Avatar = '🐲';
      }
    });

    if (mode == GameMode.onlineRoom) {
      _showOnlineRoomSheet();
    }
  }

  String _generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = math.Random();
    return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  void _showOnlineRoomSheet() {
    final code = _roomCode ?? _generateRoomCode();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.hub_rounded,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text('Özel Düello Odası', style: AppTextStyles.headlineSm),
              const SizedBox(height: 6),
              Text(
                'Arkadaşınla paylaşabileceğin oda kodu hazır. Çevrimdışı cihazda yerel düello olarak başlatılır.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      code,
                      style: AppTextStyles.headlineMd.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Oda kodu kopyalandı: $code'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: TactileArcadeButton(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: const Center(
                    child: Text(
                      'Tamam, Hazırım',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text('Kupa & Maç Geçmişi', style: AppTextStyles.headlineSm),
                ],
              ),
              const SizedBox(height: 12),
              if (_localHistory.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text('🏆', style: TextStyle(fontSize: 32)),
                      const SizedBox(height: 8),
                      Text(
                        'Henüz tamamlanan düello yok.',
                        style: AppTextStyles.labelLg,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'İlk maçını başlat ve hafıza rekorunu kaydet!',
                        style: AppTextStyles.bodyMd,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _localHistory.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = _localHistory[_localHistory.length - 1 - idx];
                      final winnerText = item.isDraw
                          ? 'Berabere'
                          : '${item.winner.profile.avatarEmoji} ${item.winner.profile.name} Kazandı';
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(winnerText, style: AppTextStyles.labelMd),
                                  Text(
                                    '${item.config.gridSize.label} • ${item.totalMoves} Hamle',
                                    style: AppTextStyles.labelSm,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${item.player1Stats.scorePoints} - ${item.player2Stats.scorePoints}',
                              style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _startGame() async {
    HapticFeedback.mediumImpact();
    final p1Name = _p1NameController.text.trim().isEmpty
        ? 'Kurnaz Tilki'
        : _p1NameController.text.trim();
    final p2Name = _p2NameController.text.trim().isEmpty
        ? (_selectedMode == GameMode.randomMatch ? 'Siber Rakip' : 'Ateş Ejderi')
        : _p2NameController.text.trim();

    final config = MatchConfig(
      mode: _selectedMode,
      player1: PlayerProfile(
        id: 1,
        name: p1Name,
        avatarEmoji: _p1Avatar,
        teamName: 'Takım Mavi',
      ),
      player2: PlayerProfile(
        id: 2,
        name: p2Name,
        avatarEmoji: _p2Avatar,
        teamName: _selectedMode == GameMode.randomMatch
            ? 'Bot Rakip'
            : 'Takım Kırmızı',
        isBot: _selectedMode == GameMode.randomMatch,
      ),
      themePack: _selectedTheme,
      gridSize: _selectedGrid,
      turnDuration: _selectedDuration,
      roomCode: _selectedMode == GameMode.onlineRoom ? _roomCode : null,
    );

    final result = await Navigator.of(context).push<MatchResult>(
      MaterialPageRoute(
        builder: (_) => ArenaScreen(config: config),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _localHistory.add(result);
      });
      widget.onMatchCompleted?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroHeader(),
                        const SizedBox(height: 14),
                        _buildModeSelectorSection(),
                        const SizedBox(height: 18),
                        _buildPlayerProfilesSection(),
                        const SizedBox(height: 18),
                        _buildCustomizationCard(),
                        const SizedBox(height: 14),
                        _buildFeatureCards(),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                  child: TactileArcadeButton(
                    key: const Key('startGameButton'),
                    onTap: _startGame,
                    backgroundColor: AppColors.primary,
                    lipColor: AppColors.onPrimaryFixed,
                    borderRadius: 16,
                    lipHeight: 5,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.sports_kabaddi_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Oyunu Başlat',
                          style: AppTextStyles.headlineSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('⚔️', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryFixedDim.withValues(alpha: 0.35),
              ),
            ),
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryFixed,
                    AppColors.surfaceContainerHighest,
                    AppColors.secondaryFixed,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_p1Avatar, style: const TextStyle(fontSize: 26)),
                  Text(_p2Avatar, style: const TextStyle(fontSize: 26)),
                ],
              ),
            ),
            Positioned(
              bottom: 6,
              right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryFixed,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 12,
                      color: AppColors.onTertiaryFixed,
                    ),
                    Text(
                      'VS',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onTertiaryFixed,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.psychology_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'HAFIZA DÜELLOSU',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '2 Kişilik Zeka Savaşı',
          style: AppTextStyles.headlineMd,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 290),
          child: Text(
            'Kartları aklında tut, seriyi yakala ve rakibini alt et!',
            style: AppTextStyles.bodyMd,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelectorSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Oyun Modu Seç', style: AppTextStyles.labelLg),
              Text(
                'ÖNERİLEN MOD',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildHeroModeCard(),
        const SizedBox(height: 10),
        _buildSecondaryModeTile(
          mode: GameMode.onlineRoom,
          icon: Icons.hub_rounded,
          iconColor: AppColors.primary,
          title: 'Çevrimiçi Oda Kur',
          subtitle: _selectedMode == GameMode.onlineRoom && _roomCode != null
              ? 'Oda Kodu: $_roomCode • Yerel düello hazır'
              : 'Oda kodu oluştur, arkadaşını davet et',
          trailingIcon: Icons.lock_open_rounded,
        ),
        const SizedBox(height: 10),
        _buildSecondaryModeTile(
          mode: GameMode.randomMatch,
          icon: Icons.public_rounded,
          iconColor: AppColors.secondary,
          title: 'Rastgele Eşleşme',
          subtitle: 'Akıllı rakip bot ile anında 1v1 oyna',
          badgeLabel: 'PvP',
        ),
      ],
    );
  }

  Widget _buildHeroModeCard() {
    final isSelected = _selectedMode == GameMode.passAndPlay;
    return GestureDetector(
      onTap: () => _selectMode(GameMode.passAndPlay),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryContainer
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: isSelected
              ? null
              : Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.16)
                          : AppColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.smartphone_rounded,
                      color: isSelected ? Colors.white : AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Aynı Cihazda Düello',
                                style: AppTextStyles.headlineSm.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.onSurface,
                                  fontSize: 18,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tertiaryFixed,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Popüler',
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onTertiaryFixed,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Yan yana arkadaşınla tek ekranda sırayla yarış!',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: isSelected
                                ? AppColors.onPrimaryContainer
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.28)
                    : AppColors.surfaceContainer,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.group_rounded,
                        size: 14,
                        color: isSelected
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Yüz Yüze • Sıralı Hamle',
                        style: AppTextStyles.labelSm.copyWith(
                          color: isSelected
                              ? AppColors.onPrimaryContainer
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.surfaceContainerLowest
                          : AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isSelected ? 'Seçildi' : 'Seç',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.primary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryModeTile({
    required GameMode mode,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    IconData? trailingIcon,
    String? badgeLabel,
  }) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => _selectMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryFixed.withValues(alpha: 0.7)
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.outlineVariant.withValues(alpha: 0.25),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextStyles.headlineSm.copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (trailingIcon != null) ...[
                        const SizedBox(width: 6),
                        Icon(trailingIcon, size: 15, color: AppColors.outline),
                      ],
                      if (badgeLabel != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badgeLabel,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.chevron_right_rounded,
              color: isSelected ? AppColors.primary : AppColors.outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerProfilesSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Oyuncu Profilleri', style: AppTextStyles.labelLg),
              Text('Avatar & İsim', style: AppTextStyles.labelSm),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPlayerProfileCard(
                badgeText: '1. OYUNCU',
                badgeBg: AppColors.primary,
                badgeFg: AppColors.onPrimary,
                accentColor: AppColors.primary,
                avatarBg: AppColors.primaryFixed,
                teamLabel: 'Takım Mavi',
                selectedAvatar: _p1Avatar,
                avatars: _p1Avatars,
                controller: _p1NameController,
                focusNode: _p1Focus,
                onAvatarSelected: (emoji) => setState(() => _p1Avatar = emoji),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildPlayerProfileCard(
                badgeText: '2. OYUNCU',
                badgeBg: AppColors.secondaryContainer,
                badgeFg: AppColors.onSecondaryContainer,
                accentColor: AppColors.secondary,
                avatarBg: AppColors.secondaryFixed,
                teamLabel: _selectedMode == GameMode.randomMatch
                    ? 'Bot Rakip'
                    : 'Takım Kırmızı',
                selectedAvatar: _p2Avatar,
                avatars: _p2Avatars,
                controller: _p2NameController,
                focusNode: _p2Focus,
                onAvatarSelected: (emoji) => setState(() => _p2Avatar = emoji),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayerProfileCard({
    required String badgeText,
    required Color badgeBg,
    required Color badgeFg,
    required Color accentColor,
    required Color avatarBg,
    required String teamLabel,
    required String selectedAvatar,
    required List<String> avatars,
    required TextEditingController controller,
    required FocusNode focusNode,
    required ValueChanged<String> onAvatarSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: AppTextStyles.labelSm.copyWith(
                    color: badgeFg,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => focusNode.requestFocus(),
                child: Icon(Icons.edit_rounded, size: 16, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: avatarBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  selectedAvatar,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: controller,
                      focusNode: focusNode,
                      maxLength: 16,
                      style: AppTextStyles.labelMd.copyWith(fontSize: 12.5),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teamLabel,
                      style: AppTextStyles.labelSm.copyWith(
                        color: accentColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: avatars.map((emoji) {
                final active = emoji == selectedAvatar;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onAvatarSelected(emoji);
                  },
                  child: AnimatedScale(
                    scale: active ? 1.18 : 0.95,
                    duration: const Duration(milliseconds: 140),
                    child: Opacity(
                      opacity: active ? 1.0 : 0.42,
                      child: Text(emoji, style: const TextStyle(fontSize: 17)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.palette_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('Kart Deste Teması', style: AppTextStyles.labelMd),
                ],
              ),
              Text('4 Tema', style: AppTextStyles.labelSm),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.65,
            children: CardThemePack.values.map((pack) {
              final selected = _selectedTheme == pack;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedTheme = pack);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryFixed
                        : AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: selected
                        ? Border.all(color: AppColors.primary.withValues(alpha: 0.35))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(pack.iconEmoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pack.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMd.copyWith(
                                color: selected
                                    ? AppColors.onPrimaryFixed
                                    : AppColors.onSurface,
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              pack.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSm.copyWith(
                                color: selected
                                    ? AppColors.onPrimaryFixedVariant
                                    : AppColors.onSurfaceVariant,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.grid_view_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('Izgara Boyutu & Zorluk', style: AppTextStyles.labelMd),
                ],
              ),
              Text(
                '${_selectedGrid.totalCards} Kart',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.tertiary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: GridSizeOption.values.map((option) {
              final selected = _selectedGrid == option;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: option == GridSizeOption.master4x5 ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedGrid = option);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        children: [
                          Text(
                            option.label,
                            style: AppTextStyles.labelLg.copyWith(
                              color: selected ? Colors.white : AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            option.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm.copyWith(
                              color: selected
                                  ? AppColors.onPrimaryContainer
                                  : AppColors.onSurfaceVariant,
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.timer_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('Hamle Süresi', style: AppTextStyles.labelMd),
                ],
              ),
              Text('Sıra Başına', style: AppTextStyles.labelSm),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: TurnDurationOption.values.map((option) {
              final selected = _selectedDuration == option;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: option == TurnDurationOption.unlimited ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedDuration = option);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryFixed
                            : AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                        border: selected
                            ? Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        option.label,
                        style: AppTextStyles.labelMd.copyWith(
                          color: selected
                              ? AppColors.onPrimaryFixed
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCards() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                    color: AppColors.onTertiaryFixed,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seri Bonusu (x2)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Ardışık eşleşmede bonus',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSm.copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: _showHistorySheet,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFixed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      size: 18,
                      color: AppColors.onPrimaryFixed,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kupa & İstatistik',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _localHistory.isEmpty
                              ? 'Hafıza skoru kaydı'
                              : '${_localHistory.length} maç kaydedildi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm.copyWith(fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
