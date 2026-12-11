---
title: math
cascade:
  type: docs
url: /docs/libraries/math
---

## math::moveFloatingPoint

Takes a given number and moves the floating point to the left or to the right.
e.g. 1234567 → 1.234567

Inputs:

- `$1`: **number** _as int_:

  the number for which to move the floating point.

- `$2`: **move** _as int_:

  the number of positions to move the floating point:
  - positive value: move the floating point to the right
  - negative value: move the floating point to the left

- `${precision}` _as int_:

  (optional) The max precision to keep (number of digits after the dot).

  (defaults to 6)

Returns:

- `${REPLY}`: The new number (float).

Example usage:

```bash
math::moveFloatingPoint 1234567 -6 # 1.234567
math::moveFloatingPoint 1234567 -3 # 1234.567
math::moveFloatingPoint 1234567 3  # 1234567000
echo "${REPLY}"
```

> [!IMPORTANT]
> Documentation generated for the version 0.47.91 (2026-12-11).
