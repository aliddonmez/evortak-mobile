// Test-only SDK boundary: full production save batch goes unchanged to demo rules.
// ignore_for_file: subtype_of_sealed_class
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/task_rules.dart';

import 'task_history_repository_test.dart' as doubles;

Future<Map<String, dynamic>> bridge(Map<String, dynamic> request) async {
  final p = await Process.start('/usr/bin/python3', [
    'tool/task_wire_bridge.py',
  ]);
  p.stdin.write(jsonEncode(request));
  await p.stdin.close();
  final out = await utf8.decoder.bind(p.stdout).join();
  final err = await utf8.decoder.bind(p.stderr).join();
  if (await p.exitCode != 0) throw StateError(err);
  return jsonDecode(out) as Map<String, dynamic>;
}

dynamic decodeValue(Map v) {
  if (v.containsKey('nullValue')) return null;
  if (v.containsKey('timestampValue')) {
    return Timestamp.fromDate(DateTime.parse(v['timestampValue']));
  }
  if (v.containsKey('mapValue')) {
    return {
      for (final e in ((v['mapValue']['fields'] ?? {}) as Map).entries)
        e.key: decodeValue(e.value),
    };
  }
  if (v.containsKey('integerValue')) return int.parse(v['integerValue']);
  if (v.containsKey('arrayValue')) {
    return [for (final x in v['arrayValue']['values'] ?? []) decodeValue(x)];
  }
  return v.values.single;
}

Map<String, dynamic> encodeValue(dynamic v) {
  if (v == null) return {'nullValue': null};
  if (v is Timestamp) {
    return {'timestampValue': v.toDate().toUtc().toIso8601String()};
  }
  if (v is bool) return {'booleanValue': v};
  if (v is int) return {'integerValue': '$v'};
  if (v is String) return {'stringValue': v};
  if (v is Map) {
    return {
      'mapValue': {'fields': v.map((k, x) => MapEntry(k, encodeValue(x)))},
    };
  }
  if (v is List) {
    return {
      'arrayValue': {'values': v.map(encodeValue).toList()},
    };
  }
  throw StateError('Unsupported wire type ${v.runtimeType}');
}

class WireContext extends doubles.MetadataContext {
  @override
  String get userId => 'mert';
  @override
  FirebaseFirestore get database => WireDatabase(this);
}

class WireDatabase implements FirebaseFirestore {
  WireDatabase(this.context);
  final WireContext context;
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      doubles.TestCollection(path, context);
  @override
  WriteBatch batch() => WireBatch(context);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class WireBatch implements WriteBatch {
  WireBatch(this.context);
  final WireContext context;
  final writes = <Map<String, dynamic>>[];
  void write(DocumentReference doc, Map data, {bool update = false}) {
    final fields = <String, dynamic>{}, transforms = <Map<String, dynamic>>[];
    for (final e in data.entries) {
      if (e.value is FieldValue) {
        transforms.add({
          'fieldPath': e.key,
          'setToServerValue': 'REQUEST_TIME',
        });
      } else {
        fields[e.key] = encodeValue(e.value);
      }
    }
    writes.add({
      'update': {
        'name':
            'projects/demo-evortak/databases/(default)/documents/${doc.path}',
        'fields': fields,
      },
      if (update) 'updateMask': {'fieldPaths': fields.keys.toList()},
      if (transforms.isNotEmpty) 'updateTransforms': transforms,
    });
  }

  @override
  void set<T>(DocumentReference<T> doc, T data, [SetOptions? options]) =>
      write(doc, data as Map);
  @override
  void update<T>(DocumentReference<T> doc, T data) =>
      write(doc, data as Map, update: true);
  @override
  void delete(DocumentReference doc) => writes.add({
    'delete': 'projects/demo-evortak/databases/(default)/documents/${doc.path}',
  });
  @override
  Future<void> commit() async {
    final result = await bridge({
      'op': 'commit',
      'actor': context.userId,
      'writes': writes,
    });
    expect(result['status'], 200, reason: jsonEncode(result));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<({FirestoreTaskRepository repo, List<HomeTask> tasks})> loaded() async {
  final data = await bridge({'op': 'read'});
  final c = WireContext();
  for (final d in data['documents'] ?? []) {
    c.documents[(d['name'] as String).split('/').last] = {
      for (final e in (d['fields'] as Map).entries) e.key: decodeValue(e.value),
    };
  }
  final repo = FirestoreTaskRepository(c, 'wire-home');
  return (repo: repo, tasks: await repo.load());
}

void main() {
  test('AC-EV-35.1/2 actual save: Mert completes Ali rotation, undo, recomplete, chain', () async {
    await bridge({'op': 'seed'});
    var s = await loaded();
    await s.repo.save([
      HomeTask(
        id: 'rotation',
        title: 'Sıralı mutfak',
        personal: false,
        assignedTo: 'ali',
        rotationMemberIds: ['ali', 'saner', 'mert'],
        rotationIndex: 0,
        timing: TaskTiming(DateTime.utc(2026, 12, 23, 9), TaskRepeat.daily),
      ),
    ]);
    s.repo.close();
    Future<void> toggle(String id, String next) async {
      s = await loaded();
      final tasks = TaskRules.toggle(
        s.tasks,
        id,
        now: DateTime.utc(2026, 12, 23, 10),
        makeId: () => next,
        actor: 'mert',
        actorName: 'Mert',
        activeMembers: {'ali', 'saner', 'mert'},
      );
      await s.repo.save(tasks);
      s.repo.close();
    }

    await toggle('rotation', 'child');
    s = await loaded();
    expect(s.tasks.firstWhere((t) => t.id == 'rotation').completedBy, 'mert');
    expect(s.tasks.firstWhere((t) => t.id == 'rotation').assignedTo, 'ali');
    expect(s.tasks.firstWhere((t) => t.id == 'child').assignedTo, 'saner');
    s.repo.close();
    await toggle('rotation', 'unused');
    s = await loaded();
    expect(s.tasks.single.done, false);
    s.repo.close();
    await toggle('rotation', 'child2');
    await toggle('child2', 'child3');
    final history = await bridge({'op': 'read'});
    expect((history['history'] as List).length, 3);
    s = await loaded();
    final saved = [for (final t in s.tasks) t.id];
    await s.repo.save(TaskRules.delete(s.tasks, 'child3'));
    s.repo.close();
    s = await loaded();
    expect(s.tasks.length, saved.length - 1);
    s.repo.close();
    final after = await bridge({'op': 'read'});
    expect((after['history'] as List).length, 3);
    // AC-EV-35.3: renamed non-recurring task stays active after two undos;
    // historical titles stay as recorded, unrelated rotation records survive.
    s = await loaded();
    await s.repo.save([
      ...s.tasks,
      HomeTask(
        id: 'plain',
        title: 'deneme mutfakk',
        personal: false,
        assignedTo: 'saner',
      ),
    ]);
    s.repo.close();
    await toggle('plain', 'unused');
    await toggle('plain', 'unused');
    await toggle('plain', 'unused');
    await toggle('plain', 'unused');
    s = await loaded();
    await s.repo.save([
      for (final t in s.tasks)
        t.id == 'plain'
            ? t.edit(title: 'Mutfak deneme güncel', timing: t.timing)
            : t,
    ]);
    s.repo.close();
    s = await loaded();
    expect(
      s.tasks.firstWhere((t) => t.id == 'plain').title,
      'Mutfak deneme güncel',
    );
    expect(s.tasks.firstWhere((t) => t.id == 'plain').done, false);
    expect(s.tasks.any((t) => t.id == 'rotation'), true);
    s.repo.close();
    final renamed = await bridge({'op': 'read'});
    final facts = [
      for (final d in renamed['history'])
        if (decodeValue(d['fields']['taskId']) == 'plain') d,
    ];
    expect(facts.length, 2);
    expect(
      facts.every((d) => decodeValue(d['fields']['title']) == 'deneme mutfakk'),
      true,
    );
    s = await loaded();
    await s.repo.save([
      for (final t in s.tasks)
        t.id == 'plain'
            ? TaskRules.claim(t, 'mert', {'ali', 'saner', 'mert'})
            : t,
    ]);
    s.repo.close();
    await toggle('plain', 'unused');
    s = await loaded();
    final stillHere = s.tasks.firstWhere((t) => t.id == 'plain');
    expect(stillHere.title, 'Mutfak deneme güncel');
    expect(stillHere.done, true);
    expect(stillHere.completedBy, 'mert');
    s.repo.close();
    // AC-EV-36.5: bulk repair must not multiply inbox writes per task.
    s = await loaded();
    await s.repo.save([
      ...s.tasks,
      for (var i = 0; i < 20; i++)
        HomeTask(
          id: 'bulk$i',
          title: 'Toplu görev $i',
          personal: false,
          assignedTo: 'ali',
        ),
    ]);
    s.repo.close();
    final beforeBulk = await bridge({'op': 'inbox', 'actor': 'saner'});
    final countBefore = (beforeBulk['documents'] as List?)?.length ?? 0;
    s = await loaded();
    await s.repo.save([
      for (final t in s.tasks)
        t.id.startsWith('bulk')
            ? t.edit(
                title: t.title,
                timing: t.timing,
                assignee: 'saner',
                updateAssignee: true,
              )
            : t,
    ]);
    s.repo.close();
    final afterBulk = await bridge({'op': 'inbox', 'actor': 'saner'});
    expect((afterBulk['documents'] as List).length, countBefore + 1);
  }, skip: !const bool.fromEnvironment('TASK_WIRE_BACKEND'));
}
