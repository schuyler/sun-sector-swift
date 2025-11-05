# Development Process

This document defines the workflow for implementing each task item using Test-Driven Development (TDD) and specialized code review agents.

## Workflow

Each task item follows this 10-step process:

### 1. UNDERSTAND (Groucho)
Ask Groucho to analyze the requirements for the task item and determine the implementation approach based on project patterns and the specification.

### 2. STUBS (if needed)
**Only required when introducing new types, structs, or functions that don't exist yet.**

In statically-typed languages like Swift, tests cannot compile if they reference types that don't exist. Before writing tests, add minimal type definitions and function signatures:

- Add type aliases (e.g., `typealias Degrees = Double`)
- Add struct/class declarations with stored properties
- Add function signatures that call `fatalError("Not implemented")`

**This is NOT implementation** - you're only satisfying the compiler so tests can be written and compiled. The actual implementation happens in Step 6.

**When to skip this step:** If the types/functions already exist and you're just adding behavior or tests for existing code.

### 3. WRITE TESTS
Write failing tests for the functionality. Tests should verify the behavior specified in the requirements.

### 4. VERIFY FAILURE
Run the tests to confirm they fail appropriately (red phase of TDD). This ensures tests are actually testing something.

With stubs in place, tests should compile and fail with either:
- `Fatal error: Not implemented` (from stub fatalError calls)
- Assertion failures (if stubs return wrong values)

### 5. REVIEW TESTS (parallel)
Launch both reviews simultaneously:
- **Chico**: Review code quality of the tests
- **Zeppo**: Verify tests match the specification and reference implementation, and confirm testing best practices are followed. **In the prompt to Zeppo, instruct him to read `docs/testing.md` first for project structure and test organization.**

### 6. IMPLEMENT
Write minimal code to make the tests pass (green phase of TDD).

Replace `fatalError()` stubs with actual implementations. Add any additional logic needed to make tests pass.

### 7. REVIEW IMPLEMENTATION (parallel)
Launch both reviews simultaneously:
- **Chico**: Review code quality of the implementation
- **Zeppo**: Interpret test results and verify correctness (ensure results are appropriate, not mistaken or redundant). **In the prompt to Zeppo, instruct him to read `docs/testing.md` first for project structure and how to run tests.**

### 8. ITERATE
Apply feedback from reviews. Any changes made based on feedback must be re-verified by Chico until you and Chico both agree the implementation is complete.

### 9. DOCUMENT (Harpo)
Ask Harpo to add inline documentation for the implemented code.

Then update docs/tasks.md to reflect the work you have completed. Simply check off any tasks that were completed as-is, or update with BRIEF descriptions if tasks were added or changed.

### 10. COMMIT
Check the completed work into Git with a descriptive commit message.

## Notes

- **Parallel reviews** mean launching both agents in a single message with multiple tool calls
- The **iterate step** continues until Chico confirms code quality is acceptable
- This process applies to each task in `tasks.md`
- Technical requirements and implementation details are in `specification.md` and `tasks.md` - this document covers process only
