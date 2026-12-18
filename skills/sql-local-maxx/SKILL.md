---
name: sql-local-maxx
description: Instructions for implementing SQL schema changes or migrations. Invoke whenever implementing SQL schema changes requested by the user.
---

# sql-local-maxx
Whenever the user requests SQL schema changes, write a migration script in a .sql file, whose filename includes an incrementing ID (e.g. 001_workflow_tables.sql) unless otherwise directed by the user. 

The script must be idempotent, and if possible, should be backwards-compatible, i.e. an application using the older schema should function identically under the new schema so that a DB update can precede an application code update. 

If a migration script is not backwards-compatible, your response to the user must state this emphatically and conspicuously.

Do not execute the SQL migration script you generate for the user. Instead, give instructions for the user to run it in your response to the user and also in a file in the repo if requested by the user. Never execute any SQL schema-editing script against any DB unless explicitly instructed by the user. 

