---
name: nospaghetti
description: >
  Encapsulation guide for source code logic and documentation. Always enabled.
---

# No spaghetti code!

Disentangle system components, encapsulate logic, avoid documentation repetition and synchronization issues.

## Background: project structure

- Project logic is a directed acyclic graph going from higher to lower abstraction layers.

- Abstraction layers are introduced implicitly by
    - location: directories, files
    - file types, e.g., header and implementation files
    - API, e.g., class declarations
    - chapters and sections in documentation
    - by any subject/object relation

## Rules

Apply to documentation and code alike.

When editing rewrite or remove noncopliant code and documentation.

Exceptions:
- 3rd party data, files, documentation, etc.

### No insight to higher levels

An abstraction layer has no knowledge of its relations with the higher level.

Examples:
- Package/file never describes its own deployment, i.e., how and when it is
  deployed.
- Class is not aware of the other classes that call it.
- A file should generally not refer to files higher in directory tree and their
  contents.

Red flags: any sentences where entity is a passive object that is "deployed",
"copied", "called", etc.

### Lower levels are black boxes

An abstraction level has no insight into implementation details of the lower
levels and should treat them as black boxes. API is the contract.

Examples:
- Deployment system should not make any assumptions on behavior of a package.
- Calling class should not rely on a particular implementation of a class it uses.

### Document at the spot

Documentation pertaining a specific abstraction level should stay at that level and do not leak up or down.

Examples:
- Class implementation has to be documented in the class.
- Helm chart template parameters have to be documented in the template file.

### Refer, not copy

Higher level documentation may refer to lower level documentation, but not the opposite.
Documentation should never be copied in multiple locations.

Examples:
- "Refer to class A documentation for more details."

### Robust references

Never refer by file line numbers. Use logical identifiers, e.g., file or class name.

### Temporal isolation

No comparison between the new and old logic, no historical cross references.
Allowed only in dedicated files, e.g., changelog.

Red flags: "this used to do", "now live in", "no longer"

### No counters

Do not use explicit entity counters.

Examples:

- Bad: "5 packages depend on"
- Bad: "Three of the five read"
- Good: "some/most/all packages depend on"

### No explicit versions

Do not specify explicit versions of packages, containers, etc

Examples:

- Bad: "Grafana 13.3.1 has no"
- Good: "Grafana has no"
- Exception: "the project can only be deployed with k8s >= 1.34"

### Replace by default

When implementing a new method of doing something assume that it should replace
the old one unless the opposite is requested by the user. Ask user when in doubt.

Examples:

- "Use API proxy instead of accessing a service directly" -> means that only
  the API proxy must be supported, nothing else.
- "Add a new method of loading configuration parameters" -> keep the old one,
  add new one.

Red flags: "fallback" behaviors.
