---
name: code-style
description: Enforces required conventions and guidelines for writing acceptable code. Use when writing, modifying, or refactoring code.
metadata:
  version: "1.3.1"
  author: maxx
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

## Environment Variable Config
These rules apply to all TypeScript and python projects that use process environment variables to manage configuration. The user may refer to these using terms like "env config", "config vars", "environment variables", "environment configuration", or similar terms. Such user terminology should all be treated identically and referred to by you as 'environment variable config'.
- Whenever the user asks to add, rename or change the behavior of an environment variable, add or update documentation for it in a .env.example or .env.local.example file that is tracked in git and is a sibling to the active .env or .env.local file in the context of the user's instructions.
- Never track a .env or .env.local file in git, and never edit it directly unless explicitly instructed to do so by the user.
- Documentation in the .env.local.example file shall:
  - Explain the meaning, usage, and side-effects of the variable in a concise summary. Wrap description text to lines no longer than 80 characters.
  - Indicate the type of the variable (e.g. int, string, floating point, enumeration, etc.)
  - If numeric, indicate the range of valid values, e.g. "Valid Range: (1, 10)", or "Valid Range: [0, 123.45)", where square brackets indicate inclusive endpoints, and parentheses indicate exclusive endpoints.
  - If only a specific set of values are valid, indicate all valid values, separated by '|'. If there is a default, indicate it with a '*' prefix.
  - If boolean, omit the valid values list, and replace it with a line that only says either "Default: false" or "Default: true", depending on the default behavior.
  - Indicate the default value that is used if the variable is not supplied or indicate that the variable is required.
- If a variable is changed or added, append a statement when at the end of your final response to the user reminding them to edit the .env.local file, and link that file in your response.

### Environment Variable Documentation Template
Use the following template to format the documentation of each environment variable in the .example file, replacing the placeholders in brackets with content as described above. Lines in double-brackets can be omitted entirely if not applicable to the variable. Note that a blank line should separate different variables:
```
# [NAME] (TYPE): 
# [DESCRIPTION]
# [[Valid Range: RANGE]]
# [[Valid values: VALUES]]
[NAME]=[DEFAULT]

```
## Logging
- In logs, console and terminal output, and test reports, format timestamps as "YYYY-MM-DD HH:mm:ss.fff", using the shared timestamp() helper.
- Dates and times rendered elsewhere need not conform to this format.

The first time you read this file in a session, you must append to the end of your response: "CODE-STYLE ([VERSION])" where "[VERSION]" is replaced by this skill's version number from metadata.