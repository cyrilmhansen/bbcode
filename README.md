# Blackboard Lab

An architecture and feasibility study for a lightweight, model- and harness-independent multi-agent collaboration system.

**Status:** Design only. No implementation or inference experiments have been run. The current study is version 3, dated December 5, 2026. Most technical documents are in French.

The proposal centers on a shared, versioned project state, durable messages, bounded agent scheduling, portable context, and a human-readable activity view. It prioritizes reusing existing agent harnesses and a small Go/SQLite control plane rather than building a new agent framework.

Start with [`01-vision.md`](01-vision.md), then see [`03-feasibility.md`](03-feasibility.md), [`04-architecture.md`](04-architecture.md), and [`13-experiment.md`](13-experiment.md). Interface contracts and JSON Schemas are in [`07-mcp-contract.md`](07-mcp-contract.md) and [`schemas/`](schemas/).

Experiments E0–E3, harness qualification, performance measurements, and all implementation work remain future work. Do not treat the reported inference figures as independently verified results.

## License

This project is licensed under the MIT License. See [`LICENSE`](LICENSE).
