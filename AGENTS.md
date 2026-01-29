# Agent Guide for Pulsar

Pulsar is a Gleam-based static site generator that serves markdown articles via HTTP. This guide documents essential information for agents working in this repository.

## Project Overview

**Type**: Gleam web application  
**Purpose**: Generate and serve pages based on markdown files in a directory  
**Target**: Articles served via routes like `/articles/{slug}` (slug = markdown filename)  
**Framework**: Wisp (web framework), Mist (HTTP server)

## Project Status

See `PLAN.md` for incomplete tasks. Key features still in progress:
- Markdown file processing and page generation
- Web server serving pages based on slug
- Stretch goal: RSS feed support

## Essential Commands

All commands use the Gleam CLI. Run from repository root.

| Command | Purpose |
|---------|---------|
| `gleam run` | Start the development server (listens on port 8080) |
| `gleam test` | Run all tests in `test/` directory |
| `gleam format --check src test` | Check code formatting without modifying |
| `gleam format src test` | Auto-format code files |
| `gleam deps download` | Download dependencies |
| `gleam build` | Compile the project |

## Code Organization

```
src/
  pulsar.gleam        # Main entry point, HTTP server setup, route handling

test/
  pulsar_test.gleam   # Test suite (uses gleeunit framework)

articles/
  lorem.md            # Sample markdown article
```

## Gleam Language Essentials

- **File imports**: `import module_name` or `import module_name.{function_a, function_b}`
- **Type annotations**: `pub fn name(param: Type) -> ReturnType`
- **Pattern matching**: Case expressions with `case value { pattern -> result }`
- **Comments**: Single line only: `// comment`
- **String concatenation**: `"part1" <> "part2"` (not `+`)
- **Assertions**: `let assert Ok(value) = result` to extract from Result types
- **No null**: Uses Option and Result types for error handling

## Dependencies

Located in `gleam.toml`. Key dependencies:

| Package | Version | Purpose |
|---------|---------|---------|
| `wisp` | >= 2.2.0 < 3.0.0 | Web framework for handling HTTP requests/responses |
| `mist` | >= 5.0.4 < 6.0.0 | HTTP server runtime |
| `gleam_http` | >= 4.3.0 < 5.0.0 | HTTP types and utilities |
| `gleam_erlang` | >= 1.3.0 < 2.0.0 | Erlang interop (for `process.sleep_forever()`) |
| `gleam_stdlib` | >= 0.44.0 < 2.0.0 | Standard library |
| `gleeunit` | >= 1.0.0 < 2.0.0 | Unit testing framework (dev only) |

## HTTP Routing

Located in `src/pulsar.gleam`:

```gleam
// Current router in handle_request()
case wisp.path_segments(req) {
  ["articles", slug] -> article(slug)
  _ -> wisp.not_found()
}
```

- `wisp.path_segments(req)` returns path as list of strings
- All unmatched routes return 404 via `wisp.not_found()`
- The `article()` function is a stub - needs implementation

## Testing Patterns

- Test file: `test/pulsar_test.gleam`
- Test runner: `gleeunit` (automatically discovers functions ending in `_test`)
- Assertion syntax: `assert expected == actual`
- Run with: `gleam test`

## Code Style & Conventions

Observed from existing code:

- **Indentation**: 2 spaces (enforced by `gleam format`)
- **Type annotations**: Required on public functions (`pub fn`)
- **Import style**: Grouped, specific imports preferred over wildcards
- **Naming**: snake_case for functions and variables, PascalCase for types
- **Return type**: Always explicit in function signatures
- **Error handling**: Uses Result type (Ok/Error) and Option (Some/None)
- **Response building**: Use `wisp.ok()`, `wisp.not_found()`, etc. for HTTP responses

## Development Workflow

1. **Start server**: `gleam run` - runs main() which starts HTTP listener on port 8080
2. **Make changes**: Edit Gleam files in `src/`
3. **Test locally**: `gleam test` for unit tests, manually test HTTP routes
4. **Check formatting**: `gleam format --check src test`
5. **Format if needed**: `gleam format src test`
6. **CI runs on**: Push to master/main or PR - runs tests and format check (see `.github/workflows/test.yml`)

## Key Files to Know

| File | Purpose | Notes |
|------|---------|-------|
| `src/pulsar.gleam` | Main application logic | HTTP server setup, routing, handlers |
| `gleam.toml` | Project config | Dependencies, version, metadata |
| `manifest.toml` | Locked dependencies | Auto-generated, don't edit manually |
| `.github/workflows/test.yml` | CI pipeline | Uses Gleam 1.14.0, OTP 28, runs format check |
| `PLAN.md` | Feature checklist | Incomplete implementation goals |
| `articles/lorem.md` | Sample article | For testing file loading |

## Important Gotchas

1. **Port binding**: Server binds to port 8080. If in use, modify `mist.port(8080)` in main()
2. **Markdown file loading**: Currently no file I/O implemented - `article()` is a stub that returns empty response
3. **Error handling in startup**: Uses `let assert Ok(_)` - startup will panic if port binding fails (by design for this stage)
4. **Wisp handler signature**: `wisp_mist.handler(handle_request, "secret_key")` - the secret_key string is required by Wisp
5. **Path matching is exact**: `["articles", slug]` only matches 2-segment paths like `/articles/foo`, not `/articles/foo/bar`
6. **Gleam is immutable**: No mutation - use new bindings instead of modifying variables
7. **Format check in CI**: Must pass `gleam format --check` or CI fails - run locally before pushing

## Next Steps for Development

Per PLAN.md:

1. Implement file loading from `articles/` directory
2. Parse markdown files and extract content
3. Implement `article()` to load and return article HTML
4. Add slug validation and 404 handling for missing articles
5. (Stretch) Add RSS feed generation

## Common Patterns in This Codebase

- **Request handling**: Use `wisp.path_segments(req)` to extract URL path as list
- **Response building**: Chain Mist/Wisp functions, e.g., `wisp.ok() |> wisp.set_body(...)`
- **Error handling**: Pattern match on Result types with case expressions
- **Logging**: Use `wisp.configure_logger()` in main for automatic request logging

## Erlang/OTP Runtime Notes

- Project compiles to Erlang and runs on OTP (Erlang virtual machine)
- `gleam_erlang.process.sleep_forever()` keeps the scheduler running indefinitely
- HTTP operations are non-blocking thanks to Erlang's async model
- Wisp/Mist handle concurrency automatically via Erlang lightweight processes

## Testing with Articles

The `articles/` directory contains `lorem.md` for testing. When implementing file loading:
- Read files from `articles/` directory
- Extract slug from filename (without `.md` extension)
- Map URLs to file paths, e.g., `/articles/lorem` → `articles/lorem.md`
- Return 404 for missing articles
