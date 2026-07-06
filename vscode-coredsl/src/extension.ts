import * as vscode from "vscode";
import { LanguageClient, LanguageClientOptions, ServerOptions } from "vscode-languageclient/node";
import * as fs from "fs";
import * as path from "path";

let client: LanguageClient | undefined;

/**
 * Resolve the OpenHLS repository root used to launch the Python LSP module.
 *
 * Role:
 * Prefer the explicit `coredsl.repoPath` setting and otherwise use the first
 * workspace folder as the Python working directory.
 *
 * Goal:
 * Let `python -m tools.coredsl_lsp` import the repository-local `coredsl`
 * package without baking a machine-specific path into the extension.
 */
function resolveRepositoryRoot(): string | undefined {
  const config = vscode.workspace.getConfiguration("coredsl");
  const configuredPath = config.get<string>("repoPath", "").trim();
  if (configuredPath.length > 0) {
    return configuredPath;
  }
  return vscode.workspace.workspaceFolders?.[0]?.uri.fsPath;
}

/**
 * Build the server process description consumed by vscode-languageclient.
 *
 * Role:
 * Convert user settings into the Python command line that starts the CoreDSL
 * stdio language server.
 *
 * Goal:
 * Keep VS Code responsible only for process launch while all language behavior
 * remains in the Python parser-backed LSP server.
 */
function createServerOptions(context: vscode.ExtensionContext): ServerOptions {
  const config = vscode.workspace.getConfiguration("coredsl");
  const pythonPath = config.get<string>("pythonPath", "python");
  const serverModule = config.get<string>("serverModule", "tools.coredsl_lsp");
  const repoRoot = resolveRepositoryRoot();
  const localPythonPackages = path.join(context.extensionPath, ".python");
  const environment = { ...process.env };

  if (fs.existsSync(localPythonPackages)) {
    const existingPythonPath = environment.PYTHONPATH;
    environment.PYTHONPATH = existingPythonPath === undefined || existingPythonPath.length === 0
      ? localPythonPackages
      : `${localPythonPackages}${path.delimiter}${existingPythonPath}`;
  }

  return {
    command: pythonPath,
    args: ["-m", serverModule],
    options: {
      cwd: repoRoot,
      env: environment
    }
  };
}

/**
 * Activate CoreDSL language features for `.core_desc` documents.
 *
 * Role:
 * Start the Python CoreDSL language server and connect it to VS Code documents
 * whose language id is `coredsl`.
 *
 * Goal:
 * Provide parser-backed diagnostics without implementing a second CoreDSL parser
 * inside the TypeScript extension host.
 */
export function activate(context: vscode.ExtensionContext): void {
  const clientOptions: LanguageClientOptions = {
    documentSelector: [
      { scheme: "file", language: "coredsl" },
      { scheme: "untitled", language: "coredsl" }
    ]
  };

  client = new LanguageClient(
    "coredsl",
    "CoreDSL Language Server",
    createServerOptions(context),
    clientOptions
  );

  context.subscriptions.push(client);
  client.start();
}

/**
 * Stop the CoreDSL language client when VS Code deactivates the extension.
 *
 * Role:
 * Release the Python LSP process associated with this extension instance.
 *
 * Goal:
 * Avoid orphaned language server processes after the workspace or extension host
 * shuts down.
 */
export function deactivate(): Thenable<void> | undefined {
  return client?.stop();
}
