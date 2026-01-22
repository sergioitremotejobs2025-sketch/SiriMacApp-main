# TDD/CI Gates (Draft)

## Gates
- Tests must compile and run with 0 failures
- Test coverage threshold (initial: 60%, raise over time)
- No warnings in build output
- Enforce Red-Green-Refactor notes in PR description

## CI Steps (concept)
1) swift build
2) swift test --parallel
3) Coverage report (llvm-cov or xccov)
4) Lint (SwiftLint if available)

## Failing Conditions
- Any test failure
- Coverage below threshold
- Build warnings (treat as errors)

## Next
- Wire into CI provider (GitHub Actions) with a workflow
