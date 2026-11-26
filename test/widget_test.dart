import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiza_oyunu/main.dart';
import 'package:hafiza_oyunu/models/game_models.dart';
import 'package:hafiza_oyunu/screens/summary_screen.dart';
import 'package:hafiza_oyunu/theme/app_theme.dart';

void main() {
  testWidgets('Setup screen renders mode options, players, and start button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HafizaOyunuApp());

    expect(find.text('HAFIZA DÜELLOSU'), findsOneWidget);
    expect(find.text('2 Kişilik Zeka Savaşı'), findsOneWidget);
    expect(find.text('Aynı Cihazda Düello'), findsOneWidget);
    expect(find.text('Çevrimiçi Oda Kur'), findsOneWidget);
    expect(find.text('Rastgele Eşleşme'), findsOneWidget);
    expect(find.text('Hayvanlar Alemi'), findsOneWidget);
    expect(find.text('Oyunu Başlat'), findsOneWidget);
  });

  testWidgets('Selecting 3x4 grid and launching navigates to Arena with 12 cards', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HafizaOyunuApp());

    await tester.ensureVisible(find.text('3x4'));
    await tester.tap(find.text('3x4'));
    await tester.pumpAndSettle();

    expect(find.text('12 Kart'), findsOneWidget);

    await tester.tap(find.byKey(const Key('startGameButton')));
    await tester.pumpAndSettle();

    expect(find.text('Hafıza Arenası'), findsOneWidget);
    expect(find.text('6 / 6 Çift'), findsOneWidget);
    expect(find.byKey(const Key('memoryCard_0')), findsOneWidget);
    expect(find.byKey(const Key('memoryCard_11')), findsOneWidget);
    expect(find.byKey(const Key('memoryCard_12')), findsNothing);
  });

  testWidgets('Summary screen displays winner, scores, and action buttons', (
    WidgetTester tester,
  ) async {
    const config = MatchConfig(
      mode: GameMode.passAndPlay,
      player1: PlayerProfile(
        id: 1,
        name: 'Kurnaz Tilki',
        avatarEmoji: '🦊',
        teamName: 'Takım Mavi',
      ),
      player2: PlayerProfile(
        id: 2,
        name: 'Ateş Ejderi',
        avatarEmoji: '🐲',
        teamName: 'Takım Kırmızı',
      ),
      themePack: CardThemePack.animals,
      gridSize: GridSizeOption.classic4x4,
      turnDuration: TurnDurationOption.fifteenSeconds,
    );

    const result = MatchResult(
      config: config,
      player1Stats: PlayerMatchStats(
        profile: PlayerProfile(
          id: 1,
          name: 'Kurnaz Tilki',
          avatarEmoji: '🦊',
          teamName: 'Takım Mavi',
        ),
        scorePoints: 1450,
        pairsFound: 5,
        attempts: 6,
        maxStreak: 3,
        fastestMatchSeconds: 1.8,
      ),
      player2Stats: PlayerMatchStats(
        profile: PlayerProfile(
          id: 2,
          name: 'Ateş Ejderi',
          avatarEmoji: '🐲',
          teamName: 'Takım Kırmızı',
        ),
        scorePoints: 920,
        pairsFound: 3,
        attempts: 5,
        maxStreak: 1,
        fastestMatchSeconds: 3.1,
      ),
      totalDurationSeconds: 84,
      totalMoves: 18,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const SummaryScreen(result: result),
      ),
    );
    await tester.pump();

    expect(find.text('MAÇ SONU ÖZETİ'), findsOneWidget);
    expect(find.text("Zafer Kurnaz Tilki'in!"), findsOneWidget);
    expect(find.text('1.450'), findsOneWidget);
    expect(find.text('920'), findsOneWidget);
    expect(find.text('Rövanş Yap'), findsOneWidget);
    expect(find.text('Mod Seç'), findsOneWidget);
    expect(find.text('Skoru Paylaş'), findsOneWidget);
  });
}
