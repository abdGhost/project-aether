# Aether Project Context (For AI Assistants)

When implementing raid joins, use database-level atomicity rather than a client-side read followed by update. The project is expected to stay strongly typed, await asynchronous work, avoid empty catches, and prove concurrency behavior with a 50-request thundering-herd test. Chat queries should stay bounded and cost-aware instead of listening to an unbounded global collection.
