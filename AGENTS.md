# Repository guidance

## Widget tests

- Test user-visible behavior and meaningful regressions, including persistence,
  validation, navigation, and accessibility where relevant.
- Avoid asserting exact copy, colors, icons, widget structure, or pixel spacing
  unless those details are the behavior being tested. Test visibility,
  non-overlap, and reachable controls rather than incidental dimensions.
- Prefer stable keys for controls that otherwise require matching changeable
  copy. Use fixture data, types, or semantics when they identify a target
  reliably; avoid adding keys without a clear need.
- Make setup explicit rather than depending on current UI defaults. Keep tests
  focused and preserve coverage of behavior when refactoring them.

## README changes

Always ask the developer for approval before editing a README. Explain the
proposed change and wait for their answer; do not edit it if they decline.
