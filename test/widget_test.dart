import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_cards_game/data/levels_data.dart';
import 'package:memory_cards_game/data/stages_data.dart';
import 'package:memory_cards_game/screens/gameplay_screen.dart';
import 'package:memory_cards_game/screens/home_screen.dart';
import 'package:memory_cards_game/screens/themes_screen.dart';
import 'package:memory_cards_game/services/rewarded_ad_service.dart';
import 'package:memory_cards_game/screens/level_select_screen.dart';
import 'package:memory_cards_game/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(find.text('Memory Cards: Kids'), findsOneWidget);
    expect(find.text('CONTINUE'), findsOneWidget);
    expect(find.text('SELECT STAGE'), findsOneWidget);
  });

  test('stage cards cover ten levels, then an endless card', () {
    expect(StagesData.cards.length, 8);
    expect(StagesData.cards.first.startLevel, 1);
    expect(StagesData.cards.first.endLevel, 10);
    expect(StagesData.cards[1].startLevel, 11);
    expect(StagesData.cards[1].endLevel, 20);
    expect(StagesData.cards[6].endLevel, 70);
    expect(StagesData.cards.last.isInfinite, isTrue);
    expect(StagesData.cardForLevel(1).difficultyLabel, 'Easy');
    expect(StagesData.cardForLevel(25).difficultyLabel, 'Hard');
    expect(StagesData.cardForLevel(55).difficultyLabel, 'Very Hard');
    expect(StagesData.cardForLevel(80).isInfinite, isTrue);
    expect(LevelsData.getLevel(80).levelNumber, 80);
  });

  test('grid stays small through level 5 and grows from level 6', () {
    expect(LevelsData.getLevel(1).pairs * 2, 4);
    expect(LevelsData.getLevel(5).pairs * 2, 4);
    expect(LevelsData.getLevel(5).cols, 2);
    expect(LevelsData.getLevel(5).rows, 2);
    expect(LevelsData.getLevel(6).pairs * 2, 6);
    expect(LevelsData.getLevel(6).cols, 3);
    expect(LevelsData.getLevel(6).rows, 2);
    expect(LevelsData.getLevel(9).pairs * 2, 6);
    expect(LevelsData.getLevel(10).pairs * 2, 6);
    expect(LevelsData.getLevel(11).pairs * 2, 8);
    expect(LevelsData.getLevel(80).pairs * 2, LevelsData.maxCards);
  });

  testWidgets('watch ad asks for a real rewarded ad', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    // Ads only work on Android/iOS; tests here assert the desktop fallback.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(const MaterialApp(home: ThemesScreen()));
    await tester.pump(); // avoid pumpAndSettle — progress indicator animates forever
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Watch ad   +10 coins'), findsOneWidget);

    await tester.tap(find.text('Watch ad   +10 coins'));
    await tester.pump();
    expect(find.text('Loading the ad...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(); // snackbar frame
    expect(find.text(RewardedAdService.desktopMessage), findsOneWidget);
    expect(await StorageService.getCoins(), 0);
  });

  test('one reward adds 10 coins', () async {
    SharedPreferences.setMockInitialValues({'wallet_coins': 5});
    expect(await StorageService.addCoins(StorageService.adRewardCoins), 15);
  });

  test('every level clear awards 2 coins', () async {
    SharedPreferences.setMockInitialValues({'wallet_coins': 0});
    await StorageService.saveLevelResult(levelNumber: 1, stars: 3, score: 100);
    expect(await StorageService.getCoins(), StorageService.levelClearCoins);
    // Replay still pays +2.
    await StorageService.saveLevelResult(levelNumber: 1, stars: 3, score: 120);
    expect(await StorageService.getCoins(), StorageService.levelClearCoins * 2);
  });

  test('board grows by 2 cards at levels 6 and 11', () {
    expect(LevelsData.cardCountForLevel(1), 4);
    expect(LevelsData.cardCountForLevel(5), 4);
    expect(LevelsData.cardCountForLevel(6), 6);
    expect(LevelsData.cardCountForLevel(10), 6);
    expect(LevelsData.cardCountForLevel(11), 8);
    expect(LevelsData.cardCountForLevel(16), 10);
  });

  test('only the next card unlocks after the previous card is finished', () {
    final progress = <int, Map<String, dynamic>>{};
    expect(StagesData.isCardUnlocked(0, progress), isTrue);
    expect(StagesData.isCardUnlocked(1, progress), isFalse);
    expect(StagesData.isCardUnlocked(2, progress), isFalse);

    for (var level = 1; level <= 10; level++) {
      progress[level] = {'stars': 1, 'bestScore': 10, 'isUnlocked': true};
    }
    expect(StagesData.isCardUnlocked(1, progress), isTrue);
    expect(StagesData.isCardUnlocked(2, progress), isFalse);

    for (var level = 11; level <= 19; level++) {
      progress[level] = {'stars': 1, 'bestScore': 10, 'isUnlocked': true};
    }
    expect(StagesData.isCardUnlocked(2, progress), isFalse);
    progress[20] = {'stars': 2, 'bestScore': 10, 'isUnlocked': true};
    expect(StagesData.isCardUnlocked(2, progress), isTrue);
  });

  testWidgets('home and stage select fit a phone', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(); // bounce animation repeats — avoid pumpAndSettle
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('CONTINUE'), findsOneWidget);

    await tester.tap(find.text('SELECT STAGE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sunny Start'), findsOneWidget);
    final stageScrollable = find.descendant(
      of: find.byType(LevelSelectScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text('Infinity Sky'), 300, scrollable: stageScrollable);
    expect(find.text('Infinity Sky'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Sunny Start'), -300, scrollable: stageScrollable);
    expect(find.text('Sunny Start'), findsOneWidget);
    expect(find.text('Select Stage'), findsOneWidget);
  });

  testWidgets('gameplay header fits a phone', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: GameplayScreen(levelNumber: 25)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Lvl 25'), findsOneWidget);
  });

  test('continue opens the level after the last one completed', () async {
    SharedPreferences.setMockInitialValues({
      'level_progress_map':
          '{"5":{"stars":2,"bestScore":40,"isUnlocked":true},"3":{"stars":1,"bestScore":20,"isUnlocked":true}}',
    });
    expect(await StorageService.getContinueLevel(), 6);
  });
}
