# Until Reflection
Author: Bret Brown


Reflection is here!
But we need a while to wait for compiler and standard adoption to catch up.

## Code Generation as an alternative
- can implement some features already with this
- can still be attractive after reflection lands.
    - code gen from schemas
    - saving/restoring state that survives software upgrades
    - when build performance in client code is paramount.

### Why Codegen?
*Integrate with something other than c++ code*
- Avoids tedious updates whenever we need to add new properties
- Expose version metadata to c++ from build or packaging data (ie. exposing version of cmake used to configure - reflection can't do this)
- language bindings  generated from in-repo legacy language APIs
- BDD test harnesses generated from Gherkin (probably doable in c++ reflection but ugly)
- Add cpp2 support by using cppgront to generate c++
    - Language level development is what Bret clarified this as.

### Why reflection?
*Code is already the source of truth and you want wiring and flexibility*
- enum -> string
- quickly serializing and hashing any types for logging
- quickly converting structs into tuples or vice-versa

### Choose Neither?
* Independently evolving programs or processes need explicity long-lived contracts with supporting architecture*
- microservices that upgrade independently without coordinated deployment.
- Data persisted and read months/years later without structured evolution

# Commit Inputs, not Outputs
- keep templates, scripts, and schemas in VCS with your code
- consider the boilerplate code *still*

# Designing a Good Generator
- Dterministic: same inputs yield same outputs
- Idempotent: re-running causes no additional changes
- Transparent: either simple enough to not require logs, or explicit/verbose when it does work
- Knowable outputs: predictable files and locations

## Explicit Inputs
- teach the build system where generation inputs live
- Avoid hiding inputs behind opaque script or assumptions

## Integrate generated sources into build system
- Incremental builds
- static analysis
- IDE and editor tooling
- Testing and debugging workflows

## Configure-Time Generation
- Use `configure_file` for simple find/replace substitution.
- Use `file(GENERATE)` for support for generator expressions
- Use `executre_process` for arbitrary subprocess calls
- Examples
    - Injecting project metadata into source code
    - `mylibrary/config.hpp` style configuration headers
    - Other simple text.template expansion

## Build-Time Generation
- Use `add_custom_command(...)` for full build-graph integration. Options to consider:
    - Use `VERBATIM` to avoid legacy CMake escaping pitfalls
    - Use `CODEGEN` to register with the `codegen` build target
    - Use `DEPFILE` to track generated generated dependencies for incremental builds
        - Templates
        - DSL or config file inputs
        - Scripts and their transitive dependencies
- Track all inputs and outputs
- Examples
    - Protobuf interfaces [protobuf]

### Recommended: Use `target_sources` so outputs become normal target inputs
    - Use `FILE_SET HEADERS` for generated headers
    - Install and export those file sets as required

### Recommended: CMake Resrouce Discovery
### Recommended: Obvious Codegen
- Put generation actions build logs
- Annotate generated files with:
    - generation steps added
    - which tool or command generated them
    - optionally which inputs were used
- `message()` supports different logs levels
    - `--log-level=DEBUG` for example.
### Consider: Ship CMake Modules
- If your generator is reuseable, package it as a Cmake Module
- Share across projects without copying scripts/templates

# Demonstration: [github]

[github]: https://github.com/bretbrownjr/cgep
[protobuf]: https://protobuf.dev/
