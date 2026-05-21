@{
    # Script module or binary module file associated with this manifest.
    RootModule = 'JsonPathQuery.dll'

    # Version number of this module.
    ModuleVersion = '1.0.0.0'

    # Supported PowerShell Host Editions (Desktop = Windows PowerShell 5.1, Core = PowerShell 6+)
    CompatiblePSEditions = @('Desktop', 'Core')

    # ID used to uniquely identify this module
    GUID = 'bfb73ec7-8d2a-43d9-95e3-9799efce507b'

    # Author of this module
    Author = 'Calvindd2f'

    # Company or vendor of this module
    CompanyName = 'Calvindd2f'

    # Copyright statement for this module
    Copyright = '(c) 2026 Calvindd2f. All rights reserved.'

    # Description of the functionality provided by this module
    Description = 'A binary PowerShell module for fast, cross-platform JSONPath querying with full pipeline integration.'

    # Minimum version of the PowerShell engine required by this module
    PowerShellVersion = '5.1'

    # Cmdlets to export from this module
    CmdletsToExport = @('ConvertFrom-JsonPath')

    # Formats to export from this module
    FormatsToProcess = @()

    # Aliases to export from this module
    AliasesToExport = @()

    # Private data to pass to the module specified in RootModule
    PrivateData = @{
        PSData = @{
            Tags = @('json', 'jsonpath', 'query', 'convertfrom', 'pipeline')
        }
    }
}
