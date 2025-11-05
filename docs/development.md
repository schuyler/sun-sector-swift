# Development Process

This document defines the workflow for implementing each task item using Test-Driven Development (TDD) and specialized code review agents.

## Workflow

Each task item follows this 9-step process:

### 1. UNDERSTAND (Groucho)
Ask Groucho to analyze the requirements for the task item and determine the implementation approach based on project patterns and the specification.

### 2. WRITE TESTS
Write failing tests for the functionality. Tests should verify the behavior specified in the requirements.

### 3. VERIFY FAILURE
Run the tests to confirm they fail appropriately (red phase of TDD). This ensures tests are actually testing something.

### 4. REVIEW TESTS (parallel)
Launch both reviews simultaneously:
- **Chico**: Review code quality of the tests
- **Zeppo**: Verify tests match the specification and reference implementation, and confirm testing best practices are followed

### 5. IMPLEMENT
Write minimal code to make the tests pass (green phase of TDD).

### 6. REVIEW IMPLEMENTATION (parallel)
Launch both reviews simultaneously:
- **Chico**: Review code quality of the implementation
- **Zeppo**: Interpret test results and verify correctness (ensure results are appropriate, not mistaken or redundant)

### 7. ITERATE
Apply feedback from reviews. Any changes made based on feedback must be re-verified by Chico until you and Chico both agree the implementation is complete.

### 8. DOCUMENT (Harpo)
Ask Harpo to add inline documentation for the implemented code.

Then update docs/tasks.md to reflect the work you have completed. Simply check off any tasks that were completed as-is, or update with BRIEF descriptions if tasks were added or changed.

### 9. COMMIT
Check the completed work into Git with a descriptive commit message.

## Notes

- **Parallel reviews** mean launching both agents in a single message with multiple tool calls
- The **iterate step** continues until Chico confirms code quality is acceptable
- This process applies to each task in `tasks.md`
- Technical requirements and implementation details are in `specification.md` and `tasks.md` - this document covers process only
