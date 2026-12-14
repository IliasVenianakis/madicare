import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Generic local JSON "table".
///
/// Each table only describes *how* to convert its records; reading,
/// writing, locking and per-user filtering live here once.
///
/// Guarantees:
/// * Writing one user's records never removes other users' records.
/// * Operations on the same file run one after the other (no lost updates
///   when the UI, a notification action and the sync touch the file at once).
/// * Writes are atomic: the data goes to a temporary file that then replaces
///   the real one, so a crash can never leave half a JSON file behind.
/// * A file that cannot be read raises an error instead of silently
///   returning an empty list (which could then be written back).
/// * Records that fail to parse are kept in the file untouched.
class JsonStore<T> {
  JsonStore({
    required this.fileName,
    required this.fromJson,
    required this.toJson,
    required this.ownerOf,
    required this.keyOf,
    Future<Directory> Function()? directory,
  }) : _directory = directory ?? getApplicationDocumentsDirectory;

  final String fileName;
  final T Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(T item) toJson;

  /// E-mail of the user a record belongs to.
  final String Function(T item) ownerOf;

  /// Unique key of a record inside its owner (id, e-mail...).
  final Object Function(T item) keyOf;

  final Future<Directory> Function() _directory;

  // One queue per file name, shared by every JsonStore of this isolate.
  static final Map<String, Future<void>> _queues = {};

  // ------------------------------------------------------------- reading --

  Future<List<T>> readAll() => _locked(() async {
        final rows = await _readRows();
        return rows.map((r) => r.item).whereType<T>().toList();
      });

  Future<List<T>> readForUser(String owner) async =>
      (await readAll()).where((item) => ownerOf(item) == owner).toList();

  Future<T?> find(String owner, Object key) async {
    for (final item in await readForUser(owner)) {
      if (keyOf(item) == key) return item;
    }
    return null;
  }

  // ------------------------------------------------------------- writing --

  /// Inserts the record, or replaces the one with the same owner and key.
  Future<void> upsert(T item) => upsertAll([item]);

  Future<void> upsertAll(Iterable<T> items) => _locked(() async {
        final rows = await _readRows();
        for (final item in items) {
          final index = rows.indexWhere((r) => r.matches(item, this));
          final row = _Row<T>(toJson(item), item);
          if (index == -1) {
            rows.add(row);
          } else {
            rows[index] = row;
          }
        }
        await _writeRows(rows);
      });

  /// Reads, changes and writes one record as a single locked step.
  /// Returns the new record, or null when it does not exist.
  Future<T?> update(String owner, Object key, T Function(T current) change) =>
      _locked(() async {
        final rows = await _readRows();
        final index = rows.indexWhere((r) =>
            r.item != null &&
            ownerOf(r.item as T) == owner &&
            keyOf(r.item as T) == key);
        if (index == -1) return null;
        final updated = change(rows[index].item as T);
        rows[index] = _Row<T>(toJson(updated), updated);
        await _writeRows(rows);
        return updated;
      });

  Future<void> remove(String owner, Object key) => _locked(() async {
        final rows = await _readRows();
        rows.removeWhere((r) =>
            r.item != null &&
            ownerOf(r.item as T) == owner &&
            keyOf(r.item as T) == key);
        await _writeRows(rows);
      });

  /// Replaces every record of [owner] with [items]. Other users untouched.
  Future<void> replaceForUser(String owner, Iterable<T> items) =>
      _locked(() async {
        final rows = await _readRows()
          ..removeWhere((r) => r.item != null && ownerOf(r.item as T) == owner);
        rows.addAll(items.map((i) => _Row<T>(toJson(i), i)));
        await _writeRows(rows);
      });

  Future<void> removeForUser(String owner) => replaceForUser(owner, const []);

  /// Replaces the records of [owner] with `change(current records)` as one
  /// locked step, so nothing written in between is lost.
  Future<void> transformForUser(
          String owner, List<T> Function(List<T> current) change) =>
      _locked(() async {
        final rows = await _readRows();
        final mine = rows
            .where((r) => r.item != null && ownerOf(r.item as T) == owner)
            .map((r) => r.item as T)
            .toList();
        final updated = change(mine);
        rows
          ..removeWhere((r) => r.item != null && ownerOf(r.item as T) == owner)
          ..addAll(updated.map((i) => _Row<T>(toJson(i), i)));
        await _writeRows(rows);
      });

  // ------------------------------------------------------------ internals --

  Future<R> _locked<R>(Future<R> Function() action) {
    final previous = _queues[fileName] ?? Future<void>.value();
    final completer = Completer<void>();
    _queues[fileName] = completer.future;
    return previous.then((_) => action()).whenComplete(() {
      completer.complete();
      if (identical(_queues[fileName], completer.future)) {
        _queues.remove(fileName);
      }
    });
  }

  Future<File> _file() async =>
      File('${(await _directory()).path}/$fileName');

  Future<List<_Row<T>>> _readRows() async {
    final file = await _file();
    if (!await file.exists()) return [];
    final contents = await file.readAsString();
    if (contents.trim().isEmpty) return [];

    final decoded = json.decode(contents); // throws on a corrupt file
    if (decoded is! List) {
      throw FormatException('$fileName does not contain a JSON list');
    }
    return decoded.whereType<Map>().map((raw) {
      final map = Map<String, dynamic>.from(raw);
      try {
        return _Row<T>(map, fromJson(map));
      } catch (e) {
        log('JsonStore($fileName): keeping a record it cannot parse: $e');
        return _Row<T>(map, null);
      }
    }).toList();
  }

  Future<void> _writeRows(List<_Row<T>> rows) async {
    final file = await _file();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(json.encode(rows.map((r) => r.raw).toList()),
        flush: true);
    await temp.rename(file.path);
  }
}

class _Row<T> {
  _Row(this.raw, this.item);

  final Map<String, dynamic> raw;

  /// Null when [raw] could not be parsed.
  final T? item;

  bool matches(T other, JsonStore<T> store) =>
      item != null &&
      store.ownerOf(item as T) == store.ownerOf(other) &&
      store.keyOf(item as T) == store.keyOf(other);
}
