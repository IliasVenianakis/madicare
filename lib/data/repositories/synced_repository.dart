import 'dart:async';
import 'dart:developer';

import '../../core/connectivity.dart';
import '../local/json_store.dart';
import '../models/syncable.dart';
import '../models/tombstone.dart';
import '../remote/firestore_user_collection.dart';

/// Local-first repository shared by medicines and doctors.
///
/// Every change is written to the local file first (so the app works
/// offline) and marked `dirty`. If the device is online the change is pushed
/// to Firestore right away; otherwise the next [sync] pushes it.
///
/// [sync] merges the two sides record by record:
/// * local dirty + newer (or equal) than Firestore -> local wins, uploaded
/// * otherwise -> Firestore wins
/// * only local, dirty -> uploaded (created offline)
/// * only local, not dirty -> it was deleted on another device -> removed
/// * only in Firestore -> downloaded
/// * deleted locally while offline (tombstone) -> deleted in Firestore
class SyncedRepository<T extends Syncable<T>> {
  SyncedRepository({
    required this.local,
    required this.tombstones,
    required FirestoreUserCollection<T> Function() remote,
    Future<bool> Function()? online,
    int Function()? clock,
  })  : _remoteFactory = remote,
        _online = online ?? isOnline,
        _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final JsonStore<T> local;
  final JsonStore<Tombstone> tombstones;
  final FirestoreUserCollection<T> Function() _remoteFactory;
  final Future<bool> Function() _online;
  final int Function() _clock;

  FirestoreUserCollection<T>? _remoteInstance;
  FirestoreUserCollection<T> get _remote =>
      _remoteInstance ??= _remoteFactory();

  Future<List<T>> list(String owner) => local.readForUser(owner);

  Future<T?> find(String owner, int id) => local.find(owner, id);

  Future<List<int>> allIds() async =>
      (await local.readAll()).map((e) => e.id).toList();

  /// Firestore keeps a write pending (and its Future open) while there is
  /// no real connection, even if the phone reports wifi. Remote calls are
  /// therefore bounded; a timed-out record simply stays dirty.
  static const Duration remoteTimeout = Duration(seconds: 15);

  /// Creates or updates [item] locally and starts the upload in the
  /// background, so saving (and scheduling its reminders) never waits for
  /// the network.
  Future<T> save(T item) async {
    final changed = item.touched(_clock());
    await local.upsert(changed);
    unawaited(_tryPush(changed));
    return changed;
  }

  /// Changes one record atomically (read + change + write under one lock).
  /// Pass `push: false` from places without Firebase (background isolate).
  Future<T?> modify(String owner, int id, T Function(T current) change,
      {bool push = true}) async {
    final now = _clock();
    final updated =
        await local.update(owner, id, (current) => change(current).touched(now));
    if (updated != null && push) unawaited(_tryPush(updated));
    return updated;
  }

  Future<void> delete(String owner, int id) async {
    await local.remove(owner, id);
    await tombstones.upsert(Tombstone(owner: owner, id: id));
    if (!await _online()) return;
    unawaited(() async {
      try {
        await _remote.delete(owner, '$id').timeout(remoteTimeout);
        await tombstones.remove(owner, id);
      } catch (e) {
        log('Delete of $id will be retried on next sync: $e');
      }
    }());
  }

  /// Two-way merge with Firestore. Returns the merged list, or the local
  /// list unchanged when offline.
  Future<List<T>> sync(String owner) async {
    if (!await _online()) return list(owner);

    // 1. Deletions made offline.
    for (final tomb in await tombstones.readForUser(owner)) {
      try {
        await _remote.delete(owner, '${tomb.id}').timeout(remoteTimeout);
        await tombstones.remove(owner, tomb.id);
      } catch (e) {
        log('Could not delete ${tomb.id} remotely: $e');
      }
    }
    final pendingDeletes =
        (await tombstones.readForUser(owner)).map((t) => t.id).toSet();

    // 2. Merge.
    final remoteById = {
      for (final r in await _remote.fetchAll(owner).timeout(remoteTimeout))
        if (!pendingDeletes.contains(r.id)) r.id: r,
    };
    final localById = {for (final l in await list(owner)) l.id: l};

    final merged = <T>[];
    for (final id in {...localById.keys, ...remoteById.keys}) {
      final l = localById[id];
      final r = remoteById[id];
      if (l != null && r != null) {
        if (l.dirty && l.updatedAt >= r.updatedAt) {
          merged.add(await _pushOrKeepDirty(l));
        } else {
          merged.add(r.synced());
        }
      } else if (l != null) {
        if (l.dirty) merged.add(await _pushOrKeepDirty(l));
        // else: it was uploaded before and is gone now -> deleted elsewhere.
      } else if (r != null) {
        merged.add(r.synced());
      }
    }

    // Write the result, keeping anything the user changed while the sync
    // was talking to Firestore (it will be uploaded by the next sync).
    late List<T> result;
    await local.transformForUser(owner, (current) {
      final byId = {for (final m in merged) m.id: m};
      final currentIds = <int>{};
      for (final c in current) {
        currentIds.add(c.id);
        final before = localById[c.id];
        if (before == null ? c.dirty : c.updatedAt != before.updatedAt) {
          byId[c.id] = c; // created or edited during the sync
        }
      }
      for (final id in localById.keys) {
        if (!currentIds.contains(id)) byId.remove(id); // deleted meanwhile
      }
      return result = byId.values.toList();
    });
    return result;
  }

  /// Removes everything of [owner], locally and (if [remote]) in Firestore.
  Future<void> deleteAllFor(String owner, {bool remote = true}) async {
    if (remote) await _remote.deleteAll(owner);
    await local.removeForUser(owner);
    await tombstones.removeForUser(owner);
  }

  Future<T> _pushOrKeepDirty(T item) async {
    try {
      await _remote.put(item.owner, item).timeout(remoteTimeout);
      return item.synced();
    } catch (e) {
      log('Upload of ${item.id} failed, will retry: $e');
      return item;
    }
  }

  Future<void> _tryPush(T item) async {
    if (!await _online()) return;
    try {
      await _remote.put(item.owner, item).timeout(remoteTimeout);
      // Mark clean only if nobody changed the record in the meantime.
      await local.update(item.owner, item.id,
          (current) => current.updatedAt == item.updatedAt ? current.synced() : current);
    } catch (e) {
      log('Upload of ${item.id} failed, will retry on next sync: $e');
    }
  }
}
