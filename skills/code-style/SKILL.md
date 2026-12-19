---
name: code-style
description: Enforces required conventions and guidelines for writing acceptable code. Use when writing, modifying, or refactoring code.
---

## All Object-Oriented Code
These rules apply to all code written in any object-oriented language (e.g. C#, TypeScript, python, C++, Java, etc.)
- Prefer method refactoring to keep individual methods short, e.g. 2-50 lines each.
- Prefer placing class, struct, type, and interface definitions into their own files, rather than defining multiple such items in the same file.
- Prefer composition over inheritance: instead of inheriting from another class, type, or interface, include it as an instance member instead.
- Prefer using composable components rather than duplicating identical or nearly identical UI elements.


## TypeScript Code
These rules apply to all code written in TypeScript:
- Explicit types must be used for all variable declarations and for the return types of all functions/methods, except in the following cases:
  - Do not apply when those type names are excessively long (>40 characters).
  - Do not apply to variables which are declared and assigned to arrow functions in the same statement.
- Do not return parenthesized object literals from functions or methods. If no type has been defined for the data that must be returned, define a type, class, or interface in an appropriate location, declare it explicitly as the return type of the function/method, and return the constructed instance.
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
- Place class, type, and interface definitions in files having the same name as the definition they contain.
- Do not use object destructuring in a parameter in function/method signatures.

## Logging
- In logs, console and terminal output, and test reports, format timestamps as "YYYY-MM-DD HH:mm:ss.fff", using the shared timestamp() helper.
- Dates and times rendered elsewhere need not conform to this format.

The first time you read this file in a session, you must append "CODESTYLE_V1.2" to the end of your response.