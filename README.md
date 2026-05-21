<a id="readme-top"></a>

<!-- PROJECT SHIELDS -->
[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![MIT License][license-shield]][license-url]
[![LinkedIn][linkedin-shield]][linkedin-url]
[![PowerShell Gallery][psgallery-shield]][psgallery-url]

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/calvindd2f/JsonPathQuery">
    <img src="https://app-support.com/public/img/plint.webp" alt="Logo" width="80" height="80">
  </a>

<h3 align="center">JsonPathQuery</h3>

  <p align="center">
    A high-performance, cross-platform binary PowerShell module for JSONPath querying with deep pipeline integration.
    <br />
    <a href="https://github.com/calvindd2f/JsonPathQuery/wiki"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://github.com/calvindd2f/JsonPathQuery/issues/new?assignees=&labels=bug&template=bug-report---.md&title=">Report Bug</a>
    ·
    <a href="https://github.com/calvindd2f/JsonPathQuery/issues/new?assignees=&labels=enhancement&template=feature-request---.md&title=">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#features">Features</a></li>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation">Installation</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->

## About The Project

`JsonPathQuery` is a high-performance, statically compiled C# binary module for PowerShell that introduces powerful, seamless JSONPath querying capabilities. Unlike standard JSON parsers that convert documents into bulky nested structures first, `JsonPathQuery` evaluates expressions at speed using robust stream and AST processing, supporting both JSON strings and native PowerShell objects (e.g. `[PSCustomObject]` and `[Hashtable]`) natively in the pipeline.

It is particularly useful for:

- Sifting through large newline-delimited JSON (NDJSON) files and structured log files.
- Filtering or query-extracting deeply nested configurations.
- Performing complex queries on active PowerShell runtime objects.
- High-throughput automated shell scripts and CI/CD pipelines.

### Features

`JsonPathQuery` integrates directly into your command-line workflow with a set of robust capabilities:

- **Deep Pipeline Integration**: Stream JSON strings or active PowerShell structures directly to the cmdlet. Output values are piped downstream as native, unrolled PowerShell types.
- **Smart NDJSON Handling**: Standard execution processes pipeline inputs individually, enabling extremely fast processing of real-time event streams and log files.
- **Multiline Document Accumulation**: Easily process multiline JSON files (e.g., from `Get-Content`) by combining pipeline lines into a single complete document using the `-Accumulate` switch.
- **Native PowerShell Object Queries**: Features `ConvertObjectToJToken`, a recursive converter that maps custom objects, nested hashtables, and lists directly to matching structures for querying.
- **Circular Reference Safety**: Built-in tracking of visited objects prevents stack overflow exceptions when serializing objects with self-referential parent/child loops.
- **Raw JSON Emission**: Use the `-AsJson` switch to output matched sub-elements as raw compressed JSON strings.
- **Pretty-Printing**: Use `-Indent` in conjunction with `-AsJson` to beautifully format the matching JSON results.
- **Location Path Discovery**: Use the `-Path` switch to output the precise JSONPath locations of matches (e.g. `store.book[0].title`) instead of their values.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Built With

- [PowerShell](https://learn.microsoft.com/en-us/powershell/)
- [.NET Standard 2.0](https://learn.microsoft.com/en-us/dotnet/standard/net-standard?tabs=net-standard-2-0)
- [Newtonsoft.Json](https://www.newtonsoft.com/json)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->

## Getting Started

### Prerequisites

No prerequisites or runtime installations are required. Because `JsonPathQuery` compiles against `.NET Standard 2.0` and references the PowerShell GAC, the single compiled module supports:

- **Windows PowerShell 5.1**
- **PowerShell Core 7+** (Windows, macOS, and Linux)

### Installation

#### Local Build & Import

Clone the repository and build the module locally:

```pwsh
# Navigate to project and build
cd .\JsonPathQuery
dotnet build -c Release

# Import the built module manifest
Import-Module .\bin\Release\netstandard2.0\JsonPathQuery.psd1 -Force
```

#### PowerShell Gallery Installation

Once published, you can install the module globally:

```pwsh
Install-Module -Name JsonPathQuery -Repository PSGallery -Scope CurrentUser
Import-Module JsonPathQuery
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- USAGE EXAMPLES -->

## Usage

`JsonPathQuery` makes it incredibly simple to query documents and structured objects. The primary cmdlet is `ConvertFrom-JsonPath`.

### 1. Basic JSON String Queries

Stream raw JSON strings and extract nested elements instantly:

```pwsh
'{"user": {"name": "Alice", "age": 30}}' | ConvertFrom-JsonPath -Expression '$.user.name'
# Output:
# Alice
```

### 2. Wildcards & List Iteration

Query array slices or iterate over nested arrays:

```pwsh
'{"store": {"books": [{"title": "1984"}, {"title": "Brave New World"}]}}' | 
    ConvertFrom-JsonPath -Expression '$.store.books[*].title'
# Output:
# 1984
# Brave New World
```

### 3. Native Object Pipeline Querying

Query active, runtime PowerShell objects (`[PSCustomObject]`, `[Hashtable]`, or complex types) directly:

```pwsh
[PSCustomObject]@{
    users = @(
        @{ name = "Bob";   active = $true }
        @{ name = "Carol"; active = $false }
    )
} | ConvertFrom-JsonPath -Expression '$.users[?(@.active == true)].name'
# Output:
# Bob
```

### 4. JSONPath Location Mapping

Discover the paths where properties are defined within a structure using the `-Path` switch:

```pwsh
'{"users": [{"id": 101}, {"id": 102}]}' | ConvertFrom-JsonPath -Expression '$.users[*].id' -Path
# Output:
# users[0].id
# users[1].id
```

### 5. Filter & Output as Sub-JSON

Output filtered sub-trees as raw JSON (compressed or indented):

```pwsh
'{"items": [{"id": 1, "data": "A"}, {"id": 2, "data": "B"}]}' | 
    ConvertFrom-JsonPath -Expression '$.items[?(@.id == 2)]' -AsJson -Indent
# Output:
# {
#   "id": 2,
#   "data": "B"
# }
```

### 6. Streaming NDJSON vs. Multiline File Accumulation

Standard execution processes JSON lines (logs) on the fly:

```pwsh
# Processes and queries each line individually without loading the whole file into memory:
Get-Content .\app-logs.jsonl | ConvertFrom-JsonPath -Expression '$.message'
```

If the JSON document spans multiple lines, use the `-Accumulate` switch to stitch them back together before evaluating the expression:

```pwsh
# Accumulates lines of a single document and queries the full structure:
Get-Content .\multiline-doc.json | ConvertFrom-JsonPath -Expression '$.nested.value' -Accumulate
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- ROADMAP -->

## Roadmap

- [x] High-performance JSONPath query processing via native C# assembly.
- [x] Full cross-platform support (Windows PowerShell 5.1 & PowerShell 7+).
- [x] Deep pipeline support for both input and output.
- [x] Support for native objects (`[PSCustomObject]`, `[Hashtable]`).
- [x] Circular reference safety checks to avoid stack overflows.
- [x] Advanced output formats (`-AsJson`, `-Indent`, `-Path`).
- [x] Line-by-line NDJSON streaming and multiline `-Accumulate` switch.
- [ ] Schema validation capabilities.
- [ ] In-place auto-fixing of values in targeted fields.

See the [open issues](https://github.com/calvindd2f/JsonPathQuery/issues) for a full list of proposed features (and known issues).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->

## Contributing

Contributions are what make the open source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Top contributors

<a href="https://github.com/calvindd2f/JsonPathQuery/graphs/contributors">
<img src="https://contrib.rocks/image?repo=calvindd2f/JsonPathQuery" alt="contrib.rocks image" />
</a>

<!-- LICENSE -->

## License

Distributed under the MIT License. See `LICENSE.txt` for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->

## Contact

Project Maintainer: [@Calvindd2f](https://twitter.com/Dreadytofat) - <calvin@app-support.com>

Project Link: [https://github.com/calvindd2f/JsonPathQuery](https://github.com/calvindd2f/JsonPathQuery)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- ACKNOWLEDGMENTS -->

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
[contributors-shield]: https://img.shields.io/github/contributors/calvindd2f/JsonPathQuery.svg?style=for-the-badge
[contributors-url]: https://github.com/calvindd2f/JsonPathQuery/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/calvindd2f/JsonPathQuery.svg?style=for-the-badge
[forks-url]: https://github.com/calvindd2f/JsonPathQuery/network/members
[stars-shield]: https://img.shields.io/github/stars/calvindd2f/JsonPathQuery.svg?style=for-the-badge
[stars-url]: https://github.com/calvindd2f/JsonPathQuery/stargazers
[issues-shield]: https://img.shields.io/github/issues/calvindd2f/JsonPathQuery.svg?style=for-the-badge
[issues-url]: https://github.com/calvindd2f/JsonPathQuery/issues
[license-shield]: https://img.shields.io/github/license/calvindd2f/JsonPathQuery.svg?style=for-the-badge
[license-url]: https://github.com/calvindd2f/JsonPathQuery/blob/master/LICENSE.txt
[linkedin-shield]: https://img.shields.io/badge/-LinkedIn-black.svg?style=for-the-badge&logo=linkedin&colorB=555
[linkedin-url]: https://linkedin.com/in/linkedin_username
[psgallery-shield]: https://img.shields.io/powershellgallery/v/JsonPathQuery.svg?style=for-the-badge&logo=powershell&label=PowerShell%20Gallery
[psgallery-url]: https://www.powershellgallery.com/packages/JsonPathQuery
