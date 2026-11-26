import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/tactile_button.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({
    super.key,
    required this.result,
  });

  final MatchResult result;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  bool _copied = false;
  bool _soundEnabled = true;

  String _formatPoints(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _shareScore() {
    HapticFeedback.lightImpact();
    final winner = widget.result.winner;
    final summaryText = widget.result.isDraw
        ? 'Hafıza Kartı Düellosu berabere bitti! Skor: ${widget.result.player1Stats.scorePoints} - ${widget.result.player2Stats.scorePoints}'
        : '${winner.profile.name}, ${winner.scorePoints} puana ulaşarak hafıza düellosunu kazandı! Sen de katıl!';
    Clipboard.setData(ClipboardData(text: summaryText));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final res = widget.result;
    final winner = res.winner;
    final runnerUp = res.runnerUp;
    final totalPairs = res.player1Stats.pairsFound + res.player2Stats.pairsFound;
    final p1Share = totalPairs == 0
        ? 50.0
        : (res.player1Stats.pairsFound / totalPairs) * 100.0;
    final p2Share = 100.0 - p1Share;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroCelebrationCard(res),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildPlayerSummaryCard(
                                stats: winner,
                                isWinnerCard: true,
                                isDraw: res.isDraw,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildPlayerSummaryCard(
                                stats: runnerUp,
                                isWinnerCard: false,
                                isDraw: res.isDraw,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildAnalyticsCard(res, p1Share, p2Share),
                        const SizedBox(height: 16),
                        TactileArcadeButton(
                          key: const Key('rematchButton'),
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            Navigator.of(context).pop(true);
                          },
                          backgroundColor: AppColors.primary,
                          lipColor: AppColors.onPrimaryFixed,
                          borderRadius: 16,
                          lipHeight: 5,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.replay_rounded, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                'Rövanş Yap',
                                style: AppTextStyles.headlineSm.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TactileArcadeButton(
                                key: const Key('modeSelectButton'),
                                onTap: () => Navigator.of(context).pop(false),
                                backgroundColor: AppColors.surfaceContainerLowest,
                                lipColor: AppColors.outlineVariant,
                                borderRadius: 14,
                                lipHeight: 3,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.home_rounded,
                                      size: 18,
                                      color: AppColors.onSurface,
                                    ),
                                    const SizedBox(width: 6),
                                    Text('Mod Seç', style: AppTextStyles.labelLg),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TactileArcadeButton(
                                onTap: _shareScore,
                                backgroundColor: AppColors.surfaceContainerLowest,
                                lipColor: AppColors.outlineVariant,
                                borderRadius: 14,
                                lipHeight: 3,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _copied
                                          ? Icons.check_rounded
                                          : Icons.share_rounded,
                                      size: 18,
                                      color: _copied
                                          ? AppColors.tertiary
                                          : AppColors.onSurface,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _copied ? 'Kopyalandı!' : 'Skoru Paylaş',
                                      style: AppTextStyles.labelLg,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: AppColors.surface.withValues(alpha: 0.9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                TactileIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'MAÇ SONU ÖZETİ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineSm.copyWith(fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Row(
            children: [
              TactileIconButton(
                icon: _soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                iconColor: AppColors.onSurfaceVariant,
                size: 38,
                onTap: () => setState(() => _soundEnabled = !_soundEnabled),
              ),
              const SizedBox(width: 6),
              TactileIconButton(
                icon: Icons.restart_alt_rounded,
                iconColor: AppColors.onSurfaceVariant,
                size: 38,
                onTap: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(width: 6),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCelebrationCard(MatchResult res) {
    final title = res.isDraw
        ? 'Düello Berabere!'
        : "Zafer ${res.winner.profile.name}'in!";

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.surfaceContainerHigh,
              AppColors.surfaceContainer,
              AppColors.surface,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(child: ConfettiBurst()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 16,
                          color: AppColors.onTertiaryFixed,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'MAÇ SONA ERDİ',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onTertiaryFixed,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 126,
                        height: 126,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tertiaryFixedDim.withValues(alpha: 0.22),
                        ),
                      ),
                      Container(
                        width: 108,
                        height: 108,
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.surfaceDim,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.tertiaryFixedDim,
                                AppColors.tertiaryContainer,
                              ],
                            ),
                          ),
                          child: const Icon(
                            Icons.military_tech_rounded,
                            color: Colors.white,
                            size: 52,
                          ),
                        ),
                      ),
                      Positioned(
                        top: -4,
                        right: -12,
                        child: Transform.rotate(
                          angle: 0.1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'KOMBO x${res.highestCombo}',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -4,
                        left: -10,
                        child: Transform.rotate(
                          angle: -0.1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'MVP',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: AppTextStyles.headlineLg.copyWith(fontSize: 28),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Harika bir hafıza gösterisi! Tebrikler Şampiyon 🎉',
                    style: AppTextStyles.bodyMd,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerSummaryCard({
    required PlayerMatchStats stats,
    required bool isWinnerCard,
    required bool isDraw,
  }) {
    final isP1 = stats.profile.id == 1;
    final themeColor = isP1 ? AppColors.primary : AppColors.secondary;
    final cardBg = isWinnerCard
        ? AppColors.surfaceContainerLowest
        : AppColors.surfaceContainerLow;
    final lipColor =
        isWinnerCard ? AppColors.primaryFixedDim : AppColors.outlineVariant;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: lipColor,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: themeColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      stats.profile.avatarEmoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isWinnerCard
                            ? AppColors.tertiaryFixedDim
                            : AppColors.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${stats.profile.id}',
                        style: AppTextStyles.labelSm.copyWith(
                          color: isWinnerCard
                              ? AppColors.onTertiaryFixed
                              : AppColors.onSurfaceVariant,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stats.profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headlineSm.copyWith(fontSize: 17),
              ),
              Text(
                isWinnerCard ? 'HAFIZA USTASI' : 'MEYDAN OKUYAN',
                style: AppTextStyles.labelSm.copyWith(
                  color: isWinnerCard ? themeColor : AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isWinnerCard
                      ? AppColors.primaryFixed.withValues(alpha: 0.5)
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      _formatPoints(stats.scorePoints),
                      style: AppTextStyles.displayScoreMobile.copyWith(
                        color: isWinnerCard ? themeColor : AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'TOPLAM PUAN',
                      style: AppTextStyles.labelSm.copyWith(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isWinnerCard
                      ? AppColors.surfaceContainerLow
                      : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildCompactStatRow(
                      icon: Icons.view_carousel_rounded,
                      iconColor: themeColor,
                      label: 'Çift:',
                      value: '${stats.pairsFound} Eşleşme',
                    ),
                    const SizedBox(height: 4),
                    _buildCompactStatRow(
                      icon: Icons.gps_fixed_rounded,
                      iconColor: themeColor,
                      label: 'İsabet:',
                      value: '%${stats.accuracyPercent}',
                      valueColor: isWinnerCard ? themeColor : null,
                    ),
                    const SizedBox(height: 4),
                    _buildCompactStatRow(
                      icon: Icons.bolt_rounded,
                      iconColor: isWinnerCard
                          ? AppColors.tertiaryContainer
                          : themeColor,
                      label: 'Seri:',
                      value: 'x${stats.maxStreak < 1 ? 1 : stats.maxStreak} Kombo',
                      valueColor: isWinnerCard ? AppColors.tertiary : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isWinnerCard ? AppColors.primary : AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isWinnerCard) ...[
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  isDraw
                      ? 'BERABERE'
                      : (isWinnerCard ? 'KAZANAN' : '2. SIRADA'),
                  style: AppTextStyles.labelSm.copyWith(
                    color: isWinnerCard
                        ? Colors.white
                        : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactStatRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Text(label, style: AppTextStyles.labelSm.copyWith(fontSize: 10.5)),
          ],
        ),
        Text(
          value,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 11,
            color: valueColor ?? AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsCard(MatchResult res, double p1Share, double p2Share) {
    final fastestText = res.fastestMatchOverall != null
        ? '${res.fastestMatchOverall!.toStringAsFixed(1)} sn'
        : '--';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.outlineVariant,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.insights_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'MAÇ İSTATİSTİKLERİ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLg,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  res.config.gridSize.modeBadge,
                  style: AppTextStyles.labelSm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildBentoStat(
                  icon: Icons.timer_rounded,
                  iconColor: AppColors.tertiaryContainer,
                  value: _formatDuration(res.totalDurationSeconds),
                  label: 'Toplam Süre',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBentoStat(
                  icon: Icons.cached_rounded,
                  iconColor: AppColors.primary,
                  value: '${res.totalMoves}',
                  label: 'Toplam Hamle',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBentoStat(
                  icon: Icons.speed_rounded,
                  iconColor: AppColors.secondaryContainer,
                  value: fastestText,
                  label: 'En Hızlı Eş',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${res.player1Stats.profile.name} (%${p1Share.toStringAsFixed(1)} Kart)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${res.player2Stats.profile.name} (%${p2Share.toStringAsFixed(1)} Kart)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  Expanded(
                    flex: p1Share.round().clamp(1, 99),
                    child: Container(color: AppColors.primaryContainer),
                  ),
                  Expanded(
                    flex: p2Share.round().clamp(1, 99),
                    child: Container(color: AppColors.secondaryContainer),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoStat({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.headlineSm.copyWith(fontSize: 17),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
