import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/services/reminder_service.dart';
import 'package:gluggle/state/app_state.dart';

import '../support/fakes.dart';

String _day(DateTime at) => at.toUtc().toIso8601String().substring(0, 10);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late LevelRepository levels;
  late DateTime now;
  late FakeReminders reminders;

  setUpAll(() async => levels = await LevelRepository.load(rootBundle));
  setUp(() {
    now = DateTime(2027, 3, 10, 12);
    reminders = FakeReminders();
    binding.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);
  });

  AppState create([SaveData save = const SaveData()]) => AppState(
    levels: levels,
    store: MemorySaveStore(),
    save: save,
    reminders: reminders,
    clock: () => now,
  );

  final daily = Level(
    number: 20270310,
    par: 3,
    kind: LevelKind.daily,
    board: Board.of([
      [1, 2, 1, 2],
      [2, 1, 2, 1],
      [],
    ]),
  );

  group('plan', () {
    List<DateTime> times(DateTime now, {String lastDaily = ''}) =>
        ReminderPlan.times(now, isDone: (at) => _day(at) == lastDaily);

    test('three evenings in a row, one more later, then silence', () {
      expect(times(DateTime(2027, 3, 30, 12)), [
        DateTime(2027, 3, 30, 19),
        DateTime(2027, 3, 31, 19),
        DateTime(2027, 4, 1, 19),
        DateTime(2027, 4, 5, 19),
      ]);
    });

    test('starts tomorrow when the evening is over', () {
      expect(times(DateTime(2027, 12, 31, 19)).first, DateTime(2028, 1, 1, 19));
    });

    test('skips an evening whose puzzle is solved', () {
      final evening = DateTime(2027, 3, 10, 19);
      expect(
        times(DateTime(2027, 3, 10, 12), lastDaily: _day(evening)).first,
        DateTime(2027, 3, 11, 19),
      );
    });
  });

  test('stays off until the player turns it on', () async {
    final app = create()
      ..onResume()
      ..completeLevel(daily, moves: 3);
    await pumpEventQueue();
    expect(app.save.reminder, isFalse);
    expect(reminders.requests, 0);
    expect(reminders.planned, isEmpty);
  });

  test('turning it on asks first and plans, turning it off clears', () async {
    final app = create();
    expect(await app.setReminder(true), isTrue);
    expect(reminders.requests, 1);
    expect(app.save.reminder, isTrue);
    expect(reminders.planned, hasLength(4));
    expect(reminders.planned.first.title, 'Daily Challenge');
    expect(reminders.planned.first.body, 'A new puzzle is ready');

    expect(await app.setReminder(false), isTrue);
    expect(reminders.requests, 1);
    expect(app.save.reminder, isFalse);
    expect(reminders.planned, isEmpty);
  });

  test('stays off when the player does not allow notifications', () async {
    reminders.allowed = false;
    final app = create();
    expect(await app.setReminder(true), isFalse);
    expect(app.save.reminder, isFalse);
    expect(reminders.planned, isEmpty);
  });

  test('a solved puzzle moves it, and the streak is in the text', () async {
    final app = create();
    await app.setReminder(true);
    app.completeLevel(daily, moves: 3);
    await pumpEventQueue();
    final first = reminders.planned.first;
    expect(_day(first.at), isNot(app.save.lastDaily));
    expect(first.title, '1 day in a row');
    expect(first.body, 'Solve today’s puzzle to keep your streak');
    // By the second evening the streak would be lost.
    expect(reminders.planned[1].title, 'Daily Challenge');
  });

  test('coming back plans anew, in the chosen language', () async {
    final app = create();
    await app.setReminder(true);
    now = now.add(const Duration(days: 5));
    app.onResume();
    await pumpEventQueue();
    expect(reminders.planned.first.at, DateTime(2027, 3, 15, 19));
    app.setLanguage('sr');
    await pumpEventQueue();
    expect(reminders.channel, 'Dnevni podsetnik');
    expect(reminders.planned.first.body, 'Nova zagonetka je spremna');
  });

  test('turns off when the phone no longer allows it', () async {
    final app = create();
    await app.setReminder(true);
    reminders.allowed = false;
    app.onResume();
    await pumpEventQueue();
    expect(app.save.reminder, isFalse);
    expect(reminders.planned, isEmpty);
  });
}
