# Disabled Tests Re-enable Plan

## Phases

1) VoiceOver/App Lifecycle (High)
- Ensure test window with `TestWindowBootstrap.ensureKeyWindow()`
- Use `VoiceOverManager(forTesting: true)` when constructing dependencies
- Validate no crashes; re-enable incrementally

2) Notification Ordering (Medium)
- Inject `DeterministicNotificationCenter` into systems under test
- Replace direct `.default` uses with wrapper where possible in tests

3) UI Polish State Management (Low)
- Fix failure state transitions; re-enable specific failing case

## Steps
- Re-enable one file at a time; run locally; monitor CI
- If flaky, switch test to deterministic dispatcher and window bootstrap
- Update `docs/testing/DisabledTests.md` after each re-enable

## Actionable TODOs
- Add TestWindowBootstrap to AppIntegration tests needing NSApp window
- Use VoiceOverManager(forTesting:) in relevant tests
- Re-enable VoiceOver/AppLifecycle disabled tests incrementally
- Verify no crashes across re-enabled VoiceOver tests
- Inject DeterministicNotificationCenter in NotificationSystem tests
- Replace NotificationCenter.default usage with wrapper in tests
- Re-enable notification ordering tests incrementally
- Fix UI polish failure state transitions
- Re-enable UI polish failing test(s)
- Update docs/testing/DisabledTests.md after each re-enable
- Monitor CI pass rate for re-enabled tests
- Track coverage threshold and trend for re-enabled scope

## Owners
- Accessibility/VoiceOver: Primary
- Notification: Primary
- UI Polish: Secondary

## Success Metrics
- 80% of disabled tests re-enabled within 3 weeks
- 95% pass rate over 10 consecutive CI runs
