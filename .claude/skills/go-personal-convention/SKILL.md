---
name: go-personal-convention
description: Personal Go conventions. Use when writing or reviewing Go code.
---

# Go Personal Conventions

## Go Error Formatting/Wrapping

When returning errors in Go, use the following format:

```
fmt.Errorf("previous line or function call that caused the error: %w", err)

// Example:
testData, err := os.ReadFile("file_test.html")
if err != nil {
    return fmt.Errorf("error os.ReadFile: %w", err)
}
```

This ensures error wrapping with context about which operation caused the error.
Reading the log should be enough to know which line of code triggered the error.

## Function and Method Naming

**General rule for naming a function or method: start with a verb**,
so the call reads as an action.

A function or method that computes a `bool`, returned alone or with other values,
starts with `Check`. Examples:

- `MyStruct.CheckIsExpired(now) bool` computes whether it expired,
  and the caller may store the result in a field `MyStruct.IsExpired`.
- `CheckIsUniqueUnit(unit) (Civilization, bool)` returns whether the unit is unique,
  and if so, the civilization that owns it.

Exceptions to the general rule, following conventions of the Go standard library:

- A constructor may keep Go's `NewSomething` form.
- A plain getter of an unexported field may be the bare noun (`S.Name()`) that returns `s.name`,
  including a bool field (`S.IsActive()` returns `s.isActive`).

## Bool Naming

Prefix bool variables and fields with `Is` or `is`.

```
var IsActive  bool  // Exported field or variable
type Something struct {
    isDeleted bool  // Unexported field or variable
}
```

## Enum-like Fields

In Go, define a named `string` type with constants for
fields that hold a value from a fixed set.

In the database, store these fields as `TEXT` rather than a database enum type
(adding an enum value requires a schema migration, etc.).
Enforce valid values in application code only.

Constant names should not include the type prefix
unless there are duplicate names in the same package.

Prefer human-readable ALL_UPPERCASE string values instead of numeric codes.

```
package model

// MessageIntent is the classified intent of a customer message.
type MessageIntent string

// MessageIntent enum values.
const (
	Unknown  MessageIntent = ""
	Greeting MessageIntent = "GREETING"
	Purchase MessageIntent = "PURCHASE"
)
```

## SQL: Plain Queries, No ORM

Write each query in plain SQL, and **pass every value as a bound parameter**
(`$1` in Postgres, `?` in MySQL and SQLite, etc.).
**Never build a query, or any part of it, with Go string formatting or concatenation**:
that code is open to SQL injection, especially from client input in a request.
A value with a quote ends the SQL string, and the rest of the value runs as SQL.

The only exceptions are these two groups:

- A piece SQL cannot take as a bound parameter, chosen from an allowed list,
  never copied from the input: a column name for sorting, a sort direction.
- Constant SQL fragments only, with the values still bound:
  an optional filter `AND status = $3`, generated placeholders `IN ($1, $2, $3)`.
  When the input picks which pieces are added,
  every combination must still limit the rows to what the caller may see.

**Write a comment next to such code** explaining why a bound parameter is not used.
If the repository's CI requires a format for this comment, follow it;
otherwise a normal code comment is enough.
**Nothing else is an exception**, including values from an internal service
or from our own database: their text can hold a quote too.

Lay out the query following skill `sql-formatting`.

**Run queries through the standard `database/sql` package only**,
with the database driver behind it.
**Avoid ORMs, query builders, and helper layers over `database/sql`**
(struct scanning, named placeholders),
**even when the existing code around the change uses one**:
new and changed queries are plain SQL through `database/sql`.
If the codebase hands you a session or transaction object from such a library,
call its raw query methods with a plain SQL query instead of its builder methods.

Why:

- **Everyone can understand and maintain plain SQL**:
  any developer, data analyst or support engineer knows it,
  while a library's method chains must be learned first.
  The reader sees the exact query that runs,
  so it is easy to test in any SQL client and to tune its performance from the query plan.
- **The main reason to choose an ORM no longer holds**:
  it saved repeating boilerplate by hand (column lists, placeholders, row scanning),
  and AI now writes that boilerplate in seconds.

**Keep each query whole in the function that runs it**:
one function, one complete query that reads top to bottom.
Do not split a query into helper functions that return SQL fragments
(a filter from one package, a join from another):
the reader has to put the query together in their head,
and an injection hides in the helper, away from the query.
**Build fragments only when the query truly changes at run time**
(an optional filter, a sort column chosen by the caller),
and assemble them in the same function, next to the query.
When two queries share most of their text, prefer two whole queries over shared fragments.

## JSON Struct Tags

The default Go field name (PascalCase) is fine.
Only add json camelCase tags for external API contracts.

```
// Internal: no json tag needed
type Config struct {
    IsEnabled bool
}

// External API: json tags required
type APIResponse struct {
    IsEnabled bool `json:"isEnabled"`
}
```

## File Structure for Executables

In a one-off Go script (`package main`),
place adjustable config at the top so a reader can find and tweak it immediately,
then `func main()` so the business flow is visible just below,
and move internal state to the bottom where it doesn't push the interesting parts down.

Suggested top-to-bottom order:

1. Package and imports.
2. The script's config. Use a `const (...)` block, plus a `var (...)` block
   next to it for values Go can't declare as `const` (maps, slices, structs).
   Examples: API keys, target IDs, URLs, limits, sizes, feature flags,
   small lookup maps you might edit before a run.
   Open the block with a one-line header comment, e.g.
   "// Inputs (edit for each run):" or
   "// Adjustable knobs for X (edit before running):".
   Add an inline or preceding comment for any value whose meaning is non-obvious.
   Prefer `const`/`var` over the `flag` package: it's convenient to
   edit and re-run.
3. `func main()`: the business flow.
4. Helpers used by `main` in call order (pipeline funcs, setup/teardown).
5. Debug and profiling globals (e.g. `flag.String("cpuprofile", ...)`).
   Each global gets a doc comment explaining what it is and why.
6. Internal data globals: lookup tables, caches,
   and the helpers that mutate them.
   Each global gets a doc comment explaining what it is and why.
7. Type declarations (structs, named types).

Note: long-running services don't fit this layout. They load config from
environment variables instead of a `const` block.
