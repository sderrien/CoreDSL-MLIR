# CoreDSL VS Code Extension

This extension registers `.core_desc` files as CoreDSL and starts the OpenHLS Python language server for parser-backed diagnostics.

## Development Setup

From the OpenHLS repository root:

```bash
python -m pip install pygls
cd tools/vscode-coredsl
npm install
npm run compile
```

Open this extension folder in VS Code and run the `Extension Development Host` launch target, or package it with:

```bash
npm run package
```

## Settings

`coredsl.pythonPath` selects the Python interpreter used to run the LSP server.

`coredsl.repoPath` should point to the OpenHLS repository root when the opened VS Code workspace is not already the OpenHLS root.

`coredsl.serverModule` defaults to `tools.coredsl_lsp`.
