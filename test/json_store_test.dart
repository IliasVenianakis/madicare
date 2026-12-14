import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:medicare/data/local/json_store.dart';

class _Item {
  _Item(this.owner, this.id, this.value);
  final String owner;
  final int id;
  final int value;
}

void main() {
  late Directory dir;
  late JsonStore<_Item> store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('json_store_test');
    store = JsonStore<_Item>(
      fileName: 'items.json',
      fromJson: (j) => _Item(j['owner'] as String, j['id'] as int, j['value'] as int),
      toJson: (i) => {'owner': i.owner, 'id': i.id, 'value': i.value},
      ownerOf: (i) => i.owner,
      keyOf: (i) => i.id,
      directory: () async => dir,
    );
  });

  tearDown(() => dir.delete(recursive: true));

  test('writing one user never removes another user', () async {
    await store.upsertAll([_Item('a', 1, 1), _Item('b', 1, 1)]);
    await store.replaceForUser('a', [_Item('a', 2, 2)]);
    expect((await store.readForUser('b')).length, 1);
    expect((await store.readForUser('a')).single.id, 2);
  });

  test('parallel updates are not lost', () async {
    await store.upsert(_Item('a', 1, 0));
    await Future.wait(List.generate(
        50, (_) => store.update('a', 1, (i) => _Item(i.owner, i.id, i.value + 1))));
    expect((await store.find('a', 1))!.value, 50);
  });

  test('a corrupt file raises instead of being treated as empty', () async {
    await File('${dir.path}/items.json').writeAsString('[{"owner": "a"');
    expect(store.readAll(), throwsFormatException);
  });

  test('records that cannot be parsed are kept', () async {
    await File('${dir.path}/items.json').writeAsString(json.encode([
      {'owner': 'a', 'id': 1, 'value': 1},
      {'something': 'unknown'},
    ]));
    await store.upsert(_Item('a', 2, 2));
    final raw = json.decode(await File('${dir.path}/items.json').readAsString())
        as List;
    expect(raw.length, 3);
  });
}
