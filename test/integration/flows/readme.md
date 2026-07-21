# Flow Integration Tests

Exercises end-user CoreDSL flows rather than isolated lowering functions.

- `test_ohls_cli_coredsl_flow.py` validates manifest handling, `coredsl2ohls`, and scheduling dispatch.
- `test_rv32i_dump_flow.py` executes the documented RV32I artifact-dump example.

Run with:

```sh
pytest -q test/integration/flows
```

Or run every integration suite through Python lit:

```sh
lit -sv test/integration
```
