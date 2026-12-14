typedef Item = ({String id, String title, String description, int icon});

abstract class Store {
  Stream<String?> get sessions;
  Future<void> enter(String email, String password, bool create);
  Future<void> logout();
  Stream<List<Item>> watch(String uid);
  Future<void> save(String uid, Item item);
  Future<void> remove(String uid, String id);
}
