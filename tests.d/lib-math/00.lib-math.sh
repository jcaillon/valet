#!/usr/bin/env bash

# shellcheck source=../../libraries.d/lib-math
source math

function main() {
  test_math::moveFloatingPoint
}

function test_math::moveFloatingPoint() {
  test::title "✅ Testing math::moveFloatingPoint function"

  test::func math::moveFloatingPoint 1234 1      # 12340
  test::func math::moveFloatingPoint 0.0001234 4 # 1.234
  test::func math::moveFloatingPoint 1234 -2     # 12.34

  test_assertMoveFloatingPointResult 1234 1 12340
  test_assertMoveFloatingPointResult 1234 5 123400000
  test_assertMoveFloatingPointResult 12.34 0 12.34
  test_assertMoveFloatingPointResult 12.34 1 123.4
  test_assertMoveFloatingPointResult 12.34 2 1234
  test_assertMoveFloatingPointResult 12.34 3 12340
  test_assertMoveFloatingPointResult 0.0001234 4 1.234
  test_assertMoveFloatingPointResult 0.0001234 2 0.01234

  test_assertMoveFloatingPointResult 1234 -1 123.4
  test_assertMoveFloatingPointResult 1234 -5 0.01234
  test_assertMoveFloatingPointResult 12.34 0 12.34
  test_assertMoveFloatingPointResult 12.34 -1 1.234
  test_assertMoveFloatingPointResult 12.34 -2 0.1234
  test_assertMoveFloatingPointResult 12.34 -3 0.01234
  test_assertMoveFloatingPointResult 0.0001234 -4 0.00000001234
  test_assertMoveFloatingPointResult 0.0001234 -2 0.000001234

  test_assertMoveFloatingPointResult 12345.67891 2 1234567.891
  test_assertMoveFloatingPointResult 12345.67891 -2 123.4567891
  test_assertMoveFloatingPointResult 12345.67891 10 123456789100000
  test_assertMoveFloatingPointResult 12345.67891 -10 0.000001234567891

  test_assertMoveFloatingPointResult 00012345.678910000 2 1234567.891
  test_assertMoveFloatingPointResult 0001000.00002000 2 100000.002
  test_assertMoveFloatingPointResult 0001000.00002000 3 1000000.02
  test_assertMoveFloatingPointResult 0001000.00002000 4 10000000.2
  test_assertMoveFloatingPointResult 0001000.00002000 5 100000002
  test_assertMoveFloatingPointResult 0001000.00002000 6 1000000020
  test_assertMoveFloatingPointResult 0001000.00002000 -2 10.0000002
  test_assertMoveFloatingPointResult 0001000.00002000 -3 1.00000002
  test_assertMoveFloatingPointResult 0001000.00002000 -4 0.100000002
  test_assertMoveFloatingPointResult 0001000.00002000 -5 0.0100000002

  test_assertMoveFloatingPointResult 1 2 100
  test_assertMoveFloatingPointResult 1 -2 0.01

  # test precision
  test_assertMoveFloatingPointResult 1.23456789 0 1.234 precision=3
  test_assertMoveFloatingPointResult 1.23456789 1 12 precision=0
  test_assertMoveFloatingPointResult 12 2 1200 precision=0
  test_assertMoveFloatingPointResult 0.12 4 1200 precision=0
  test_assertMoveFloatingPointResult 1.23456789 2 123.456 precision=3
  test_assertMoveFloatingPointResult 1234 -5 0.012 precision=3
  test_assertMoveFloatingPointResult 1234 -8 0.00 precision=2
}

function test_assertMoveFloatingPointResult() {
  math::moveFloatingPoint "${1}" "${2}" ${4:-}
  assert::equals "${REPLY}" "${3}"
}

main
