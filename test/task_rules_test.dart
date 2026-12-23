import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/task_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final due = DateTime(2026, 12, 1, 9, 30);
  HomeTask recurring() => HomeTask(
    id: 'first',
    title: 'Temizlik',
    timing: TaskTiming(due, TaskRepeat.daily),
  );

  test(
    'gecikmiş günlük tekrar planlanan yerel saati korur ve geçmişi atlar',
    () {
      final next = TaskRules.nextDate(
        TaskTiming(due, TaskRepeat.daily),
        DateTime(2026, 12, 17, 10),
      );
      expect(next, DateTime(2026, 12, 18, 9, 30));
    },
  );

  test('haftalık tekrar planlanan haftanın gününü ve yıl geçişini korur', () {
    expect(
      TaskRules.nextDate(
        TaskTiming(DateTime(2026, 12, 24, 8), TaskRepeat.weekly),
        DateTime(2026, 12, 31, 9),
      ),
      DateTime(2027, 1, 7, 8),
    );
  });

  test(
    'sonraki saat tam tamamlanma anına eşitse bir sonraki tekrara geçer',
    () {
      expect(
        TaskRules.nextDate(
          TaskTiming(due, TaskRepeat.daily),
          DateTime(2026, 12, 2, 9, 30),
        ),
        DateTime(2026, 12, 3, 9, 30),
      );
    },
  );

  test('tamamlama ve geri alma tek açık tekrarı üretir/kaldırır', () {
    final result = TaskRules.toggle(
      [recurring()],
      'first',
      now: due,
      makeId: () => 'next',
    );
    expect(result.length, 2);
    expect(result.first.done, true);
    expect(result.first.nextTaskId, 'next');
    final undone = TaskRules.toggle(
      result,
      'first',
      now: due,
      makeId: () => 'unused',
    );
    expect(undone.length, 1);
    expect(undone.single.done, false);
    expect(undone.single.timing?.dueDate, due);
    expect(undone.single.completedAt, isNull);
    expect(undone.single.nextTaskId, isNull);
  });

  test('sonraki tekrar tamamlanmışsa önceki tamamlama geri alınamaz', () {
    final first = TaskRules.toggle(
      [recurring()],
      'first',
      now: due,
      makeId: () => 'next',
    );
    final second = TaskRules.toggle(
      first,
      'next',
      now: due,
      makeId: () => 'third',
    );
    expect(
      () => TaskRules.toggle(second, 'first', now: due, makeId: () => 'none'),
      throwsFormatException,
    );
    expect(second.first.done, true);
  });

  test(
    'sonraki tekrarı silmek geçmiş bağı keser, geri alma tekrar üretmez',
    () {
      final completed = TaskRules.toggle(
        [recurring()],
        'first',
        now: due,
        makeId: () => 'next',
      );
      final deleted = TaskRules.delete(completed, 'next');
      expect(deleted.single.nextTaskId, isNull);
      expect(deleted.single.timing?.repetition, isNull);
      expect(
        TaskRules.toggle(
          deleted,
          'first',
          now: due,
          makeId: () => 'unused',
        ).length,
        1,
      );
    },
  );

  test(
    'dönüşüm yapan kişiden bağımsız ilerler; yeni tekrara üstlenen taşınmaz',
    () {
      final task = HomeTask(
        id: 'shared',
        title: 'Çöp',
        personal: false,
        timing: TaskTiming(due, TaskRepeat.daily),
        assignedTo: 'a',
        claimedBy: 'b',
        rotationMemberIds: ['a', 'b'],
        rotationIndex: 0,
      );
      final result = TaskRules.toggle(
        [task],
        task.id,
        now: due,
        makeId: () => 'next',
        actor: 'b',
        actorName: 'Üye B',
        activeMembers: {'a', 'b'},
      );
      expect(result.first.assignedTo, 'a');
      expect(result.first.completedBy, 'b');
      expect(result.first.claimedBy, isNull);
      expect(result.last.assignedTo, 'b');
      expect(result.last.rotationIndex, 1);
      expect(result.last.completedBy, isNull);
      expect(result.last.claimedBy, isNull);
      final undone = TaskRules.toggle(
        result,
        'shared',
        now: due,
        makeId: () => 'none',
        actor: 'a',
        activeMembers: {'a', 'b'},
      );
      expect(undone.single.rotationIndex, 0);
      expect(undone.single.completedBy, isNull);
    },
  );

  test('son üyeden sonra sıra başa döner', () {
    final next = TaskRules.nextTurn(
      order: ['a', 'b'],
      index: 1,
      assignedTo: 'b',
      activeMembers: {'a', 'b'},
    );
    expect(next, (memberId: 'a', index: 0));
  });

  test('tekrarlı, eski üyeli veya tutarsız atamalı sıra reddedilir', () {
    for (final order in [
      ['a', 'a'],
      ['a', 'gone'],
      ['a'],
    ]) {
      expect(
        () => TaskRules.nextTurn(
          order: order,
          index: 0,
          assignedTo: 'a',
          activeMembers: {'a', 'b'},
        ),
        throwsFormatException,
      );
    }
    expect(
      () => TaskRules.nextTurn(
        order: ['a', 'b'],
        index: 0,
        assignedTo: 'b',
        activeMembers: {'a', 'b'},
      ),
      throwsFormatException,
    );
  });

  test('üstlenme sorumluyu/sırayı korur ve yalnız üstlenen bırakabilir', () {
    final task = HomeTask(
      id: 't',
      title: 'Görev',
      personal: false,
      assignedTo: 'a',
    );
    final claimed = TaskRules.claim(task, 'b', {'a', 'b'});
    expect(claimed.assignedTo, 'a');
    expect(claimed.done, false);
    expect(
      () => TaskRules.claim(claimed, 'a', {'a', 'b'}),
      throwsFormatException,
    );
    expect(() => TaskRules.release(claimed, 'a'), throwsFormatException);
    expect(TaskRules.release(claimed, 'b').claimedBy, isNull);
    expect(
      () => TaskRules.claim(recurring(), 'a', {'a'}),
      throwsFormatException,
    );
  });
}
