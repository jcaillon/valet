# Test suite lib-math

## Test script 00.lib-math

### ✅ Testing math::moveFloatingPoint function

❯ `math::moveFloatingPoint 1234 1`

Returned variables:

```text
REPLY='12340'
```

❯ `math::moveFloatingPoint 0.0001234 4`

Returned variables:

```text
REPLY='1.234'
```

❯ `math::moveFloatingPoint 1234 -2`

Returned variables:

```text
REPLY='12.34'
```

