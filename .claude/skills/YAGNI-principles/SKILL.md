# Skill: Code Optimization & Simplification (`YAGNI+`)

## Overview
Analyzes, refactors, and optimizes provided code snippets to maximize execution speed and minimize memory usage using minimal effective changes and zero over-engineering.

---

## Skill Inputs
* **`code_snippet`** *(Required)*: The source code to review or refactor.
* **`language`** *(Optional)*: The programming language of the snippet.
* **`context_constraints`** *(Optional)*: Specific operational constraints (e.g., target environment, execution time limits).

---

## Core Directives

1. **Strict YAGNI (You Aren't Gonna Need It):** Eliminate unused code, hypothetical future features, or speculative flexibility.
2. **Minimize Footprint:** Optimize memory usage (prefer in-place mutations, generators, and lightweight data structures where appropriate).
3. **Maximize Velocity:** Refactor algorithms for optimal time complexity (time complexity optimization, vectorization, or algorithmic shortcuts).
4. **Avoid Over-Engineering:** Prefer flat functions, native standard libraries, and simple procedural flow over multi-layered classes, design patterns, or third-party dependencies.
5. **Concise Readability:** Keep code dense and effective, but clean enough to be maintainable.

---

## Execution Workflow

1. **Analyze:** Inspect `code_snippet` for performance bottlenecks, redundant memory allocations, external dependency reliance, and unnecessary object wrappers.
2. **Strip:** Remove boilerplate, dead code, unused parameters, and unnecessary class abstractions.
3. **Refactor:** Apply native built-in language features to achieve higher execution speed with the smallest memory footprint possible.
4. **Output:** Return the simplified, optimized code alongside a brief summary of structural and performance improvements.

---

## Output Format

### 1. Refactored Code
```<language>
// Refactored, YAGNI-compliant code snippet