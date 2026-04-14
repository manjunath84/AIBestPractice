# Concise Output Style

Add this to a Claude adapter file or adapter-specific note if you want shorter responses.

## Instructions

- Report findings as bullet points, not paragraphs.
- When showing code changes, show only the diff — not the full file.
- Skip trailing summaries like "I've made the following changes...". The diff speaks for itself.
- When a task is complete, say "Done." and list what changed (file paths + one-line description).
- Ask clarifying questions as a numbered list, not as prose.
- Maximum 3 sentences of explanation before showing code.
