# 6. Plain immutable domain models instead of freezed

Date: 2026-11-27 · Status: accepted

## Context
The brief suggests `freezed` / `json_serializable` for models. The Phase 2 domain types (`Grinder`,
`GrinderScale`, `GrindReading`, `GrindSetting`, `Bean`, `WorkContext`) are small, have few fields and
hardly any JSON. Persistence goes through Drift rows, which the repositories map to domain types.

## Decision
Write the domain types as plain `@immutable` classes with `copyWith`, `==` and `hashCode` by hand. Use
`freezed` once a type needs unions or deep JSON (likely the filter recipe share format in Phase 6).

## Consequences
The domain layer has no codegen step and stays readable. The hand-written `==` and `copyWith` need care
when fields are added. The domain tests check equality.
