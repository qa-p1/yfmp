/// Bounded LRU map with per-entry time-to-live.
class LruCache<K, V> {
  LruCache(this.capacity, this.ttl);

  final int capacity;
  final Duration ttl;
  final _map = <K, (DateTime, V)>{};

  V? operator [](K key) {
    final e = _map.remove(key);
    if (e == null) return null;
    if (DateTime.now().difference(e.$1) > ttl) return null;
    _map[key] = e;
    return e.$2;
  }

  void operator []=(K key, V value) {
    _map
      ..remove(key)
      ..[key] = (DateTime.now(), value);
    while (_map.length > capacity) {
      _map.remove(_map.keys.first);
    }
  }

  void remove(K key) => _map.remove(key);
  void clear() => _map.clear();
  int get length => _map.length;
}
