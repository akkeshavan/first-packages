# first-collections

Immutable `Map<K,V>` and `Set<K>` for the [First programming language](https://home.first-pl.in), backed by an AVL tree.

Keys must implement `Ord` — built-in types `Int`, `Float`, and `String` all qualify.

## Install

```bash
fir add first-collections
fir install
```

## Map usage

```first
import * "Collections";

interaction main() -> Unit {
    let m = mapFromList([{ key: "a", value: 1 }, { key: "b", value: 2 }]);

    let v = mapGet("a", m);          // Option<Int>: Some(1)
    let m2 = mapInsert("c", 3, m);  // new map with c→3 added
    let m3 = mapRemove("a", m2);    // new map without a

    let pairs = mapToList(m);       // sorted Array<{key,value}>
    let keys  = mapKeys(m);         // sorted Array<String>
    let size  = mapSize(m);         // Int
}
```

## Set usage

```first
import * "Collections";

interaction main() -> Unit {
    let s = setFromList(["banana", "apple", "cherry"]);

    let has = setMember("apple", s);    // true
    let s2  = setInsert("date", s);
    let s3  = setRemove("apple", s2);

    let u = setUnion(s, s2);
    let i = setIntersection(s, s2);
    let d = setDifference(s, s2);

    let sorted = setToList(s);         // sorted Array<String>
}
```

## API — Map

| Function | Description |
|---|---|
| `emptyMap<K,V>()` | Empty map |
| `mapInsert(key, value, m)` | Insert or overwrite; returns new map |
| `mapGet(key, m)` | `Option<V>` |
| `mapContains(key, m)` | `Bool` |
| `mapRemove(key, m)` | Returns new map without key |
| `mapSize(m)` | Number of entries |
| `mapToList(m)` | Sorted `Array<{key,value}>` |
| `mapFromList(pairs)` | Build from array |
| `mapKeys(m)` | Sorted `Array<K>` |
| `mapValues(m)` | `Array<V>` in key order |

## API — Set

| Function | Description |
|---|---|
| `emptySet<K>()` | Empty set |
| `setInsert(k, s)` | Insert; returns new set |
| `setMember(k, s)` | `Bool` |
| `setRemove(k, s)` | Returns new set without k |
| `setSize(s)` | Cardinality |
| `setToList(s)` | Sorted `Array<K>` |
| `setFromList(xs)` | Build from array |
| `setUnion(a, b)` | Set union |
| `setIntersection(a, b)` | Set intersection |
| `setDifference(a, b)` | a − b |

## Complexity

All operations are O(log n). The tree is height-balanced (AVL invariant).

## Tests

```bash
fir test   # runs test_map.first and test_set.first
```
