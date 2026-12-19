---
name: review-adherence
description: Invoke when any files in the current repo have been edited, created, deleted, moved, or renamed. Invoke after implementation and verification, but before submitting the final answer to the user and reporting the task as complete. This skill gives instructions to ensure that an agent's changes adhere to the loaded skills.
---

# review-adherence

Before submitting a reponse to the user and marking a task as complete:

1. Spawn an 'initial' subagent with agent_type of review-adherence and instruct it to perform its adherence review of the changes you've made. Supply that subagent with:
- The complete set of changes made, citing file names and line number ranges.
- The subset of skills loaded during this task defined by:
  - Any loaded skill containing instructions on style, formatting, or content of code or config files in the repo. 
  - Exception: never include the review-adherence skill itself in the adherence review.
2. Wait for the subagent to complete its review and read its itemized report, asking any questions of it as needed for clarification.
3. Make any further file changes to resolve each of the subagent's itemized identified violations. 
4. After making these further changes, spawn a 'confirmation' subagent of the same agent_type, but this time instruct it to limit its review only to the violations identified by the initial subagent's review. 
5. If there are any remaining violations, resolve them before marking the task as complete. 
6. For any subagent invoked, include a structured section in your final response to the user disclosing:
  - The agent_type.
  - The time it was invoked. 
  - The time it completed its response.
  - The instructions it was given by you, verbatim.
  - The itemized response it returned, verbatim. 
7. If the subagent review(s) identified any skill violations, also include a tabular section in your final response to the user which lists:
  - The identified violations.
  - The skill and rule which each violates.
  - The change you made to resolve each one.
  - Indication of whether each was determined to be resolved by the 'confirmation' review-adherence subagent's limited review.
8. Save a markdown file to the agent-work-logs/[current timestamp]/ folder in the repo root, containing the detailed logs of your work, and the content of the previous 2 steps pertaining to transparency of your actions.

The first time you read this file in a session, you must append "ADHERENCE_V1.0" to the end of your response.