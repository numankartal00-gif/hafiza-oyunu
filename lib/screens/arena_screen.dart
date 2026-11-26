import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/memory_card_widget.dart';
import '../widgets/tactile_button.dart';
import 'summary_screen.dart';

class ArenaScreen extends StatefulWidget {
  const ArenaScreen({
    super.key,
    required this.config,
  });

  final MatchConfig config;

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  final math.Random _rng = math.Random();

  late List<MemoryCardItem> _cards;
  final List<int> _selectedIndices = [];
  final Map<String, List<int>> _botMemory = {};

  int _activePlayerId = 1;
  int _turnNumber = 1;
  int _totalMoves = 0;

  int _p1Pairs = 0;
  int _p2Pairs = 0;
  int _p1Points = 0;
  int _p2Points = 0;
  int _p1Attempts = 0;
  int _p2Attempts = 0;
  int _p1CurrentStreak = 0;
  int _p2CurrentStreak = 0;
  int _p1MaxStreak = 0;
  int _p2MaxStreak = 0;
  double? _p1FastestMatch;
  double? _p2FastestMatch;

  int _hintCount = 1;
  int _freezeCount = 1;
  int _magicMatchCount = 1;
  int _coins = 450;

  bool _soundEnabled = true;
  bool _isLocked = false;
  bool _isHintActive = false;
  bool _matchFinished = false;

  int? _turnSecondsLeft;
  Timer? _turnTimer;
  Timer? _matchElapsedTimer;
  Timer? _toastTimer;
  Timer? _botTimer;
  int _totalElapsedSeconds = 0;
  DateTime _turnStartedAt = DateTime.now();

  String? _toastMessage;
  IconData _toastIcon = Icons.celebration_rounded;

  @override
  void initState() {
    super.initState();
    _initMatch();
  }

  @override
  void dispose() {
    _turnTimer?.cancel();
    _matchElapsedTimer?.cancel();
    _toastTimer?.cancel();
    _botTimer?.cancel();
    super.dispose();
  }

  void _initMatch() {
    _turnTimer?.cancel();
    _matchElapsedTimer?.cancel();
    _botTimer?.cancel();

    final neededPairs = widget.config.gridSize.totalPairs;
    final pool = List<CardTemplate>.from(widget.config.themePack.templates)
      ..shuffle(_rng);
    final chosen = pool.take(neededPairs).toList();
    final deck = <CardTemplate>[...chosen, ...chosen]..shuffle(_rng);

    _cards = List.generate(
      deck.length,
      (i) => MemoryCardItem(index: i, template: deck[i]),
    );

    _selectedIndices.clear();
    _botMemory.clear();
    _activePlayerId = 1;
    _turnNumber = 1;
    _totalMoves = 0;
    _p1Pairs = 0;
    _p2Pairs = 0;
    _p1Points = 0;
    _p2Points = 0;
    _p1Attempts = 0;
    _p2Attempts = 0;
    _p1CurrentStreak = 0;
    _p2CurrentStreak = 0;
    _p1MaxStreak = 0;
    _p2MaxStreak = 0;
    _p1FastestMatch = null;
    _p2FastestMatch = null;
    _hintCount = 1;
    _freezeCount = 1;
    _magicMatchCount = 1;
    _isLocked = false;
    _isHintActive = false;
    _matchFinished = false;
    _totalElapsedSeconds = 0;
    _turnStartedAt = DateTime.now();

    _matchElapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_matchFinished) {
        _totalElapsedSeconds++;
      }
    });

    _resetTurnTimer();
  }

  void _resetTurnTimer() {
    _turnTimer?.cancel();
    _turnStartedAt = DateTime.now();
    final duration = widget.config.turnDuration.seconds;
    if (duration == null) {
      setState(() => _turnSecondsLeft = null);
      return;
    }

    setState(() => _turnSecondsLeft = duration);
    _turnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _matchFinished) {
        timer.cancel();
        return;
      }
      if ((_turnSecondsLeft ?? 0) <= 1) {
        timer.cancel();
        _showToast('Süre doldu! Sıra devrediliyor...', Icons.alarm_rounded);
        _passTurn(fromTimeout: true);
      } else {
        setState(() => _turnSecondsLeft = (_turnSecondsLeft ?? 1) - 1);
      }
    });
  }

  void _playFeedback({bool heavy = false}) {
    if (_soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _showToast(String msg, IconData icon) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _toastMessage = msg;
      _toastIcon = icon;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  void _recordCardInBotMemory(MemoryCardItem card) {
    final list = _botMemory.putIfAbsent(card.template.id, () => []);
    if (!list.contains(card.index)) {
      list.add(card.index);
    }
  }

  void _onCardTapped(int index, {bool fromBot = false}) {
    if (_isLocked || _isHintActive || _matchFinished) return;
    if (!fromBot && _isActivePlayerBot) return;

    final card = _cards[index];
    if (card.isMatched || _selectedIndices.contains(index)) return;

    _playFeedback();
    _recordCardInBotMemory(card);

    setState(() {
      card.isFlipped = true;
      _selectedIndices.add(index);
      _totalMoves++;
    });

    if (_selectedIndices.length == 2) {
      _resolvePairSelection();
    }
  }

  bool get _isActivePlayerBot =>
      _activePlayerId == 2 && widget.config.player2.isBot;

  void _resolvePairSelection() {
    _isLocked = true;
    final idx1 = _selectedIndices[0];
    final idx2 = _selectedIndices[1];
    final card1 = _cards[idx1];
    final card2 = _cards[idx2];

    if (_activePlayerId == 1) {
      _p1Attempts++;
    } else {
      _p2Attempts++;
    }

    if (card1.template.id == card2.template.id) {
      Timer(const Duration(milliseconds: 520), () {
        if (!mounted || _matchFinished) return;
        _playFeedback(heavy: true);
        final elapsedSec =
            DateTime.now().difference(_turnStartedAt).inMilliseconds / 1000.0;
        final clampedSec = elapsedSec.clamp(0.4, 99.0);

        setState(() {
          card1.matchedByPlayerId = _activePlayerId;
          card2.matchedByPlayerId = _activePlayerId;
          _selectedIndices.clear();
          _isLocked = false;
          _coins += 25;

          if (_activePlayerId == 1) {
            _p1Pairs++;
            _p1CurrentStreak++;
            if (_p1CurrentStreak > _p1MaxStreak) {
              _p1MaxStreak = _p1CurrentStreak;
            }
            final speedBonus = clampedSec <= 3.0 ? 20 : 0;
            final earned = 100 * _p1CurrentStreak + speedBonus;
            _p1Points += earned;
            if (_p1FastestMatch == null || clampedSec < _p1FastestMatch!) {
              _p1FastestMatch = clampedSec;
            }
            _showToast(
              '${card1.template.symbol} ${card1.template.label} Eşleşti! +$earned P',
              Icons.star_rounded,
            );
          } else {
            _p2Pairs++;
            _p2CurrentStreak++;
            if (_p2CurrentStreak > _p2MaxStreak) {
              _p2MaxStreak = _p2CurrentStreak;
            }
            final speedBonus = clampedSec <= 3.0 ? 20 : 0;
            final earned = 100 * _p2CurrentStreak + speedBonus;
            _p2Points += earned;
            if (_p2FastestMatch == null || clampedSec < _p2FastestMatch!) {
              _p2FastestMatch = clampedSec;
            }
            _showToast(
              '${card1.template.symbol} ${card1.template.label} Eşleşti! +$earned P',
              Icons.star_rounded,
            );
          }
        });

        _resetTurnTimer();
        _checkGameOver();
        if (!_matchFinished && _isActivePlayerBot) {
          _scheduleBotTurn();
        }
      });
    } else {
      Timer(const Duration(milliseconds: 950), () {
        if (!mounted || _matchFinished) return;
        setState(() {
          card1.isFlipped = false;
          card2.isFlipped = false;
          _selectedIndices.clear();
          _isLocked = false;
          if (_activePlayerId == 1) {
            _p1CurrentStreak = 0;
          } else {
            _p2CurrentStreak = 0;
          }
        });
        _switchTurn();
      });
    }
  }

  void _switchTurn() {
    setState(() {
      _activePlayerId = _activePlayerId == 1 ? 2 : 1;
      _turnNumber++;
    });
    _resetTurnTimer();
    final activeProfile =
        _activePlayerId == 1 ? widget.config.player1 : widget.config.player2;
    _showToast('Sıra ${activeProfile.name}\'de!', Icons.swap_horiz_rounded);

    if (_isActivePlayerBot) {
      _scheduleBotTurn();
    }
  }

  void _passTurn({bool fromTimeout = false}) {
    if (_matchFinished) return;
    if (!fromTimeout && (_isLocked || _isActivePlayerBot)) return;
    _playFeedback();
    setState(() {
      for (final idx in _selectedIndices) {
        if (!_cards[idx].isMatched) {
          _cards[idx].isFlipped = false;
        }
      }
      _selectedIndices.clear();
      _isLocked = false;
      if (_activePlayerId == 1) {
        _p1CurrentStreak = 0;
      } else {
        _p2CurrentStreak = 0;
      }
    });
    _switchTurn();
  }

  void _scheduleBotTurn() {
    _botTimer?.cancel();
    _botTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted || _matchFinished || !_isActivePlayerBot || _isLocked) {
        return;
      }

      int? firstIdx;
      int? secondIdx;

      for (final entry in _botMemory.entries) {
        final available = entry.value
            .where((i) => !_cards[i].isMatched && !_selectedIndices.contains(i))
            .toList();
        if (available.length >= 2) {
          firstIdx = available[0];
          secondIdx = available[1];
          break;
        }
      }

      final unmatchedIndices = _cards
          .where((c) => !c.isMatched)
          .map((c) => c.index)
          .toList();

      if (unmatchedIndices.length < 2) return;

      firstIdx ??= unmatchedIndices[_rng.nextInt(unmatchedIndices.length)];
      _onCardTapped(firstIdx, fromBot: true);

      _botTimer = Timer(const Duration(milliseconds: 650), () {
        if (!mounted || _matchFinished || !_isActivePlayerBot) return;
        final firstCard = _cards[firstIdx!];
        final knownSame = (_botMemory[firstCard.template.id] ?? [])
            .where((i) => i != firstIdx && !_cards[i].isMatched)
            .toList();
        if (knownSame.isNotEmpty) {
          secondIdx = knownSame.first;
        } else {
          final remaining = unmatchedIndices.where((i) => i != firstIdx).toList();
          if (remaining.isEmpty) return;
          secondIdx ??= remaining[_rng.nextInt(remaining.length)];
        }
        _onCardTapped(secondIdx!, fromBot: true);
      });
    });
  }

  void _useHintJoker() {
    if (_hintCount <= 0 || _isHintActive || _isLocked || _matchFinished) {
      _showToast('İpucu hakkın kalmadı!', Icons.block_rounded);
      return;
    }
    _playFeedback(heavy: true);
    setState(() {
      _hintCount--;
      _isHintActive = true;
    });
    _showToast('İpucu Aktif! Kartlar 1.2 sn gösteriliyor!', Icons.visibility_rounded);
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _isHintActive = false);
      }
    });
  }

  void _useFreezeJoker() {
    if (widget.config.turnDuration == TurnDurationOption.unlimited) {
      _showToast('Süre zaten limitsiz!', Icons.all_inclusive_rounded);
      return;
    }
    if (_freezeCount <= 0 || _matchFinished) {
      _showToast('Süre dondurma hakkın kalmadı!', Icons.block_rounded);
      return;
    }
    _playFeedback(heavy: true);
    setState(() {
      _freezeCount--;
      _turnSecondsLeft = (_turnSecondsLeft ?? 0) + 15;
    });
    _showToast('Zaman Donduruldu! +15 Saniye Eklendi ❄️', Icons.ac_unit_rounded);
  }

  void _useMagicMatch() {
    if (_magicMatchCount <= 0 || _isLocked || _matchFinished || _isActivePlayerBot) {
      _showToast('Sihirli Eşleştirme hakkın kalmadı!', Icons.block_rounded);
      return;
    }
    final unmatched = _cards.where((c) => !c.isMatched).toList();
    if (unmatched.length < 2) return;

    _playFeedback(heavy: true);
    final targetId = unmatched.first.template.id;
    final pair = _cards.where((c) => c.template.id == targetId).toList();

    setState(() {
      _magicMatchCount--;
      for (final idx in _selectedIndices) {
        if (!_cards[idx].isMatched) _cards[idx].isFlipped = false;
      }
      _selectedIndices.clear();
      for (final c in pair) {
        c.isFlipped = true;
        c.matchedByPlayerId = _activePlayerId;
      }
      if (_activePlayerId == 1) {
        _p1Pairs++;
        _p1Attempts++;
        _p1Points += 100;
      } else {
        _p2Pairs++;
        _p2Attempts++;
        _p2Points += 100;
      }
      _coins += 20;
      _totalMoves += 2;
    });

    _showToast(
      'Sihirli Eşleşme! ${pair.first.template.symbol} ${pair.first.template.label} alındı!',
      Icons.local_fire_department_rounded,
    );
    _checkGameOver();
  }

  void _checkGameOver() {
    final remaining = _cards.where((c) => !c.isMatched).length;
    if (remaining > 0) return;

    _matchFinished = true;
    _turnTimer?.cancel();
    _matchElapsedTimer?.cancel();
    _botTimer?.cancel();

    final result = MatchResult(
      config: widget.config,
      player1Stats: PlayerMatchStats(
        profile: widget.config.player1,
        scorePoints: _p1Points,
        pairsFound: _p1Pairs,
        attempts: _p1Attempts,
        maxStreak: _p1MaxStreak,
        fastestMatchSeconds: _p1FastestMatch,
      ),
      player2Stats: PlayerMatchStats(
        profile: widget.config.player2,
        scorePoints: _p2Points,
        pairsFound: _p2Pairs,
        attempts: _p2Attempts,
        maxStreak: _p2MaxStreak,
        fastestMatchSeconds: _p2FastestMatch,
      ),
      totalDurationSeconds: _totalElapsedSeconds < 1 ? 1 : _totalElapsedSeconds,
      totalMoves: _totalMoves,
    );

    Timer(const Duration(milliseconds: 700), () async {
      if (!mounted) return;
      final rematch = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => SummaryScreen(result: result),
        ),
      );
      if (!mounted) return;
      if (rematch == true) {
        _initMatch();
      } else {
        Navigator.of(context).pop(result);
      }
    });
  }

  void _openStatsSheet() {
    final p1Acc = _p1Attempts == 0 ? 0 : ((_p1Pairs / _p1Attempts) * 100).round();
    final p2Acc = _p2Attempts == 0 ? 0 : ((_p2Pairs / _p2Attempts) * 100).round();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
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
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Canlı Düello Karnesi', style: AppTextStyles.headlineSm),
                      Text(
                        'Hafıza Arenası 1v1 Maç İstatistikleri',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildScoreSheetRow(
                avatar: widget.config.player1.avatarEmoji,
                title: '1. ${widget.config.player1.name} (Mavi)',
                subtitle: '$_p1Pairs Çift Bulundu • %$p1Acc İsabet',
                points: '$_p1Points P',
                color: AppColors.primary,
              ),
              const SizedBox(height: 10),
              _buildScoreSheetRow(
                avatar: widget.config.player2.avatarEmoji,
                title: '2. ${widget.config.player2.name} (Kırmızı)',
                subtitle: '$_p2Pairs Çift Bulundu • %$p2Acc İsabet',
                points: '$_p2Points P',
                color: AppColors.secondary,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: TactileArcadeButton(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: const Center(
                    child: Text(
                      'Arenaya Geri Dön',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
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

  Widget _buildScoreSheetRow({
    required String avatar,
    required String title,
    required String subtitle,
    required String points,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(avatar, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelMd.copyWith(color: color),
                  ),
                  Text(subtitle, style: AppTextStyles.labelSm),
                ],
              ),
            ],
          ),
          Text(
            points,
            style: AppTextStyles.headlineSm.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimer(int? seconds) {
    if (seconds == null) return '∞';
    final s = seconds.clamp(0, 999);
    final mins = (s ~/ 60).toString().padLeft(2, '0');
    final secs = (s % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final totalPairs = widget.config.gridSize.totalPairs;
    final pairsFoundTotal = _p1Pairs + _p2Pairs;
    final pairsLeft = totalPairs - pairsFoundTotal;
    final totalAttempts = _p1Attempts + _p2Attempts;
    final overallAcc = totalAttempts == 0
        ? 0
        : ((pairsFoundTotal / totalAttempts) * 100).round();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3EEFC),
              AppColors.surface,
              Color(0xFFECE6FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildTopBar(),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          child: Column(
                            children: [
                              _buildTurnBanner(),
                              const SizedBox(height: 10),
                              _buildScoreConsole(),
                              const SizedBox(height: 10),
                              _buildBoardArena(),
                              const SizedBox(height: 10),
                              _buildMetricsStrip(
                                pairsLeft: pairsLeft,
                                totalPairs: totalPairs,
                                accuracyPercent: overallAcc,
                              ),
                              const SizedBox(height: 10),
                              _buildBoosterTray(),
                              const SizedBox(height: 10),
                              _buildBottomActionBar(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_toastMessage != null)
                    Positioned(
                      top: 64,
                      left: 16,
                      right: 16,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.inverseSurface.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _toastIcon,
                                  color: AppColors.tertiaryFixedDim,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _toastMessage!,
                                    style: AppTextStyles.labelMd.copyWith(
                                      color: AppColors.inverseOnSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                TactileIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Geri Dön',
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.emerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'CANLI DÜELLO',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Hafıza Arenası',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineSm.copyWith(fontSize: 16),
                      ),
                    ],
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
                tooltip: 'Ses Aç/Kapat',
                iconColor: AppColors.onSurfaceVariant,
                size: 36,
                iconSize: 18,
                onTap: () {
                  setState(() => _soundEnabled = !_soundEnabled);
                  _showToast(
                    _soundEnabled ? 'Sesler Açıldı 🔔' : 'Sesler Kapatıldı 🔇',
                    _soundEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                  );
                },
              ),
              const SizedBox(width: 6),
              TactileIconButton(
                icon: Icons.restart_alt_rounded,
                tooltip: 'Yeniden Başlat',
                iconColor: AppColors.onSurfaceVariant,
                size: 36,
                iconSize: 18,
                onTap: () {
                  _playFeedback(heavy: true);
                  _initMatch();
                  _showToast('Yeni düello başladı! İyi şanslar!', Icons.play_arrow_rounded);
                },
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFCD34D).withValues(alpha: 0.8),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      size: 16,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_coins',
                      style: AppTextStyles.labelMd.copyWith(
                        color: const Color(0xFF78350F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTurnBanner() {
    final isP1 = _activePlayerId == 1;
    final activeProfile =
        isP1 ? widget.config.player1 : widget.config.player2;
    final stepText = _isActivePlayerBot
        ? 'Bot Hamlesi...'
        : (_selectedIndices.isEmpty ? '1. Kartı Seç' : '2. Kartı Seç');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isP1
              ? const [AppColors.primary, AppColors.primaryContainer, Color(0xFF4F46E5)]
              : const [AppColors.secondary, AppColors.secondaryContainer, Color(0xFFE11D48)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isP1 ? AppColors.primary : AppColors.secondary)
                .withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: AppColors.tertiaryFixedDim,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '⚡ SIRA: OYUNCU $_activePlayerId (${activeProfile.name})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.touch_app_rounded, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    stepText,
                    style: AppTextStyles.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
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

  Widget _buildScoreConsole() {
    final isP1Active = _activePlayerId == 1;
    final timerUrgent = (_turnSecondsLeft ?? 99) <= 5;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 5,
          child: _buildPlayerHudCard(
            profile: widget.config.player1,
            pairs: _p1Pairs,
            streak: _p1CurrentStreak,
            isActive: isP1Active,
            accentColor: AppColors.primary,
            teamIcon: Icons.bolt_rounded,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.tertiaryFixedDim,
                      AppColors.secondaryContainer,
                      AppColors.primary,
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'VS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                decoration: BoxDecoration(
                  color: timerUrgent
                      ? AppColors.errorContainer
                      : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: timerUrgent
                        ? AppColors.error
                        : AppColors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.timer_rounded,
                          size: 10,
                          color: timerUrgent
                              ? AppColors.error
                              : AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'SÜRE',
                          style: AppTextStyles.labelSm.copyWith(
                            fontSize: 8.5,
                            color: timerUrgent
                                ? AppColors.error
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _formatTimer(_turnSecondsLeft),
                      style: AppTextStyles.labelLg.copyWith(
                        fontSize: 14,
                        color: timerUrgent ? AppColors.error : AppColors.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'TUR $_turnNumber',
                style: AppTextStyles.labelSm.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 5,
          child: _buildPlayerHudCard(
            profile: widget.config.player2,
            pairs: _p2Pairs,
            streak: _p2CurrentStreak,
            isActive: !isP1Active,
            accentColor: AppColors.secondary,
            teamIcon: Icons.local_fire_department_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerHudCard({
    required PlayerProfile profile,
    required int pairs,
    required int streak,
    required bool isActive,
    required Color accentColor,
    required IconData teamIcon,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: isActive ? 1.0 : 0.72,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive ? accentColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profile.avatarEmoji,
                              style: const TextStyle(fontSize: 21),
                            ),
                          ),
                          Positioned(
                            bottom: -3,
                            right: -3,
                            child: Container(
                              width: 17,
                              height: 17,
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${profile.id}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMd.copyWith(fontSize: 12),
                            ),
                            Row(
                              children: [
                                Icon(teamIcon, size: 11, color: accentColor),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    profile.teamName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: accentColor,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    color: AppColors.surfaceContainerHigh.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$pairs',
                            style: AppTextStyles.headlineSm.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Çift',
                            style: AppTextStyles.labelSm.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: streak >= 2
                              ? const Color(0xFFFEF3C7)
                              : AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          streak >= 2
                              ? '🔥 x$streak Kombo'
                              : (isActive ? 'Aktif' : 'Hazır'),
                          style: AppTextStyles.labelSm.copyWith(
                            fontSize: 9,
                            color: streak >= 2
                                ? const Color(0xFF92400E)
                                : AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardArena() {
    final columns = widget.config.gridSize.columns;
    final isCompact = widget.config.gridSize == GridSizeOption.master4x5;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _cards.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: isCompact ? 1.05 : 0.96,
        ),
        itemBuilder: (context, idx) {
          final card = _cards[idx];
          return MemoryCardWidget(
            key: Key('memoryCard_$idx'),
            card: card,
            isSelected: _selectedIndices.contains(idx),
            isHintRevealed: _isHintActive,
            compact: isCompact,
            onTap: () => _onCardTapped(idx),
          );
        },
      ),
    );
  }

  Widget _buildMetricsStrip({
    required int pairsLeft,
    required int totalPairs,
    required int accuracyPercent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetricItem(
            label: 'KALAN ÇİFT',
            value: '$pairsLeft / $totalPairs Çift',
            valueColor: AppColors.primary,
          ),
          Container(width: 1, height: 24, color: AppColors.surfaceContainerHigh),
          _buildMetricItem(
            label: 'TOPLAM HAMLE',
            value: '$_totalMoves',
            valueColor: AppColors.onSurface,
          ),
          Container(width: 1, height: 24, color: AppColors.surfaceContainerHigh),
          _buildMetricItem(
            label: 'EŞLEŞME İSABETİ',
            value: '%$accuracyPercent',
            valueColor: AppColors.emeraldDark,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.labelSm.copyWith(fontSize: 9)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.labelLg.copyWith(
            color: valueColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildBoosterTray() {
    return Row(
      children: [
        Expanded(
          child: _buildJokerButton(
            onTap: _useHintJoker,
            enabled: _hintCount > 0 && !_isHintActive,
            icon: Icons.visibility_rounded,
            title: 'İpucu Gözü',
            subtitle: '1 sn çiftleri göster',
            badgeCount: _hintCount,
            color: AppColors.primary,
            bgGradient: const [Color(0xFFEEF2FF), Color(0xFFF5F3FF)],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildJokerButton(
            onTap: _useFreezeJoker,
            enabled: _freezeCount > 0 &&
                widget.config.turnDuration != TurnDurationOption.unlimited,
            icon: Icons.ac_unit_rounded,
            title: 'Süre Dondur',
            subtitle: '+15 saniye ilave',
            badgeCount: _freezeCount,
            color: AppColors.secondary,
            bgGradient: const [Color(0xFFFFF1F2), Color(0xFFFFFBEB)],
          ),
        ),
      ],
    );
  }

  Widget _buildJokerButton({
    required VoidCallback onTap,
    required bool enabled,
    required IconData icon,
    required String title,
    required String subtitle,
    required int badgeCount,
    required Color color,
    required List<Color> bgGradient,
  }) {
    return TactileArcadeButton(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      gradient: LinearGradient(colors: bgGradient),
      borderColor: color.withValues(alpha: 0.22),
      lipColor: color.withValues(alpha: 0.2),
      lipHeight: 3,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd.copyWith(fontSize: 11.5),
                      ),
                      Text(
                        subtitle,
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
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$badgeCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: TactileArcadeButton(
            onTap: _passTurn,
            backgroundColor: AppColors.surfaceContainerLowest,
            borderColor: AppColors.outlineVariant.withValues(alpha: 0.5),
            lipColor: AppColors.outlineVariant,
            lipHeight: 3,
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              children: [
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: 2),
                Text(
                  'SIRAYI DEVRET',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 9.5,
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: TactileArcadeButton(
            onTap: _magicMatchCount > 0 ? _useMagicMatch : null,
            enabled: _magicMatchCount > 0 && !_isActivePlayerBot,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryContainer],
            ),
            lipColor: AppColors.cardLipPrimary,
            lipHeight: 4,
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EŞLEŞTİR!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        _magicMatchCount > 0 ? 'Sihirli Çift (1)' : 'Kullanıldı',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: TactileArcadeButton(
            onTap: _openStatsSheet,
            backgroundColor: AppColors.surfaceContainerLowest,
            borderColor: AppColors.outlineVariant.withValues(alpha: 0.5),
            lipColor: AppColors.outlineVariant,
            lipHeight: 3,
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              children: [
                const Icon(
                  Icons.leaderboard_rounded,
                  size: 20,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(height: 2),
                Text(
                  'SKOR',
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 9.5,
                    color: AppColors.onSurface,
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
}
