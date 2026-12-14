import 'dart:async';

import 'store.dart';

class Preview extends Store {
  final accounts = <String, String>{};
  final items = <String, List<Item>>{};
  final changes = StreamController<void>.broadcast();
  final users = StreamController<String?>.broadcast();
  int next = 0;
  @override
  Stream<String?> get sessions async* {
    yield null;
    yield* users.stream;
  }

  @override
  Future<void> enter(String email, String password, bool create) async {
    if (create && accounts.containsKey(email)) {
      throw StateError('Account already exists.');
    }
    if (create) {
      accounts[email] = password;
    }
    if (accounts[email] != password) {
      throw StateError('Check your email and password.');
    }
    users.add(email);
  }

  @override
  Future<void> logout() async => users.add(null);
  @override
  Stream<List<Item>> watch(String uid) async* {
    yield items[uid] ?? [];
    await for (final _ in changes.stream) {
      yield items[uid] ?? [];
    }
  }

  @override
  Future<void> save(String uid, Item item) async {
    final list = items[uid] ??= [];
    list.removeWhere((e) => e.id == item.id);
    list.add((
      id: item.id.isEmpty ? (next++).toString() : item.id,
      title: item.title,
      description: item.description,
      icon: item.icon,
    ));
    list.sort((a, b) => a.title.compareTo(b.title));
    changes.add(null);
  }

  @override
  Future<void> remove(String uid, String id) async {
    items[uid]!.removeWhere((e) => e.id == id);
    changes.add(null);
  }
}
