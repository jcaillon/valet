# Test suite lib-json

## Test script 00.lib-json

### Testing json::parseFile function

> cat `resources/ok/empty-array.json`

```text
[]

```

❯ `json::parseFile resources/ok/empty-array.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP2=(
['length']='0'
)
```

> cat `resources/ok/empty-object.json`

```text
{}

```

❯ `json::parseFile resources/ok/empty-object.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
```

> cat `resources/ok/nested-arrays.json`

```text
[
  [1, 2],
  [],
  [{"values": [true, false, null]}, {"values": []}]
]

```

❯ `json::parseFile resources/ok/nested-arrays.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['[0][0]']='1'
['[0][1]']='2'
['[2][0].values[0]']='true'
['[2][0].values[1]']='false'
['[2][0].values[2]']='null'
)
REPLY_MAP2=(
['[0].length']='2'
['[0][0]']='!!int'
['[0][1]']='!!int'
['[1].length']='0'
['[2].length']='2'
['[2][0].values.length']='3'
['[2][0].values[0]']='!!bool'
['[2][0].values[1]']='!!bool'
['[2][0].values[2]']='!!null'
['[2][1].values.length']='0'
['length']='3'
)
```

> cat `resources/ok/numbers.json`

```text
{
  "zero": 0,
  "negative": -42,
  "fraction": -1.5,
  "exponent": 1.25e3,
  "integerString": "42",
  "nullString": "null"
}

```

❯ `json::parseFile resources/ok/numbers.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['exponent']='1.25e3'
['fraction']='-1.5'
['integerString']='42'
['negative']='-42'
['nullString']='null'
['zero']='0'
)
REPLY_MAP2=(
['exponent']='!!float'
['fraction']='!!float'
['negative']='!!int'
['zero']='!!int'
)
```

> cat `resources/ok/object.json`

```text
{
  "name": "example",
  "stringBool": "true",
  "escaped": "\nline2\tunicode\"':\u2764",
  "active": true,
  "count": 42,
  "ratio": 1.5,
  "nothing": null,
  "nested": {
    "key.with.dot": "dotted",
    "key[bracket]": "bracketed",
    "items": ["one", false, {"value": 3}],
    "empty": []
  }
}

```

❯ `json::parseFile resources/ok/object.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['active']='true'
['count']='42'
['escaped']='
line2	unicode"'"'"':❤'
['name']='example'
['nested."key.with.dot"']='dotted'
['nested."key[bracket]"']='bracketed'
['nested.items[0]']='one'
['nested.items[1]']='false'
['nested.items[2].value']='3'
['nothing']='null'
['ratio']='1.5'
['stringBool']='true'
)
REPLY_MAP2=(
['active']='!!bool'
['count']='!!int'
['nested.empty.length']='0'
['nested.items.length']='3'
['nested.items[1]']='!!bool'
['nested.items[2].value']='!!int'
['nothing']='!!null'
['ratio']='!!float'
)
```

> cat `resources/ok/root-array.json`

```text
[true, 42, "text", null, [1, 2], {"name": "value"}]

```

❯ `json::parseFile resources/ok/root-array.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['[0]']='true'
['[1]']='42'
['[2]']='text'
['[3]']='null'
['[4][0]']='1'
['[4][1]']='2'
['[5].name']='value'
)
REPLY_MAP2=(
['[0]']='!!bool'
['[1]']='!!int'
['[3]']='!!null'
['[4].length']='2'
['[4][0]']='!!int'
['[4][1]']='!!int'
['length']='6'
)
```

> cat `resources/ok/root-bool.json`

```text
true

```

❯ `json::parseFile resources/ok/root-bool.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['@[0]']='true'
)
REPLY_MAP2=(
['@[0]']='!!bool'
)
```

> cat `resources/ok/root-null.json`

```text
null

```

❯ `json::parseFile resources/ok/root-null.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['@[0]']='null'
)
REPLY_MAP2=(
['@[0]']='!!null'
)
```

> cat `resources/ok/root-string.json`

```text
"hello"

```

❯ `json::parseFile resources/ok/root-string.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['@[0]']='hello'
)
```

> cat `resources/ok/strings.json`

```text
{
  "empty": "",
  "quote": "say\n \"hello\"",
  "unicode": "café",
  "brackets": "[text]"
}
```

❯ `json::parseFile resources/ok/strings.json`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['brackets']='[text]'
['empty']=''
['quote']='say
 "hello"'
['unicode']='café'
)
```

### Testing json parsing with noFail

❯ `json::parseFile resources/ok/object.json noFail=true`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['active']='true'
['count']='42'
['escaped']='
line2	unicode"'"'"':❤'
['name']='example'
['nested."key.with.dot"']='dotted'
['nested."key[bracket]"']='bracketed'
['nested.items[0]']='one'
['nested.items[1]']='false'
['nested.items[2].value']='3'
['nothing']='null'
['ratio']='1.5'
['stringBool']='true'
)
REPLY_MAP2=(
['active']='!!bool'
['count']='!!int'
['nested.empty.length']='0'
['nested.items.length']='3'
['nested.items[1]']='!!bool'
['nested.items[2].value']='!!int'
['nothing']='!!null'
['ratio']='!!float'
)
```

❯ `json::parseString jsonData noFail=true`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['active']='true'
['count']='42'
['escaped']='
line2	unicode"'"'"':❤'
['name']='example'
['nested."key.with.dot"']='dotted'
['nested."key[bracket]"']='bracketed'
['nested.items[0]']='one'
['nested.items[1]']='false'
['nested.items[2].value']='3'
['nothing']='null'
['ratio']='1.5'
['stringBool']='true'
)
REPLY_MAP2=(
['active']='!!bool'
['count']='!!int'
['nested.empty.length']='0'
['nested.items.length']='3'
['nested.items[1]']='!!bool'
['nested.items[2].value']='!!int'
['nothing']='!!null'
['ratio']='!!float'
)
```

### Testing KO json::parseFile and json::parseString functions

> cat `resources/ko/unclosed-string.json`

```text
{"name": "unclosed}

```

❯ `json::parseFile resources/ko/unclosed-string.json noFail=true`

Returned variables:

```text
REPLY_CODE='1'
REPLY='Error parsing the file ⌜resources/ko/unclosed-string.json⌝ at line 1: invalid JSON flow collection (collection not closed).'
```

❯ `json::parseFile resources/ko/unclosed-string.json`

Exited with code: `1`

**Error output**:

```text
FAIL     Error parsing the file ⌜resources/ko/unclosed-string.json⌝ at line 1: invalid JSON flow collection (collection not closed).
```

❯ `json::parseString jsonData noFail=true`

Returned variables:

```text
REPLY_CODE='1'
REPLY='Error parsing the content of ⌜jsonData⌝ at line 1: invalid JSON flow collection (collection not closed).'
```

❯ `json::parseString jsonData`

Exited with code: `1`

**Error output**:

```text
FAIL     Error parsing the content of ⌜jsonData⌝ at line 1: invalid JSON flow collection (collection not closed).
```

> cat `resources/ko/unclosed.json`

```text
{
  "nested": [
    {"value": 1}

```

❯ `json::parseFile resources/ko/unclosed.json noFail=true`

Returned variables:

```text
REPLY_CODE='1'
REPLY='Error parsing the file ⌜resources/ko/unclosed.json⌝ at line 3: invalid JSON flow collection (collection not closed).'
REPLY_MAP=(
['nested[0].value']='1'
)
REPLY_MAP2=(
['nested.length']='0'
['nested[0].value']='!!int'
)
```

❯ `json::parseFile resources/ko/unclosed.json`

Exited with code: `1`

**Error output**:

```text
FAIL     Error parsing the file ⌜resources/ko/unclosed.json⌝ at line 3: invalid JSON flow collection (collection not closed).
```

❯ `json::parseString jsonData noFail=true`

Returned variables:

```text
REPLY_CODE='1'
REPLY='Error parsing the content of ⌜jsonData⌝ at line 3: invalid JSON flow collection (collection not closed).'
REPLY_MAP=(
['nested[0].value']='1'
)
REPLY_MAP2=(
['nested.length']='0'
['nested[0].value']='!!int'
)
```

❯ `json::parseString jsonData`

Exited with code: `1`

**Error output**:

```text
FAIL     Error parsing the content of ⌜jsonData⌝ at line 3: invalid JSON flow collection (collection not closed).
```

### Testing json parsing with visitor

❯ `json::parseFile resources/ok/object.json onKeyValueFunction=jsonVisitor`

**Standard output**:

```text
name = example (string)
stringBool = true (string)
escaped = 
line2	unicode"':❤ (string)
active = true (!!bool)
count = 42 (!!int)
ratio = 1.5 (!!float)
nothing = null (!!null)
nested."key.with.dot" = dotted (string)
nested."key[bracket]" = bracketed (string)
nested.items[0] = one (string)
nested.items[1] = false (!!bool)
nested.items[2].value = 3 (!!int)
```

❯ `json::parseString jsonData onKeyValueFunction=jsonVisitor`

**Standard output**:

```text
name = example (string)
stringBool = true (string)
escaped = 
line2	unicode"':❤ (string)
active = true (!!bool)
count = 42 (!!int)
ratio = 1.5 (!!float)
nothing = null (!!null)
nested."key.with.dot" = dotted (string)
nested."key[bracket]" = bracketed (string)
nested.items[0] = one (string)
nested.items[1] = false (!!bool)
nested.items[2].value = 3 (!!int)
```

### Testing the results of json::parseFile and json::parseString

Outputs of json::parseFile and json::parseString are equal for all valid files.

### Testing results are replaced between parses

❯ `parseTwice`

Returned variables:

```text
REPLY_CODE='0'
REPLY=''
REPLY_MAP=(
['second']='false'
)
REPLY_MAP2=(
['second']='!!bool'
)
```

### Testing json::escapeToQuotedString

❯ `escapeJsonString ''`

Returned variables:

```text
REPLY='""'
```

❯ `escapeJsonString ordinary\ text\ /\ with\ spaces`

Returned variables:

```text
REPLY='"ordinary text / with spaces"'
```

❯ `escapeJsonString say\ \"hello\"\ \\\ world`

Returned variables:

```text
REPLY='"say \"hello\" \\ world"'
```

❯ `escapeJsonString \\n\ \\u000a\ \\\"`

Returned variables:

```text
REPLY='"\\n \\u000a \\\""'
```

❯ `escapeJsonString $'\001\002\003\004\005\006\a\b\t\n\v\016\017\020\021\022\023\024\025\026\027\030\031\032\E\034\035\036\037\177'`

Returned variables:

```text
REPLY='"\u0001\u0002\u0003\u0004\u0005\u0006\u0007\u0008\u0009\u000a\u000b\u000e\u000f\u0010\u0011\u0012\u0013\u0014\u0015\u0016\u0017\u0018\u0019\u001a\u001b\u001c\u001d\u001e\u001f\u007f"'
```

❯ `escapeJsonString $'before\t"middle\\\nend'`

Returned variables:

```text
REPLY='"before\u0009\"middle\\\u000aend"'
```

