# Implementation Plan - PowerShell Binary Module for JSONPath Querying

Create a high-performance, cross-platform binary PowerShell module called `JsonPathQuery` targeting .NET Standard 2.0. This module will expose the `ConvertFrom-JsonPath` cmdlet, allowing developers to query both JSON strings and native PowerShell objects (e.g., `PSCustomObject`, `Hashtable`) using standard JSONPath expressions with seamless pipeline integration.

## Goal

Provide a robust and premium PowerShell experience for JSONPath querying, fully integrated with the pipeline, compatible with both Windows PowerShell 5.1 and PowerShell Core (7+).

## User Review Required

> [!NOTE]
> **PowerShell Compatibility**: We will target **.NET Standard 2.0** and use `PowerShellStandard.Library` (v5.1.1) for compilation. This enables the resulting binary (`JsonPathQuery.dll`) to run seamlessly on both **Windows PowerShell 5.1** and **PowerShell 7+** across Windows, macOS, and Linux without requiring separate compilation targets.
>
> **JSONPath Specification**: We will utilize `Newtonsoft.Json` (v13.0.3) for JSON parsing and JSONPath execution, supporting standard JSONPath features like recursive descent (`..`), filters (`[?(@.prop > 10)]`), wildcards, and array slicing.

## Proposed Changes

### JsonPathQuery Component

We will modify the project files to ensure compilation succeeds, is cross-platform compatible, and implements a feature-rich, high-performance C# cmdlet.

---

#### [MODIFY] [JsonPathQuery.csproj](file:///C:/Users/calvi/Source/JsonPathQuery/JsonPathQuery/JsonPathQuery.csproj)
- Replace `Microsoft.PowerShell.SDK` with `PowerShellStandard.Library` (v5.1.1) to resolve compilation errors and enable compatibility with Windows PowerShell 5.1.
- Set `PrivateAssets="All"` on the reference library so it is not copied to the output directory (the hosting PowerShell environment already provides it).
- Keep `CopyLocalLockFileAssemblies` set to `true` so `Newtonsoft.Json.dll` is bundled correctly.

#### [MODIFY] [ConvertFromJsonPathCommand.cs](file:///C:/Users/calvi/Source/JsonPathQuery/JsonPathQuery/ConvertFromJsonPathCommand.cs)
Implement a robust, premium `ConvertFrom-JsonPath` cmdlet with the following features:
1. **Pipeline & Input Handling**:
   - Resolve `PSObject` wrapper types correctly using `.BaseObject`.
   - Implement `ConvertObjectToJToken`: A highly robust, recursive converter that translates `PSCustomObject`, `Hashtable`, `IDictionary`, `IEnumerable`, and primitive types into `JToken` structures, allowing JSONPath to query native PowerShell objects seamlessly.
   - Smart String Handling:
     - Detect and parse JSON strings.
     - Support a `-Accumulate` switch to combine all piped text lines into a single JSON document before executing the query.
     - By default, process strings individually (for NDJSON / JSON-lines logs).
2. **Additional Features**:
   - **`-AsJson` Switch**: Emits matched tokens as raw JSON strings (using `Formatting.None` or `Formatting.Indented`) instead of converting them back to native PowerShell types.
   - **`-Path` Switch**: Emits the JSONPath *paths* of the matched tokens (e.g. `$.store.book[0]`) instead of their values.
   - **`-Indent` Switch**: When used with `-AsJson`, pretty-prints the output JSON.

#### [NEW] [JsonPathQuery.psd1](file:///C:/Users/calvi/Source/JsonPathQuery/JsonPathQuery/JsonPathQuery.psd1)
- Create a professional PowerShell Module Manifest containing metadata, versioning, compatible PowerShell versions, and exports.

#### [NEW] [test.ps1](file:///C:/Users/calvi/Source/JsonPathQuery/test.ps1)
- Create a test suite script to verify compatibility, pipeline behavior, and edge cases.

---

## Verification Plan

### Automated Tests
We will create a verification script `test.ps1` that covers:
1. Parsing raw JSON strings via pipeline.
2. Querying native `PSCustomObject` and `Hashtable` collections via pipeline.
3. NDJSON (JSON-lines) log stream querying.
4. Using the `-AsJson`, `-Path`, and `-Indent` switches.
5. Verifying error handling for invalid JSON and invalid JSONPath expressions.

We will run this test script in the active PowerShell session and output a clean status report.
