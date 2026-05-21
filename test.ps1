# test.ps1 - Test Suite for JsonPathQuery Binary PowerShell Module

$ErrorActionPreference = "Stop"

# Locate module path
$ModulePath = Join-Path $PSScriptRoot "JsonPathQuery\bin\Release\netstandard2.0\JsonPathQuery.psd1"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "   JsonPathQuery Module Test Suite" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Module Path: $ModulePath" -ForegroundColor DarkGray
Write-Host

# Import Module
Write-Host "Importing module..." -NoNewline
try {
    Import-Module $ModulePath -Force
    Write-Host " SUCCESS" -ForegroundColor Green
} catch {
    Write-Host " FAILED" -ForegroundColor Red
    Write-Error $_
}

$successCount = 0
$failCount = 0

function Assert-Equals {
    param (
        [string]$TestName,
        $Actual,
        $Expected
    )

    # Convert to string/compare safely
    $actualStr = ConvertTo-Json $Actual -Compress
    $expectedStr = ConvertTo-Json $Expected -Compress

    if ($actualStr -eq $expectedStr) {
        Write-Host "  [PASS] " -ForegroundColor Green -NoNewline
        Write-Host $TestName
        $script:successCount++
    } else {
        Write-Host "  [FAIL] " -ForegroundColor Red -NoNewline
        Write-Host "$TestName (Expected: $expectedStr, Got: $actualStr)" -ForegroundColor Red
        $script:failCount++
    }
}

function Run-Test {
    param (
        [string]$TestName,
        [scriptblock]$ScriptBlock,
        $Expected
    )

    try {
        $actual = & $ScriptBlock
        Assert-Equals $TestName $actual $Expected
    } catch {
        Write-Host "  [FAIL] " -ForegroundColor Red -NoNewline
        Write-Host "$TestName (Threw Exception: $_)" -ForegroundColor Red
        $script:failCount++
    }
}

# ----------------------------------------------------------------------
# Tests
# ----------------------------------------------------------------------

# Test 1: Simple JSON string query
Run-Test "Test 1: Simple JSON string querying via pipeline" {
    '{"name": "Alice", "age": 30}' | ConvertFrom-JsonPath -Expression '$.name'
} "Alice"

# Test 2: Wildcard and list queries
Run-Test "Test 2: Wildcard list querying" {
    '{"store": {"books": [{"title": "A"}, {"title": "B"}]}}' | ConvertFrom-JsonPath -Expression '$.store.books[*].title'
} @("A", "B")

# Test 3: Native PSCustomObject pipeline input
Run-Test "Test 3: PSCustomObject pipeline input" {
    [PSCustomObject]@{
        name = "Bob"
        skills = @("PowerShell", "C#")
    } | ConvertFrom-JsonPath -Expression '$.skills[*]'
} @("PowerShell", "C#")

# Test 4: Native Hashtable pipeline input
Run-Test "Test 4: Hashtable pipeline input" {
    @{
        user = @{
            profile = @{
                id = 1234
            }
        }
    } | ConvertFrom-JsonPath -Expression '$.user.profile.id'
} 1234

# Test 5: Circular reference handling
Run-Test "Test 5: Circular reference handling (should not stack overflow)" {
    $parent = [PSCustomObject]@{ name = "Parent" }
    $child = [PSCustomObject]@{ name = "Child"; parent = $parent }
    $parent | Add-Member -MemberType NoteProperty -Name "child" -Value $child
    
    # We query the child name. This path crosses the self-referential graph.
    # It must evaluate successfully and avoid stack overflow by converting visited objects to null.
    $parent | ConvertFrom-JsonPath -Expression '$.child.parent.name'
} $null

# Test 6: NDJSON / streaming JSON lines
Run-Test "Test 6: NDJSON (multiple separate JSON lines) streaming" {
    '{"val": 10}', '{"val": 20}', '{"val": 30}' | ConvertFrom-JsonPath -Expression '$.val'
} @(10, 20, 30)

# Test 7: Multiline JSON with -Accumulate switch
Run-Test "Test 7: Multiline JSON with -Accumulate" {
    # Simulates Get-Content sending lines of a single JSON document
    '{',
    '  "name": "David",',
    '  "role": "Lead"',
    '}' | ConvertFrom-JsonPath -Expression '$.name' -Accumulate
} "David"

# Test 8: -AsJson switch
Run-Test "Test 8: Output as raw JSON string using -AsJson" {
    '{"user": {"id": 1, "name": "Eve"}}' | ConvertFrom-JsonPath -Expression '$.user' -AsJson
} '{"id":1,"name":"Eve"}'

# Test 9: -Path switch (emits JSONPath paths)
Run-Test "Test 9: Output paths of matches using -Path" {
    '{"users": [{"id": 101}, {"id": 102}]}' | ConvertFrom-JsonPath -Expression '$.users[*].id' -Path
} @("users[0].id", "users[1].id")

# Test 10: -Indent switch
Run-Test "Test 10: Indented JSON output using -AsJson -Indent" {
    # Should contain newlines and indentation spaces
    $res = '{"a": 1}' | ConvertFrom-JsonPath -Expression '$' -AsJson -Indent
    $res.Contains("`n") -or $res.Contains("`r")
} $true

# Test 11: Error handling for invalid JSON
Write-Host "Testing invalid JSON error handling..." -ForegroundColor DarkGray
$invalidJsonError = $null
try {
    "invalid-json-string" | ConvertFrom-JsonPath -Expression '$.name' 2>$null
} catch {
    $invalidJsonError = $_
}
if ($invalidJsonError -eq $null) {
    # If it was caught by pipeline error steam instead of a terminating exception
    # (Since we write to error stream)
    $errs = "invalid-json-string" | ConvertFrom-JsonPath -Expression '$.name' -ErrorVariable ev 2>$null
    if ($ev.Count -gt 0) {
        Write-Host "  [PASS] Test 11: Invalid JSON logs non-terminating error successfully" -ForegroundColor Green
        $successCount++
    } else {
        Write-Host "  [FAIL] Test 11: Invalid JSON did not generate error" -ForegroundColor Red
        $failCount++
    }
} else {
    Write-Host "  [PASS] Test 11: Invalid JSON generated error successfully" -ForegroundColor Green
    $successCount++
}

# Test 12: Error handling for invalid JSONPath
Write-Host "Testing invalid JSONPath expression error handling..." -ForegroundColor DarkGray
try {
    '{"a": 1}' | ConvertFrom-JsonPath -Expression '$$$invalid[[[' 2>$null
    Write-Host "  [FAIL] Test 12: Invalid JSONPath did not throw exception" -ForegroundColor Red
    $failCount++
} catch {
    Write-Host "  [PASS] Test 12: Invalid JSONPath threw terminating exception successfully" -ForegroundColor Green
    $successCount++
}

# ----------------------------------------------------------------------
# Summary
# ----------------------------------------------------------------------
Write-Host
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "   TEST RUN SUMMARY" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Passed: $successCount" -ForegroundColor Green
if ($failCount -gt 0) {
    Write-Host "  Failed: $failCount" -ForegroundColor Red
    Write-Host "Some tests failed!" -ForegroundColor Red
    exit 1
} else {
    Write-Host "  All tests passed successfully!" -ForegroundColor Green
    Write-Host "  JsonPathQuery module is 100% healthy!" -ForegroundColor Green
    exit 0
}
