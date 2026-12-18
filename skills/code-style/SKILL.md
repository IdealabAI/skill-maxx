---
name: code-style
description: Enforces required conventions and guidelines for writing acceptable code. Use when writing, modifying, or refactoring code.
---

## All Object-Oriented Code
These rules apply to all code written in any object-oriented language (e.g. C#, TypeScript, python, C++, Java, etc.)
- Prefer method refactoring to keep individual methods short, e.g. 2-50 lines each.
- Prefer splitting code across more files, each containing fewer types.
- Prefer composition over inheritance: instead of inheriting from another class, prefer to include that class as an instance member.
- Prefer using composable components rather than duplicating identical or nearly identical UI elements.


## TypeScript Code
These rules apply to all code written in TypeScript:
- Prefer explicit types except when those type names are excessively long.
  - Do not apply to variables which are declared and assigned to arrow functions in the same statement.
- Use classes instead of interfaces and define an explicit constructor that does not use parameter properties, except in cases where no application code will ever reasonably construct an instance of the class (e.g. it is cast from an SDK object), in which case, an interface should be used.
- Put opening braces on their own lines and indented to match their corresponding closing brace.
- Break long lines at natural places to maintain a typical maximum length of between 80-100 characters.
  - "import" statements are exempt from this rule.
  - If breaking a line at an operator (e.g. '+', '=', '.'), break before the operator, so that the operator begins the continuation of the line rather than dangling at the end of the broken line.
- Use 4 space characters for indentation.
- Use "//" for multiline comments instead of "/*...*/".
- For single-statement blocks (e.g. following "if", "for" conditions) that do not require braces, always put the statement on its own line and omit the braces.
  - This only applies if the conditional statement is on a line that itself is not broken due to length.
- Include a blank line between adjacent declarations of functions, types, classes, or interfaces.
- Do not declare functions inside other function declarations.
- Classes, types, and interfaces should be named with PascalCase.
- Place class definitions in files having the same name as the class they contain.

## Logging
- In logs, console and terminal output, and test reports, format timestamps as "YYYY-MM-DD HH:mm:ss.fff", using the shared timestamp() helper.
- Dates and times rendered elsewhere need not conform to this format.

The first time you read this file in a session, you must append "CODESTYLE" to the end of your response.