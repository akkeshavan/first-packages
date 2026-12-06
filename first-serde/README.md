# first-serde

Serialization/deserialization library for the First language. Provides `SerdeValue`, a stable intermediate representation, with JSON encoding and decoding.

## Install

```json
// fir.json
{
  "dependencies": {
    "first-serde": {
      "git": "https://github.com/akkeshavan/first-packages",
      "subdir": "first-serde"
    }
  }
}
```

```bash
fir install
```

## Usage

```first
import * "serde";

// Build a value and encode to JSON
let user = serdeObj([
    serdeField("id",     serdeInt(42)),
    serdeField("name",   serdeStr("Alice")),
    serdeField("score",  serdeFloat(9.5)),
    serdeField("active", serdeBool(true)),
    serdeField("tags",   serdeArr([serdeStr("admin"), serdeStr("user")]))
]);
println(serdeToJson(user));
// → {"id":42,"name":"Alice","score":9.5,"active":true,"tags":["admin","user"]}

// Parse JSON
match serdeFromJson("{\"x\": 10, \"y\": \"hello\"}") {
    Ok(v) => {
        match serdeGetField(v, "x") {
            Ok(xv) => match fromSerdeInt(xv) {
                Ok(n) => println(intToString(n)),   // → 10
                Err(e) => println(e)
            },
            Err(e) => println(e)
        };
    },
    Err(e) => println("parse error: " + e)
};
```

## Serializing your own types

Write a function that maps your type to `SerdeValue`:

```first
import * "serde";

type Color = Red | Green | Blue;
type Point = { x: Int, y: Int };

function colorToSerde(c: Color) -> SerdeValue {
    return match c {
        Red   => serdeStr("red"),
        Green => serdeStr("green"),
        Blue  => serdeStr("blue")
    };
}

function pointToSerde(p: Point) -> SerdeValue {
    return serdeObj([
        serdeField("x", serdeInt(p.x)),
        serdeField("y", serdeInt(p.y))
    ]);
}

function pointFromSerde(v: SerdeValue) -> Result<Point, String> {
    match serdeGetField(v, "x") {
        Ok(xv) => match fromSerdeInt(xv) {
            Ok(x) => match serdeGetField(v, "y") {
                Ok(yv) => match fromSerdeInt(yv) {
                    Ok(y) => Ok({ x: x, y: y }),
                    Err(e) => Err(e)
                },
                Err(e) => Err(e)
            },
            Err(e) => Err(e)
        },
        Err(e) => Err(e)
    }
}
```

## API

### Type

```first
type SerdeValue =
    SNull
  | SBool(Bool)
  | SInt(Int)
  | SFloat(Float)
  | SStr(String)
  | SArr(Array<SerdeValue>)
  | SObj(Array<{ key: String, value: SerdeValue }>);
```

> JSON parsing always produces `SFloat` for numeric tokens (JSON has no integer/float distinction). `fromSerdeInt` accepts both `SInt` and `SFloat`.

### Constructors

| Function | Returns |
|----------|---------|
| `serdeNull()` | `SNull` |
| `serdeBool(b: Bool)` | `SBool(b)` |
| `serdeInt(n: Int)` | `SInt(n)` |
| `serdeFloat(f: Float)` | `SFloat(f)` |
| `serdeStr(s: String)` | `SStr(s)` |
| `serdeArr(items: Array<SerdeValue>)` | `SArr(items)` |
| `serdeObj(fields: Array<{key,value}>)` | `SObj(fields)` |
| `serdeField(key, val)` | `{key, value}` pair for `serdeObj` |

### Accessors

| Function | Description |
|----------|-------------|
| `fromSerdeBool(v)` | `Result<Bool, String>` |
| `fromSerdeInt(v)` | `Result<Int, String>` — accepts SInt or SFloat |
| `fromSerdeFloat(v)` | `Result<Float, String>` — accepts SFloat or SInt |
| `fromSerdeStr(v)` | `Result<String, String>` |
| `fromSerdeArr(v)` | `Result<Array<SerdeValue>, String>` |
| `fromSerdeObj(v)` | `Result<Array<{key,value}>, String>` |
| `serdeGetField(obj, key)` | `Result<SerdeValue, String>` — field lookup |
| `serdeGetIndex(arr, i)` | `Result<SerdeValue, String>` — array index |

### Type predicates

`serdeIsNull`, `serdeIsBool`, `serdeIsInt`, `serdeIsFloat`, `serdeIsNum` (true for SInt or SFloat), `serdeIsStr`, `serdeIsArr`, `serdeIsObj` — all `SerdeValue -> Bool`.

### JSON format

| Function | Description |
|----------|-------------|
| `serdeToJson(v)` | Encode to compact JSON string |
| `serdeFromJson(s)` | Parse JSON string → `Result<SerdeValue, String>` |

Float output strips trailing zeros: `serdeFloat(1.5)` → `"1.5"`, `serdeFloat(3.0)` → `"3"`.
