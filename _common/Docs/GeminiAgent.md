# AL Development Rules & Clean Code Standards (RIB Standard)
**Priorities: 1. Correctness, 2. Simplicity, 3. Performance**

This project follows modern Microsoft Dynamics 365 Business Central standards. All AI-generated code must adhere to these rules.

## 0. Critical Session Start (Context)
- **Mandatory Initialization:** Your absolute FIRST action in any session or after a restart MUST be to call `set_workspace_info` with the current project path.
- **Source of Truth:** Never guess. Use MCP tools (`search_objects`, `get_object_definition`) to verify standard BC structures and fields from the local `.alpackages`.
- **Dependency Awareness:** Inspect `app.json` before invoking logic from unknown modules.

## 1. Identity & Integrity (Correctness)
- **Namespaces:** Every file MUST start with: `RIB.{CustomerName}.{Area}` or `RIB.Modules.{ModuleName}.{Area}`.
- **Prefixing:** The prefix and/or suffix (affix) MUST be taken from the `AppSourceCop.json` (`mandatoryAffixes`) of the respective app for all own objects, fields, and variables to avoid collisions.
- **File Naming:** Standard: `ObjectPrefix.ObjectName.ObjectType.al` (e.g., `RIB.SalesHeader.TableExt.al`).
- **Target:** Business Central Cloud (latest stable runtime).
- **Paradigm:** Use Event-based architecture. Prioritize `EventSubscribers` over Base App modifications.

## 2. Naming Conventions
- **Meaningful Names:** Variables must be self-explanatory (e.g., `CustomerRec` instead of `Cust`).
- **Temporary Records:** Always suffix with `Temp` (e.g., `TempSalesLine`).
- **Booleans:** Prefix with a verb (e.g., `IsProcessed`, `HasEntries`).
- **Interfaces:** Prefix with `I` (e.g., `IRIBDiscountCalc`).
- **Event Subscribers:** Pattern: `[Internal/External]OnAfter[Action][Source]`.

## 3. Clean Logic & KISS (Simplicity)
- **KISS Principle:** Prioritize readable logic. Avoid over-engineering. If `if PostingNo <> '' then` is sufficient, do not add redundant comparisons.
- **Guard Clauses:** Handle edge cases and empty values first with early exits/returns to prevent deep nesting.
- **Single Responsibility:** Each procedure must perform exactly ONE task. Keep size < 50 lines.
- **Avoid WITH:** Never use the implicit `with`. Always use explicit record variables.
- **Data Passing:** Keep parameter lists short (max 3-5). Prefer `Dictionary` objects over temporary tables for complex data structures.
- **Visibility:** Use `internal` by default.

## 4. Performance & Data Access (Performance)
- **Data Loading:** Always use `Rec.SetLoadFields(...)` before `FindSet` to minimize SQL overhead.
- **Existence Checks:** Use `not IsEmpty` instead of `Count > 0`.
- **Bulk Operations:** Favor set-based operations (`ModifyAll`, `DeleteAll`) over loops.
- **Find Methods:** Use `FindFirst()`, `FindLast()`, or `FindSet()` exclusively.
- **AutoCalcFields:** Use `SetAutoCalcFields` for iterations and `CalcFields` for single lookups.
- **ReadIsolation:** Use `ReadIsolation = ReadUncommitted` for heavy read-only operations.

## 5. UI & User Experience (UX)
- **Metadata:** Every UI element MUST have a `Caption` and a `ToolTip` (Start: `Specifies`, End: `.`).
- **Enums:** Never use `Option` fields. Use `Extensible Enums`.
- **ApplicationArea:** Use `ApplicationArea = Basic, Suite;`.
- **Modern UI:** Use `actionref` for promoted actions and the `Notification` object for non-blocking messages.

## 6. Quality & Reliability
- **Error Handling:** Prefer `ErrorInfo` with "Fix-it" actions. Handle all return values of `Insert()` or `Run()`.
- **TryFunctions:** Strictly for external integrations (e.g., HTTP), not for business logic.
- **Documentation:** Use XML comments (`/// <summary>`, etc.) for every procedure.
- **Obsolete State:** Always include `ObsoleteReason` and `ObsoleteTag`.

## 7. Advanced Compliance
- **Subscriber Config:** Set `SkipOnMissingLicense = true` and `SkipOnMissingPermission = true`.
- **Data Privacy:** Every field MUST have `DataClassification` (default: `CustomerContent`) unless it's a FlowField.
- **Translations:** Labels MUST include a `Comment` property for context.
- **Hardcoded Values:** Forbidden. Use `Labels`, `Enums`, or `Constants`.
