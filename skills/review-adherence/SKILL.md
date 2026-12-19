---
name: review-adherence
description: Invoke when any files in the current repo have been edited, created, deleted, moved, or renamed. Invoke after implementation and verification, but before submitting the final answer to the user and reporting the task as complete. This skill gives instructions to ensure that an agent's changes adhere to the loaded skills.
---

# review-adherence

Before submitting a reponse to the user and marking a task as complete, spawn a subagent with agent_type of review-adherence, and supply it with the complete set of changes made and relevant skills loaded which includes any loaded skill containing instructions pertaining to edited, created, deleted, renamed, or moved files in the repo. Wait for the subagent to complete its review and then make further file changes to resolve each of the subagent's itemized violations. After making these further changes, repeat this step by spawning a new subagent of the same type, but instructing this new subagent to limit its review only to the violations identified by the initial subagent's review. If there are any remaining violations, resolve them before marking the task as complete. For any subagent invoked, include a structured section in your response disclosing the agent_type, the time it was invoked, the time it completed its response, the instructions it was given, and the response it returned in a tabular format. If the subagent review(s) identified any skill violations, also include a tabular section in your final response to the user which itemizes the identified violations, states the change made to resolve it, and indicates whether it was determined to be resolved by a later invocation of the review-adherence subagent.

