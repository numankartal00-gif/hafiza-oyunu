import 'package:flutter/material.dart';

enum GameMode {
  passAndPlay,
  onlineRoom,
  randomMatch,
}

enum GridSizeOption {
  easy3x4(
    columns: 3,
    rows: 4,
    label: '3x4',
    subtitle: 'Kolay (6 Çift)',
    modeBadge: '3x4 Kolay Mod',
  ),
  classic4x4(
    columns: 4,
    rows: 4,
    label: '4x4',
    subtitle: 'Klasik (8 Çift)',
    modeBadge: '4x4 Klasik Mod',
  ),
  master4x5(
    columns: 4,
    rows: 5,
    label: '4x5',
    subtitle: 'Usta (10 Çift)',
    modeBadge: '4x5 Usta Mod',
  );

  const GridSizeOption({
    required this.columns,
    required this.rows,
    required this.label,
    required this.subtitle,
    required this.modeBadge,
  });

  final int columns;
  final int rows;
  final String label;
  final String subtitle;
  final String modeBadge;

  int get totalCards => columns * rows;
  int get totalPairs => totalCards ~/ 2;
}

enum TurnDurationOption {
  tenSeconds(seconds: 10, label: '10 sn'),
  fifteenSeconds(seconds: 15, label: '15 sn ⏱️'),
  unlimited(seconds: null, label: 'Limitsiz');

  const TurnDurationOption({
    required this.seconds,
    required this.label,
  });

  final int? seconds;
  final String label;
}

class CardTemplate {
  const CardTemplate({
    required this.id,
    required this.symbol,
    required this.label,
    required this.accentColor,
  });

  final String id;
  final String symbol;
  final String label;
  final Color accentColor;
}

enum CardThemePack {
  animals(
    title: 'Hayvanlar Alemi',
    subtitle: 'Sevimli dostlar',
    iconEmoji: '🦁',
  ),
  space(
    title: 'Uzay Macerası',
    subtitle: 'Gezegenler & UFO',
    iconEmoji: '🚀',
  ),
  fruits(
    title: 'Meyveler & Emojiler',
    subtitle: 'Renkli şekerler',
    iconEmoji: '🍓',
  ),
  cyberpunk(
    title: 'Siberpunk',
    subtitle: 'Fütüristik neon',
    iconEmoji: '🤖',
  );

  const CardThemePack({
    required this.title,
    required this.subtitle,
    required this.iconEmoji,
  });

  final String title;
  final String subtitle;
  final String iconEmoji;

  List<CardTemplate> get templates {
    switch (this) {
      case CardThemePack.animals:
        return const [
          CardTemplate(id: 'kedi', symbol: '🐱', label: 'Kedi', accentColor: Color(0xFFFF9800)),
          CardTemplate(id: 'tilki', symbol: '🦊', label: 'Tilki', accentColor: Color(0xFFEF6C00)),
          CardTemplate(id: 'aslan', symbol: '🦁', label: 'Aslan', accentColor: Color(0xFFF59E0B)),
          CardTemplate(id: 'panda', symbol: '🐼', label: 'Panda', accentColor: Color(0xFF3F20CB)),
          CardTemplate(id: 'bukalemun', symbol: '🦎', label: 'Bukalemun', accentColor: Color(0xFF10B981)),
          CardTemplate(id: 'kurbaga', symbol: '🐸', label: 'Kurbağa', accentColor: Color(0xFF22C55E)),
          CardTemplate(id: 'ahtapot', symbol: '🐙', label: 'Ahtapot', accentColor: Color(0xFFEC4899)),
          CardTemplate(id: 'unicorn', symbol: '🦄', label: 'Unicorn', accentColor: Color(0xFF8B5CF6)),
          CardTemplate(id: 'kelebek', symbol: '🦋', label: 'Kelebek', accentColor: Color(0xFF06B6D4)),
          CardTemplate(id: 'baykus', symbol: '🦉', label: 'Baykuş', accentColor: Color(0xFF795548)),
        ];
      case CardThemePack.space:
        return const [
          CardTemplate(id: 'roket', symbol: '🚀', label: 'Roket', accentColor: Color(0xFF5842E3)),
          CardTemplate(id: 'ufo', symbol: '🛸', label: 'UFO', accentColor: Color(0xFF06B6D4)),
          CardTemplate(id: 'saturn', symbol: '🪐', label: 'Satürn', accentColor: Color(0xFFF59E0B)),
          CardTemplate(id: 'astronot', symbol: '👨‍🚀', label: 'Astronot', accentColor: Color(0xFF3B82F6)),
          CardTemplate(id: 'yildiz', symbol: '⭐', label: 'Yıldız', accentColor: Color(0xFFFFB300)),
          CardTemplate(id: 'ay', symbol: '🌙', label: 'Hilal', accentColor: Color(0xFF6366F1)),
          CardTemplate(id: 'kuyruklu', symbol: '☄️', label: 'Meteor', accentColor: Color(0xFFEF4444)),
          CardTemplate(id: 'dunya', symbol: '🌍', label: 'Dünya', accentColor: Color(0xFF10B981)),
          CardTemplate(id: 'teleskop', symbol: '🔭', label: 'Teleskop', accentColor: Color(0xFF8B5CF6)),
          CardTemplate(id: 'uydu', symbol: '🛰️', label: 'Uydu', accentColor: Color(0xFF64748B)),
        ];
      case CardThemePack.fruits:
        return const [
          CardTemplate(id: 'cilek', symbol: '🍓', label: 'Çilek', accentColor: Color(0xFFEF4444)),
          CardTemplate(id: 'karpuz', symbol: '🍉', label: 'Karpuz', accentColor: Color(0xFF10B981)),
          CardTemplate(id: 'ananas', symbol: '🍍', label: 'Ananas', accentColor: Color(0xFFF59E0B)),
          CardTemplate(id: 'uzum', symbol: '🍇', label: 'Üzüm', accentColor: Color(0xFF8B5CF6)),
          CardTemplate(id: 'kiraz', symbol: '🍒', label: 'Kiraz', accentColor: Color(0xFFE11D48)),
          CardTemplate(id: 'avokado', symbol: '🥑', label: 'Avokado', accentColor: Color(0xFF22C55E)),
          CardTemplate(id: 'limon', symbol: '🍋', label: 'Limon', accentColor: Color(0xFFEAB308)),
          CardTemplate(id: 'seftali', symbol: '🍑', label: 'Şeftali', accentColor: Color(0xFFF97316)),
          CardTemplate(id: 'mantar', symbol: '🍄', label: 'Mantar', accentColor: Color(0xFFDC2626)),
          CardTemplate(id: 'donut', symbol: '🍩', label: 'Donut', accentColor: Color(0xFFEC4899)),
        ];
      case CardThemePack.cyberpunk:
        return const [
          CardTemplate(id: 'robot', symbol: '🤖', label: 'Robot', accentColor: Color(0xFF06B6D4)),
          CardTemplate(id: 'oyun', symbol: '🎮', label: 'Gamepad', accentColor: Color(0xFF5842E3)),
          CardTemplate(id: 'simsek', symbol: '⚡', label: 'Volt', accentColor: Color(0xFFF59E0B)),
          CardTemplate(id: 'elmas', symbol: '💎', label: 'Siber Taş', accentColor: Color(0xFF0EA5E9)),
          CardTemplate(id: 'lazer', symbol: '🔮', label: 'Plazma', accentColor: Color(0xFFA855F7)),
          CardTemplate(id: 'mikro', symbol: '💾', label: 'Çip', accentColor: Color(0xFF3B82F6)),
          CardTemplate(id: 'uzayli', symbol: '👾', label: 'Piksel', accentColor: Color(0xFFEC4899)),
          CardTemplate(id: 'pil', symbol: '🔋', label: 'Enerji', accentColor: Color(0xFF10B981)),
          CardTemplate(id: 'gozluk', symbol: '🕶️', label: 'Vizör', accentColor: Color(0xFF1E293B)),
          CardTemplate(id: 'roket_neon', symbol: '🛸', label: 'Drone', accentColor: Color(0xFF14B8A6)),
        ];
    }
  }
}

class PlayerProfile {
  const PlayerProfile({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    required this.teamName,
    this.isBot = false,
  });

  final int id;
  final String name;
  final String avatarEmoji;
  final String teamName;
  final bool isBot;

  PlayerProfile copyWith({
    String? name,
    String? avatarEmoji,
    String? teamName,
    bool? isBot,
  }) {
    return PlayerProfile(
      id: id,
      name: name ?? this.name,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      teamName: teamName ?? this.teamName,
      isBot: isBot ?? this.isBot,
    );
  }
}

class MatchConfig {
  const MatchConfig({
    required this.mode,
    required this.player1,
    required this.player2,
    required this.themePack,
    required this.gridSize,
    required this.turnDuration,
    this.roomCode,
  });

  final GameMode mode;
  final PlayerProfile player1;
  final PlayerProfile player2;
  final CardThemePack themePack;
  final GridSizeOption gridSize;
  final TurnDurationOption turnDuration;
  final String? roomCode;
}

class MemoryCardItem {
  MemoryCardItem({
    required this.index,
    required this.template,
    this.isFlipped = false,
    this.matchedByPlayerId,
  });

  final int index;
  final CardTemplate template;
  bool isFlipped;
  int? matchedByPlayerId;

  bool get isMatched => matchedByPlayerId != null;
}

class PlayerMatchStats {
  const PlayerMatchStats({
    required this.profile,
    required this.scorePoints,
    required this.pairsFound,
    required this.attempts,
    required this.maxStreak,
    required this.fastestMatchSeconds,
  });

  final PlayerProfile profile;
  final int scorePoints;
  final int pairsFound;
  final int attempts;
  final int maxStreak;
  final double? fastestMatchSeconds;

  int get accuracyPercent {
    if (attempts == 0) return 0;
    return ((pairsFound / attempts) * 100).round().clamp(0, 100);
  }
}

class MatchResult {
  const MatchResult({
    required this.config,
    required this.player1Stats,
    required this.player2Stats,
    required this.totalDurationSeconds,
    required this.totalMoves,
  });

  final MatchConfig config;
  final PlayerMatchStats player1Stats;
  final PlayerMatchStats player2Stats;
  final int totalDurationSeconds;
  final int totalMoves;

  bool get isDraw => player1Stats.scorePoints == player2Stats.scorePoints &&
      player1Stats.pairsFound == player2Stats.pairsFound;

  PlayerMatchStats get winner {
    if (player1Stats.scorePoints > player2Stats.scorePoints) return player1Stats;
    if (player2Stats.scorePoints > player1Stats.scorePoints) return player2Stats;
    if (player1Stats.pairsFound >= player2Stats.pairsFound) return player1Stats;
    return player2Stats;
  }

  PlayerMatchStats get runnerUp =>
      winner.profile.id == player1Stats.profile.id ? player2Stats : player1Stats;

  int get highestCombo {
    final maxC = player1Stats.maxStreak > player2Stats.maxStreak
        ? player1Stats.maxStreak
        : player2Stats.maxStreak;
    return maxC < 1 ? 1 : maxC;
  }

  double? get fastestMatchOverall {
    final f1 = player1Stats.fastestMatchSeconds;
    final f2 = player2Stats.fastestMatchSeconds;
    if (f1 == null) return f2;
    if (f2 == null) return f1;
    return f1 < f2 ? f1 : f2;
  }
}
