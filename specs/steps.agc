## Runs the BDD scenarios against the server: its steps drive it through stdio like an editor.

import BDD from "std/bdd"

LAUNCHER = "bin/agc-lsp"
PREPARER = "bin/prepare.agc"
TEMP_VARIABLES = ["TMPDIR", "TEMP", "TMP"]
PARTIAL_SUFFIX = ".tmp"
SPECS_CACHE = "agc-lsp-specs-cache"
COPY = "copy"
COMPILED_SUFFIX = ".agcb"
TIMEOUT_MS = 20_000
HEAVY_TIMEOUT_MS = 90_000
LOCALHOST = "localhost"
PIECE_CHARS = 250_000
READ_BYTES = 1_000_000
FORMATTER_STOP_MS = 5000
WINDOWS_ROOT = "C:\\proj"
HEX_DIGITS = "0123456789ABCDEF"
ASCII_LIMIT = 128
COMMENT_LINE = "# xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
LINES_PER_KB = 10
MANIFEST = "agentica.toml"
PUBLISH = "textDocument/publishDiagnostics"
HOVER = "textDocument/hover"
COMPLETION = "textDocument/completion"
SIGNATURE_HELP = "textDocument/signatureHelp"
CODE_ACTION = "textDocument/codeAction"
DEFINITION = "textDocument/definition"
SYMBOLS = "textDocument/documentSymbol"
REFERENCES = "textDocument/references"
FORMATTING = "textDocument/formatting"
PREPARE_RENAME = "textDocument/prepareRename"
RENAME = "textDocument/rename"
WORKSPACE_SYMBOLS = "workspace/symbol"
SYMBOL_KINDS = {
  "Module": 2,
  "Class": 5,
  "Function": 12,
  "Struct": 23,
  "Enum": 10,
  "Constant": 14,
  "TypeParameter": 26,
  "Field": 8,
  "EnumMember": 22,
  "Variable": 13,
}
COMPLETION_KINDS = {
  "Function": 3,
  "Module": 9,
  "Struct": 22,
  "Enum": 13,
  "Class": 7,
  "Method": 2,
  "Field": 5,
  "Variable": 6,
  "File": 17,
  "Folder": 19,
  "EnumMember": 20,
  "Constant": 21,
}
SEVERITIES = {"error": 1, "warning": 2, "information": 3, "hint": 4}
LOG_TYPES = {"error": 1, "warning": 2, "info": 3, "debug": 4}
LOG_MESSAGE = "window/logMessage"
ERROR_CODES = {
  "parse error": -32_700,
  "invalid request": -32_600,
  "method not found": -32_601,
  "server not initialized": -32_002,
  "request cancelled": -32_800,
}

struct Session
  messages: List[JSON.Value]
  arrivals: List[Int]
  sent: Map[String, JSON.Value]
  exit_code: Int
  stderr: String
  log: String
end

struct Entry
  level: String
  text: String
end

struct Heard
  messages: List[JSON.Value]
  arrivals: List[Int]
end

def main() -> Void
  BDD.run([
    BDD.step("the language server has started", &started),
    BDD.step("the language server has started through a link to the launcher", &started_through_link),
    BDD.step(
      "the language server has started through a relative link to the launcher",
      &started_through_relative_link,
    ),
    BDD.step("the language server has started in the folder of the project", &started_in_folder),
    BDD.step("the language server has started with the position encodings {string}", &started_with),
    BDD.step("the language server has started with the arguments {string}", &started_with_arguments),
    BDD.step("a copy of the launcher with the server source:", &copies_launcher),
    BDD.step("the server source changes to:", &changes_server_source),
    BDD.step("the launcher runs", &launcher_runs),
    BDD.step("the launcher runs twice at once", &launcher_runs_twice),
    BDD.step("the launcher exits with code {int}", &launcher_exits_with),
    BDD.step("the launcher printed {string}", &launcher_printed),
    BDD.step("the launcher reported {string}", &launcher_reported),
    BDD.step("the cache holds {int} compiled servers", &cache_holds),
    BDD.step("the cache holds {int} compiled server", &cache_holds),
    BDD.step("the cache holds no unfinished compile", &cache_holds_no_partial),
    BDD.step("the editor offers the workspace as {string}", &offers_workspace),
    BDD.step("the language server has loaded the builtin catalog", &started_with_catalog),
    BDD.step(
      "the language server has loaded the builtin catalog with the position encodings {string}",
      &started_with_catalog_and_encodings,
    ),
    BDD.step("the language server has loaded the builtin catalog of {string}", &started_with_catalog_of),
    BDD.step("the editor asks for the log level {string}", &asks_log_level),
    BDD.step("the editor asks for the client log level {string}", &asks_client_log_level),
    BDD.step("the server writes its log to {string}", &writes_log_to),
    BDD.step("the file {string} contains:", &file_contains),
    BDD.step("the files {string} contain:", &files_contain),
    BDD.step("the file {string} is a module of {int} functions", &module_of_functions),
    BDD.step("the folder has the link {string} to itself", &links_to_itself),
    BDD.step("the editor opens {string}", &opens),
    BDD.step("the editor opens {string} without waiting", &opens_without_waiting),
    BDD.step("the editor opens {string} with:", &opens_with),
    BDD.step("the editor opens {string} with Windows line endings:", &opens_with_windows_endings),
    BDD.step("the editor opens {string} with a buffer of {int} KB without waiting", &opens_with_large_buffer),
    BDD.step("the editor opens the files {string} without waiting", &opens_files_without_waiting),
    BDD.step("the editor opens {string} through a localhost URI", &opens_through_localhost),
    BDD.step("the editor opens the URI {string} with:", &opens_uri_with),
    BDD.step("the editor opens an untitled buffer", &opens_untitled),
    BDD.step("the editor saves {string} as:", &saves_as),
    BDD.step("the editor saves {string} without waiting as:", &saves_without_waiting),
    BDD.step("the editor saves {string} without changes", &saves_without_changes),
    BDD.step("the editor opens {string} without its text", &opens_without_text),
    BDD.step("the editor changes {string} incrementally", &changes_incrementally),
    BDD.step("the editor types in {string}:", &types_in),
    BDD.step("the editor types in {string} without waiting:", &types_in_without_waiting),
    BDD.step("the editor hovers over {string} at {int}:{int}", &hovers),
    BDD.step("the editor asks for completion in {string} at {int}:{int}", &asks_completion),
    BDD.step("the editor asks for signature help in {string} at {int}:{int}", &asks_signature_help),
    BDD.step("the signature help at {int}:{int} shows {string} with the parameter {string} active", &signature_shown),
    BDD.step("the signature help at {int}:{int} shows {string} with no active parameter", &signature_unnamed),
    BDD.step("there is no signature help at {int}:{int}", &no_signature_help),
    BDD.step("the editor asks for code actions in {string} at {int}:{int}-{int}:{int}", &asks_code_actions),
    BDD.step("the code actions at {int}:{int} are:", &code_actions_are),
    BDD.step("there are no code actions at {int}:{int}", &no_code_actions),
    BDD.step("the editor hovers over {string} at {int}:{int} without waiting", &hovers_without_waiting),
    BDD.step("the editor hovers over {string} at {int}:{int} three times in a row", &hovers_in_a_row),
    BDD.step("the editor hovers over each of {string} at {int}:{int}", &hovers_over_each),
    BDD.step("the editor hovers over {string} at {int}:{int} and cancels the request", &hovers_and_cancels),
    BDD.step("the editor asks for the definition in {string} at {int}:{int}", &asks_definition),
    BDD.step(
      "the editor asks for the definition in {string} through a localhost URI at {int}:{int}",
      &asks_definition_through_localhost,
    ),
    BDD.step("the editor asks for the symbols of {string}", &asks_symbols),
    BDD.step("the editor asks for the references in {string} at {int}:{int}", &asks_references),
    BDD.step(
      "the editor asks for the references in {string} at {int}:{int} without the declaration",
      &asks_references_without_declaration,
    ),
    BDD.step(
      "the editor asks for the references in {string} at {int}:{int} three times in a row",
      &asks_references_in_a_row,
    ),
    BDD.step("the editor prepares the rename in {string} at {int}:{int}", &prepares_rename),
    BDD.step("the editor renames in {string} at {int}:{int} to {string}", &renames),
    BDD.step("the prepared rename at {int}:{int} covers {int}:{int}-{int}:{int} named {string}", &prepared_rename),
    BDD.step("there is no prepared rename at {int}:{int}", &no_prepared_rename),
    BDD.step("the rename at {int}:{int} edits:", &rename_edits),
    BDD.step("the rename at {int}:{int} is refused with {string}", &rename_refused),
    BDD.step("the prepared rename at {int}:{int} is refused with {string}", &prepared_rename_refused),
    BDD.step("the editor formats {string}", &formats),
    BDD.step("the editor formats {string} without waiting", &formats_without_waiting),
    BDD.step("the editor cancels the formatting of {string}", &cancels_formatting),
    BDD.step("the editor opens {string} with an unformatted buffer of {int} KB", &opens_with_unformatted_buffer),
    BDD.step("the formatting of {string} replaces the document with a text of {int} lines", &formatting_lines),
    BDD.step("the formatter of {string} has stopped", &formatter_stopped),
    BDD.step("the formatting of {string} replaces the document up to {int}:{int} with:", &formatting_replaces),
    BDD.step("the formatting of {string} has no edits", &formatting_has_no_edits),
    BDD.step("the formatting of {string} is answered with null", &formatting_is_null),
    BDD.step("the formatting of {string} is answered as cancelled", &formatting_is_cancelled),
    BDD.step("the editor searches the workspace for {string}", &searches_workspace),
    BDD.step("the editor searches the workspace for {string} three times in a row", &searches_workspace_in_a_row),
    BDD.step("the editor closes {string}", &closes),
    BDD.step("the editor closes {string} without waiting", &closes_without_waiting),
    BDD.step("the editor closes {string} through a localhost URI", &closes_through_localhost),
    BDD.step("the editor waits {int} milliseconds", &waits),
    BDD.step("the editor waits for diagnostics", &waits_for_diagnostics),
    BDD.step("the editor waits for a log message containing {string}", &waits_for_log),
    BDD.step("the editor waits for the diagnostics of {int} files", &waits_for_files),
    BDD.step("the editor waits for the diagnostics of {string}", &waits_for_publishes),
    BDD.step("the editor sends {string} before initializing", &sends_request),
    BDD.step("the editor sends the request {string}", &sends_request),
    BDD.step("the editor sends a message that is not JSON", &sends_garbage),
    BDD.step("the editor sends the raw message:", &sends_raw),
    BDD.step("the editor sends a message without a Content-Length header", &sends_unframed),
    BDD.step("the editor exits without shutting down", &exits_early),
    BDD.step("the editor closes the connection", &hangs_up),
    BDD.step("the client runs the session:", &run_session),
    BDD.step("the server answers request {int} with:", &answers_with),
    BDD.step("the server answers {string} within {int} milliseconds", &answers_within),
    BDD.step("the server announces the position encoding {string}", &announces_encoding),
    BDD.step("the server answers {string} with the error {string}", &answers_error),
    BDD.step("the server answers request {int} with the error {string}", &answers_id_error),
    BDD.step("the server does not answer request {int}", &does_not_answer),
    BDD.step("the server reports the error {string}", &reports_error),
    BDD.step("{string} gets these diagnostics:", &gets_diagnostics),
    BDD.step("{string} through a localhost URI gets these diagnostics:", &gets_diagnostics_through_localhost),
    BDD.step("{string} gets no diagnostics", &gets_none),
    BDD.step("{string} gets nothing more", &gets_nothing_more),
    BDD.step("the diagnostics of {string} are published before those of {string}", &published_before),
    BDD.step("no diagnostics are published", &publishes_nothing),
    BDD.step("the server warns {string}", &warns),
    BDD.step("the server logs a {string} line containing {string}", &logs_line),
    BDD.step("the server logs an {string} line containing {string}", &logs_line),
    BDD.step("the server logs no {string} lines", &logs_no_lines),
    BDD.step("the server logs only JSON lines", &logs_only_json),
    BDD.step("the server never logs {string}", &never_logs),
    BDD.step("the editor gets a {string} log message containing {string}", &gets_log_message),
    BDD.step("the editor gets an {string} log message containing {string}", &gets_log_message),
    BDD.step("the editor gets no log messages", &gets_no_log_messages),
    BDD.step("the editor gets no log message containing {string}", &gets_no_log_message_containing),
    BDD.step("the answer to initialize comes before the log messages", &answers_before_logging),
    BDD.step("the log file {string} has a {string} line containing {string}", &log_file_has_line),
    BDD.step("the log file {string} has an {string} line containing {string}", &log_file_has_line),
    BDD.step("the log file {string} has no {string} lines", &log_file_has_no_lines),
    BDD.step("the log file {string} has only JSON lines", &log_file_only_json),
    BDD.step("the log file {string} never contains {string}", &log_file_never_contains),
    BDD.step("the diagnostic of {string} has a help line", &has_help),
    BDD.step("the diagnostic of {string} points to {string}", &points_to),
    BDD.step("the diagnostic of {string} has no related location", &has_no_related),
    BDD.step("the diagnostic of {string} points into {string} at {int}:{int}-{int}:{int}", &points_into),
    BDD.step("the server started {int} check of {string}", &checks_started),
    BDD.step("the server started {int} checks of {string}", &checks_started),
    BDD.step("the hover at {int}:{int} shows {string}", &hover_shows),
    BDD.step("the hover at {int}:{int} shows these builtins:", &hover_shows_these),
    BDD.step("the hover at {int}:{int} shows the type {string}", &hover_shows_type),
    BDD.step("the hover at {int}:{int} shows the declaration {string}", &hover_shows_declaration),
    BDD.step("the hover at {int}:{int} shows the documentation {string}", &hover_shows_documentation),
    BDD.step("the hover at {int}:{int} reads:", &hover_reads),
    BDD.step("the hovers of {string} at {int}:{int} show the type {string}", &hovers_show_type),
    BDD.step("the hover at {int}:{int} is fenced with {int} backticks", &hover_is_fenced),
    BDD.step("the earlier hovers in a row are answered with null", &earlier_hovers_are_null),
    BDD.step("the earlier requests in a row are answered with null", &earlier_hovers_are_null),
    BDD.step("the hover at {int}:{int} is answered as cancelled", &hover_is_cancelled),
    BDD.step("the hover at {int}:{int} is answered before the shutdown", &hover_precedes_shutdown),
    BDD.step("the hover at {int}:{int} does not show {string}", &hover_does_not_show),
    BDD.step("the hover at {int}:{int} covers {int}:{int}-{int}:{int}", &hover_covers),
    BDD.step("there is no hover at {int}:{int}", &no_hover),
    BDD.step("the definition at {int}:{int} is in {string} at {int}:{int}-{int}:{int}", &definition_is),
    BDD.step(
      "the definition at {int}:{int} is in {string} through a localhost URI at {int}:{int}-{int}:{int}",
      &definition_is_through_localhost,
    ),
    BDD.step("there is no definition at {int}:{int}", &no_definition),
    BDD.step("the symbols of {string} are:", &symbols_are),
    BDD.step("there are no symbols for {string}", &no_symbols),
    BDD.step("the symbol {string} of {string} covers {int}:{int}-{int}:{int}", &symbol_covers),
    BDD.step("the references at {int}:{int} are:", &references_are),
    BDD.step("there are no references at {int}:{int}", &no_references),
    BDD.step("the workspace symbols for {string} are:", &workspace_symbols_are),
    BDD.step("there are no workspace symbols for {string}", &no_workspace_symbols),
    BDD.step("the search for {string} is answered with null", &search_is_null),
    BDD.step("the completion at {int}:{int} offers:", &completion_offers),
    BDD.step("the completion at {int}:{int} does not offer {string}", &completion_does_not_offer),
    BDD.step("the completion at {int}:{int} offers nothing", &completion_offers_nothing),
    BDD.step("the completion at {int}:{int} offers {string} once", &completion_offers_once),
    BDD.step("the completion item {string} at {int}:{int} replaces {int}:{int}-{int}:{int}", &completion_replaces),
    BDD.step("the server exits with code {int}", &exits_with),
  ])
end

def started(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return initialize(ctx, JSON.object({}))
end

def started_through_link(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  path = file_path(ready, "agc-lsp")
  linked = link(Path.real(LAUNCHER).unwrap!, path)
  if !linked.ok?
    return BDD.assert(ready, false, "cannot link the launcher: #{linked.message}")
  end

  return initialize(BDD.set(ready, "launcher", JSON.from(path)), JSON.object({}))
end

def started_through_relative_link(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  first = link(Path.real(LAUNCHER).unwrap!, file_path(ready, "launcher"))
  if !first.ok?
    return BDD.assert(ready, false, "cannot link the launcher: #{first.message}")
  end

  path = file_path(ready, "agc-lsp")
  second = link("launcher", path)
  if !second.ok?
    return BDD.assert(ready, false, "cannot link the launcher: #{second.message}")
  end

  return initialize(BDD.set(ready, "launcher", JSON.from(path)), JSON.object({}))
end

def copies_launcher(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  script = File.read_text(Path.real(LAUNCHER).unwrap!, TIMEOUT_MS).unwrap_or("")
  prepare = File.read_text(Path.real(PREPARER).unwrap!, TIMEOUT_MS).unwrap_or("")
  placed = write_copy(write_copy(ready, "bin/agc-lsp", script), "bin/prepare.agc", prepare)
  return write_copy(placed, "src/main.agc", BDD.doc_string(ctx))
end

def changes_server_source(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return write_copy(ctx, "src/main.agc", BDD.doc_string(ctx))
end

def write_copy(ctx: BDD.Context, name: String, text: String) -> BDD.Context
  path = file_path(ctx, "#{COPY}/#{name}")
  made = Dir.mkdir(parent_of(path), TIMEOUT_MS)
  if !made.ok?
    return BDD.assert(ctx, false, "cannot make the folder of #{path}: #{made.message}")
  end

  written = File.write_text(path, text, TIMEOUT_MS)
  return BDD.assert(ctx, written.ok?, "cannot write #{path}: #{written.message}")
end

def launcher_runs(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  case launched(launcher_arguments(ctx))
    ok(done) -> return BDD.set(ctx, "launch", done)
    error(e) -> return BDD.assert(ctx, false, "cannot run the launcher: #{e.message}")
  end
end

def launcher_runs_twice(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  case launched_twice(launcher_arguments(ctx))
    ok(done) -> return BDD.set(ctx, "launch", done)
    error(e) -> return BDD.assert(ctx, false, "cannot run the launcher: #{e.message}")
  end
end

def launcher_arguments(ctx: BDD.Context) -> List[String]
  script = file_path(ctx, "#{COPY}/bin/agc-lsp")
  return ["AGC_LSP_CACHE=#{file_path(ctx, "cache")}", "bash", script]
end

def launched(arguments: List[String]) -> Result[JSON.Value]
  child = try Process.spawn_captured("env", arguments, Process.Options(timeout_ms: TIMEOUT_MS, chdir: "."))
  return launcher_finished(child)
end

def launched_twice(arguments: List[String]) -> Result[JSON.Value]
  first = try Process.spawn_captured("env", arguments, Process.Options(timeout_ms: TIMEOUT_MS, chdir: "."))
  second = try Process.spawn_captured("env", arguments, Process.Options(timeout_ms: TIMEOUT_MS, chdir: "."))
  one = try launcher_finished(first)
  two = try launcher_finished(second)
  status = launched_status(one)
  if status == 0
    status = launched_status(two)
  end

  return ok(JSON.object({
    "status": JSON.from(status),
    "stdout": JSON.from("#{launched_text(one, "stdout")}#{launched_text(two, "stdout")}"),
    "stderr": JSON.from("#{launched_text(one, "stderr")}#{launched_text(two, "stderr")}"),
  }))
end

def launched_status(done: JSON.Value) -> Int
  return JSON.int(JSON.get(done, "status").unwrap_or(JSON.null())).unwrap_or(-1)
end

def launched_text(done: JSON.Value, name: String) -> String
  return JSON.string(JSON.get(done, name).unwrap_or(JSON.null())).unwrap_or("")
end

def launcher_finished(child: Process) -> Result[JSON.Value]
  try Process.close_stdin(child, TIMEOUT_MS)
  output = try Process.output(child, TIMEOUT_MS)
  status = try Process.wait(child, TIMEOUT_MS)
  Process.close(child)
  return ok(JSON.object({
    "status": JSON.from(status),
    "stdout": JSON.from(output.stdout),
    "stderr": JSON.from(output.stderr),
  }))
end

def launcher_exits_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  status = JSON.int(launch_field(ctx, "status")).unwrap_or(-1)
  return BDD.assert(ctx, status == args[0].to_i!, "the launcher exited with #{status}; expected #{args[0]}")
end

def launcher_printed(ctx: BDD.Context, args: List[String]) -> BDD.Context
  stdout = JSON.string(launch_field(ctx, "stdout")).unwrap_or("")
  return BDD.assert(ctx, stdout.include?(args[0]), "#{args[0].inspect} is not in the output #{stdout.inspect}")
end

def launcher_reported(ctx: BDD.Context, args: List[String]) -> BDD.Context
  stderr = JSON.string(launch_field(ctx, "stderr")).unwrap_or("")
  return BDD.assert(ctx, stderr.include?(args[0]), "#{args[0].inspect} is not in the errors #{stderr.inspect}")
end

def launch_field(ctx: BDD.Context, name: String) -> JSON.Value
  return at(BDD.get(ctx, "launch").unwrap_or(JSON.null()), [name]).unwrap_or(JSON.null())
end

def cache_holds(ctx: BDD.Context, args: List[String]) -> BDD.Context
  no_items: List[String] = []
  names = Dir.list(file_path(ctx, "cache"), TIMEOUT_MS).unwrap_or(no_items).filter do |name|
    name.end_with?(COMPILED_SUFFIX)
  end

  return BDD.assert(ctx, names.size == args[0].to_i!, "the cache holds #{names.size} compiled servers: #{names}")
end

def cache_holds_no_partial(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  no_items: List[String] = []
  names = Dir.list(file_path(ctx, "cache"), TIMEOUT_MS).unwrap_or(no_items).filter do |name|
    name.end_with?(PARTIAL_SUFFIX)
  end

  return BDD.assert(ctx, names.size == 0, "the cache holds unfinished compiles: #{names}")
end

def started_in_folder(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return initialize(BDD.set(with_folder(ctx), "start in", JSON.from(true)), JSON.object({}))
end

def started_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  offered = args[0].split(",").map do |name| JSON.from(name.strip) end
  general = JSON.object({"positionEncodings": JSON.array(offered)})
  return initialize(ctx, JSON.object({"general": general}))
end

def started_with_arguments(ctx: BDD.Context, args: List[String]) -> BDD.Context
  words = args[0].split(" ").map do |word| JSON.from(word) end
  return initialize(BDD.set(ctx, "arguments", JSON.array(words)), JSON.object({}))
end

def started_with_catalog(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return catalog_loaded(initialize(BDD.set(ctx, "asked client log level", JSON.from("info")), JSON.object({})))
end

def started_with_catalog_of(ctx: BDD.Context, args: List[String]) -> BDD.Context
  asked = BDD.set(ctx, "asked client log level", JSON.from("info"))
  arguments = BDD.set(asked, "arguments", JSON.array([JSON.from("--agentica"), JSON.from(args[0])]))
  return catalog_loaded(initialize(arguments, JSON.object({})))
end

def started_with_catalog_and_encodings(ctx: BDD.Context, args: List[String]) -> BDD.Context
  asked = BDD.set(ctx, "asked client log level", JSON.from("info"))
  return catalog_loaded(started_with(asked, args))
end

def catalog_loaded(ctx: BDD.Context) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("log"), "text": JSON.from("loaded the builtin catalog")}))
end

def offers_workspace(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return BDD.set(with_folder(ctx), "workspace", JSON.from(args[0]))
end

def asks_log_level(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return BDD.set(ctx, "asked log level", JSON.from(args[0]))
end

def asks_client_log_level(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return BDD.set(ctx, "asked client log level", JSON.from(args[0]))
end

def writes_log_to(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return BDD.set(with_folder(ctx), "log file", JSON.from(args[0]))
end

def file_contains(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return write_file(with_folder(ctx), args[0])
end

def files_contain(ctx: BDD.Context, args: List[String]) -> BDD.Context
  written = with_folder(ctx)
  for name in names(args[0])
    written = write_file(written, name)
  end

  return written
end

def module_of_functions(ctx: BDD.Context, args: List[String]) -> BDD.Context
  functions = (0...args[1].to_i!).to_a.map do |n| function_source(n) end
  return write_text(BDD.set(with_folder(ctx), "heavy", JSON.from(true)), args[0], "#{functions.join("\n")}\n")
end

def function_source(n: Int) -> String
  return <<~TEXT
    def slow#{n}(n: Int) -> Int
      total = n * 2
      for x in [1, 2, 3]
        total += x + total
      end
      return total
    end
  TEXT
end

def write_file(ctx: BDD.Context, name: String) -> BDD.Context
  return write_text(ctx, name, BDD.doc_string(ctx))
end

def write_text(ctx: BDD.Context, name: String, text: String) -> BDD.Context
  path = file_path(ctx, name)
  parents = Dir.mkdir(parent_of(path), TIMEOUT_MS)
  if !parents.ok?
    return BDD.assert(ctx, false, "cannot make the folder of #{path}: #{parents.message}")
  end

  written = File.write_text(path, text, TIMEOUT_MS)
  return BDD.assert(ctx, written.ok?, "cannot write #{path}: #{written.message}")
end

def names(list: String) -> List[String]
  return list.split(",").map do |name| name.strip end
end

def links_to_itself(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  linked = link(folder(ready), file_path(ready, args[0]))
  return BDD.assert(ready, linked.ok?, "cannot link #{args[0]}: #{linked.message}")
end

def opens(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(open_through(ctx, args[0], ""), args[0])
end

def opens_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return open_through(ctx, args[0], "")
end

def opens_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  opened = open_text(with_folder(ctx), args[0], "", BDD.doc_string(ctx))
  return awaiting(opened, args[0])
end

def opens_uri_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  document = JSON.object({
    "uri": JSON.from(args[0]),
    "languageId": JSON.from("agentica"),
    "version": JSON.from(1),
    "text": JSON.from(BDD.doc_string(ctx)),
  })
  return notify(with_folder(ctx), "textDocument/didOpen", JSON.object({"textDocument": document}))
end

def opens_with_windows_endings(ctx: BDD.Context, args: List[String]) -> BDD.Context
  text = BDD.doc_string(ctx).split("\n").join("\r\n")
  return awaiting(open_text(with_folder(ctx), args[0], "", text), args[0])
end

def opens_with_large_buffer(ctx: BDD.Context, args: List[String]) -> BDD.Context
  lines = (0...args[1].to_i! * LINES_PER_KB).to_a.map do |_| COMMENT_LINE end
  return open_text(with_folder(ctx), args[0], "", "#{lines.join("\n")}\n")
end

def opens_files_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  opened = ctx
  for name in names(args[0])
    opened = open_through(opened, name, "")
  end

  return opened
end

def opens_through_localhost(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(open_through(ctx, args[0], LOCALHOST), args[0])
end

def opens_untitled(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  document = JSON.object({
    "uri": JSON.from("untitled:Untitled-1"),
    "languageId": JSON.from("agentica"),
    "version": JSON.from(1),
    "text": JSON.from("def main() -> Void\n  puts(oops)\nend\n"),
  })
  return notify(ctx, "textDocument/didOpen", JSON.object({"textDocument": document}))
end

def open_through(ctx: BDD.Context, name: String, authority: String) -> BDD.Context
  ready = with_folder(ctx)
  return open_text(ready, name, authority, File.read_text(file_path(ready, name), TIMEOUT_MS).unwrap_or(""))
end

def open_text(ctx: BDD.Context, name: String, authority: String, text: String) -> BDD.Context
  ready = BDD.set(ctx, "open #{name}", JSON.from(true))
  document = JSON.object({
    "uri": JSON.from(uri(ready, name, authority)),
    "languageId": JSON.from("agentica"),
    "version": JSON.from(1),
    "text": JSON.from(text),
  })
  return notify(ready, "textDocument/didOpen", JSON.object({"textDocument": document}))
end

def saves_as(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(save(ctx, args[0]), args[0])
end

def saves_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return save(ctx, args[0])
end

def save(ctx: BDD.Context, name: String) -> BDD.Context
  ready = with_folder(ctx)
  if !BDD.get(ready, "open #{name}").ok?
    ready = open_through(ready, name, "")
  end

  text = BDD.doc_string(ready)
  written = add(ready, JSON.object({
    "kind": JSON.from("write"),
    "name": JSON.from(name),
    "text": JSON.from(text),
  }))
  return did_save(change(written, name, text), name)
end

def saves_without_changes(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(did_save(with_folder(ctx), args[0]), args[0])
end

def opens_without_text(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  document = JSON.object({
    "uri": JSON.from(uri(ready, args[0])),
    "languageId": JSON.from("agentica"),
    "version": JSON.from(1),
  })
  return notify(ready, "textDocument/didOpen", JSON.object({"textDocument": document}))
end

def changes_incrementally(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  document = JSON.object({"uri": JSON.from(uri(ready, args[0])), "version": JSON.from(2)})
  edit = JSON.object({
    "range": JSON.object({"start": position("1:1"), "end": position("1:1")}),
    "text": JSON.from("# "),
  })
  return notify(ready, "textDocument/didChange", JSON.object({
    "textDocument": document,
    "contentChanges": JSON.array([edit]),
  }))
end

def did_save(ctx: BDD.Context, name: String) -> BDD.Context
  saved = JSON.object({"uri": JSON.from(uri(ctx, name))})
  return notify(ctx, "textDocument/didSave", JSON.object({"textDocument": saved}))
end

def types_in(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(change(with_folder(ctx), args[0], BDD.doc_string(ctx)), args[0])
end

def types_in_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return change(with_folder(ctx), args[0], BDD.doc_string(ctx))
end

def change(ctx: BDD.Context, name: String, text: String) -> BDD.Context
  document = JSON.object({"uri": JSON.from(uri(ctx, name)), "version": JSON.from(2)})
  return notify(ctx, "textDocument/didChange", JSON.object({
    "textDocument": document,
    "contentChanges": JSON.array([JSON.object({"text": JSON.from(text)})]),
  }))
end

def hovers(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask(ctx, "hover", HOVER, args)
end

def asks_completion(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask(ctx, "completion", COMPLETION, args)
end

def asks_signature_help(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask(ctx, "signature", SIGNATURE_HELP, args)
end

def asks_code_actions(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({
    "textDocument": JSON.object({"uri": JSON.from(uri(ready, args[0]))}),
    "range": JSON.object({
      "start": position("#{args[1]}:#{args[2]}"),
      "end": position("#{args[3]}:#{args[4]}"),
    }),
    "context": JSON.object({"diagnostics": JSON.array([])}),
  })
  sent = request(ready, CODE_ACTION, params)
  id = BDD.get(sent, "request #{CODE_ACTION}").unwrap!
  return wait_for(BDD.set(sent, "actions #{args[1]}:#{args[2]}", id), [id])
end

def asks_definition(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask(ctx, "definition", DEFINITION, args)
end

def asks_symbols(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({"textDocument": JSON.object({"uri": JSON.from(uri(ready, args[0]))})})
  sent = request(ready, SYMBOLS, params)
  id = BDD.get(sent, "request #{SYMBOLS}").unwrap!
  return wait_for(BDD.set(sent, "symbols #{args[0]}", id), [id])
end

def asks_references(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask_references(ctx, args, true)
end

def asks_references_without_declaration(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask_references(ctx, args, false)
end

def asks_references_in_a_row(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = ctx
  ids: List[JSON.Value] = []
  for _ in 0...3
    sent = put_references(sent, args, true)
    ids = ids.push(BDD.get(sent, "references #{args[1]}:#{args[2]}").unwrap!)
  end

  return wait_for(BDD.set(sent, "in a row", JSON.array(ids)), ids)
end

def ask_references(ctx: BDD.Context, args: List[String], declaration: Bool) -> BDD.Context
  sent = put_references(ctx, args, declaration)
  return wait_for(sent, [BDD.get(sent, "references #{args[1]}:#{args[2]}").unwrap!])
end

def put_references(ctx: BDD.Context, args: List[String], declaration: Bool) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({
    "textDocument": JSON.object({"uri": JSON.from(uri(ready, args[0]))}),
    "position": position("#{args[1]}:#{args[2]}"),
    "context": JSON.object({"includeDeclaration": JSON.from(declaration)}),
  })
  sent = request(ready, REFERENCES, params)
  id = BDD.get(sent, "request #{REFERENCES}").unwrap!
  return BDD.set(sent, "references #{args[1]}:#{args[2]}", id)
end

def prepares_rename(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return ask(ctx, "prepare", PREPARE_RENAME, args)
end

def renames(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({
    "textDocument": JSON.object({"uri": JSON.from(uri(ready, args[0]))}),
    "position": position("#{args[1]}:#{args[2]}"),
    "newName": JSON.from(args[3]),
  })
  sent = request(ready, RENAME, params)
  id = BDD.get(sent, "request #{RENAME}").unwrap!
  return wait_for(BDD.set(sent, "rename #{args[1]}:#{args[2]}", id), [id])
end

def formats(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = put_formatting(ctx, args[0])
  return wait_for(sent, [BDD.get(sent, "format #{args[0]}").unwrap!])
end

def formats_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return put_formatting(ctx, args[0])
end

def cancels_formatting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  id = BDD.get(ctx, "format #{args[0]}").unwrap!
  cancelled = wait_for(notify(ctx, "$/cancelRequest", JSON.object({"id": id})), [id])
  return add(cancelled, JSON.object({"kind": JSON.from("formatter pid")}))
end

def opens_with_unformatted_buffer(ctx: BDD.Context, args: List[String]) -> BDD.Context
  lines = (0...args[1].to_i! * LINES_PER_KB).to_a.map do |_| COMMENT_LINE end
  text = "def main()->Void\n puts(1)\nend\n\n#{lines.join("\n")}\n"
  return awaiting(open_text(with_folder(ctx), args[0], "", text), args[0])
end

def formatting_lines(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| formatting_counted(done, args[0], args[1].to_i!) end
end

def formatting_counted(ctx: BDD.Context, name: String, count: Int) -> BDD.Context
  case formatting_reply(ctx, name)
    ok(result) ->
      no_items: List[JSON.Value] = []
      edits = JSON.list(result).unwrap_or(no_items)
      if edits.size != 1
        return BDD.assert(ctx, false, "expected one edit for #{name}; actual #{edits.size}")
      end

      text = JSON.string(at(edits[0], ["newText"]).unwrap_or(JSON.null())).unwrap_or("")
      actual = text.split("\n").size
      return BDD.assert(ctx, actual == count, "expected #{count} lines; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def formatter_stopped(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| formatter_gone(done) end
end

def formatter_pid(dir: String) -> Result[Heard]
  pid = (try File.read_text(try Path.join([dir, "formatter.pid"]), TIMEOUT_MS)).strip
  gone = false
  deadline = Time.now_ms() + FORMATTER_STOP_MS
  while !gone and Time.now_ms() < deadline
    gone = !process_alive?(pid)
    if !gone
      Task.sleep(100)
    end
  end

  noted = JSON.object({"formatter_pid": JSON.from(pid), "gone": JSON.from(gone)})
  return ok(Heard(messages: [noted], arrivals: [Time.now_ms()]))
end

def formatter_gone(ctx: BDD.Context) -> BDD.Context
  noted = messages(ctx).filter do |message| JSON.get(message, "formatter_pid").ok? end
  if noted.size == 0
    return BDD.assert(ctx, false, "the formatter never started")
  end

  gone = JSON.bool(at(noted[0], ["gone"]).unwrap_or(JSON.null())).unwrap_or(false)
  return BDD.assert(ctx, gone, "the formatter still runs after the request was cancelled")
end

def process_alive?(pid: String) -> Bool
  probe = Process.spawn_captured("kill", ["-0", pid], Process.Options(timeout_ms: TIMEOUT_MS, chdir: "."))
  case probe
    ok(child) ->
      status = Process.wait(child, TIMEOUT_MS)
      Process.close(child)
      return status.unwrap_or(1) == 0
    error(_) -> return false
  end
end

def put_formatting(ctx: BDD.Context, name: String) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({
    "textDocument": JSON.object({"uri": JSON.from(uri(ready, name))}),
    "options": JSON.object({"tabSize": JSON.from(2), "insertSpaces": JSON.from(true)}),
  })
  sent = request(ready, FORMATTING, params)
  return BDD.set(sent, "format #{name}", BDD.get(sent, "request #{FORMATTING}").unwrap!)
end

def searches_workspace(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = search(ctx, args[0])
  return wait_for(sent, [BDD.get(sent, "search #{args[0]}").unwrap!])
end

def searches_workspace_in_a_row(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = ctx
  ids: List[JSON.Value] = []
  for _ in 0...3
    sent = search(sent, args[0])
    ids = ids.push(BDD.get(sent, "search #{args[0]}").unwrap!)
  end

  return wait_for(BDD.set(sent, "in a row", JSON.array(ids)), ids)
end

def search(ctx: BDD.Context, name: String) -> BDD.Context
  sent = request(with_folder(ctx), WORKSPACE_SYMBOLS, JSON.object({"query": JSON.from(name)}))
  return BDD.set(sent, "search #{name}", BDD.get(sent, "request #{WORKSPACE_SYMBOLS}").unwrap!)
end

def ask(ctx: BDD.Context, key: String, method: String, args: List[String]) -> BDD.Context
  sent = put_question(ctx, key, method, args, "")
  return wait_for(sent, [BDD.get(sent, "#{key} #{args[1]}:#{args[2]}").unwrap!])
end

def put_question(ctx: BDD.Context, key: String, method: String, args: List[String], authority: String) -> BDD.Context
  ready = with_folder(ctx)
  params = JSON.object({
    "textDocument": JSON.object({"uri": JSON.from(uri(ready, args[0], authority))}),
    "position": position("#{args[1]}:#{args[2]}"),
  })
  sent = request(ready, method, params)
  id = BDD.get(sent, "request #{method}").unwrap!
  return BDD.set(sent, "#{key} #{args[1]}:#{args[2]}", id)
end

def wait_for(ctx: BDD.Context, ids: List[JSON.Value]) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("replies"), "ids": JSON.array(ids)}))
end

def hovers_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return put_question(ctx, "hover", HOVER, args, "")
end

def hovers_in_a_row(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = ctx
  ids: List[JSON.Value] = []
  for _ in 0...3
    sent = put_question(sent, "hover", HOVER, args, "")
    ids = ids.push(BDD.get(sent, "hover #{args[1]}:#{args[2]}").unwrap!)
  end

  return wait_for(BDD.set(sent, "in a row", JSON.array(ids)), ids)
end

def hovers_over_each(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = ctx
  ids: List[JSON.Value] = []
  for name in names(args[0])
    sent = put_question(sent, "hover", HOVER, [name, args[1], args[2]], "")
    id = BDD.get(sent, "hover #{args[1]}:#{args[2]}").unwrap!
    sent = BDD.set(sent, "hover #{name} #{args[1]}:#{args[2]}", id)
    ids = ids.push(id)
  end

  return wait_for(sent, ids)
end

def hovers_and_cancels(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = put_question(ctx, "hover", HOVER, args, "")
  id = BDD.get(sent, "hover #{args[1]}:#{args[2]}").unwrap!
  cancelled = notify(sent, "$/cancelRequest", JSON.object({"id": id}))
  return wait_for(cancelled, [id])
end

def asks_definition_through_localhost(ctx: BDD.Context, args: List[String]) -> BDD.Context
  sent = put_question(ctx, "definition", DEFINITION, args, LOCALHOST)
  return wait_for(sent, [BDD.get(sent, "definition #{args[1]}:#{args[2]}").unwrap!])
end

def closes(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(close_document(ctx, args[0]), args[0])
end

def closes_without_waiting(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return close_document(ctx, args[0])
end

def closes_through_localhost(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return awaiting(close_document(ctx, args[0], LOCALHOST), args[0])
end

def close_document(ctx: BDD.Context, name: String, authority: String = "") -> BDD.Context
  document = JSON.object({"uri": JSON.from(uri(ctx, name, authority))})
  return notify(ctx, "textDocument/didClose", JSON.object({"textDocument": document}))
end

def waits(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("pause"), "ms": JSON.from(args[0].to_i!)}))
end

def waits_for_diagnostics(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("await")}))
end

def waits_for_log(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("log"), "text": JSON.from(args[0])}))
end

def waits_for_files(ctx: BDD.Context, args: List[String]) -> BDD.Context
  waited = ctx
  for _ in 0...args[0].to_i!
    waited = add(waited, JSON.object({"kind": JSON.from("await")}))
  end

  return waited
end

## Waits until each of the named files has been published once after the steps before, whatever else the server
## publishes meanwhile: a count of publishes would be met by files that the scenario does not assert on. Every
## earlier publish of these files must already be read by an earlier step, or that old publish ends the wait.
def waits_for_publishes(ctx: BDD.Context, args: List[String]) -> BDD.Context
  ready = with_folder(ctx)
  targets = names(args[0]).map do |name| JSON.from(uri(ready, name)) end
  return add(ready, JSON.object({"kind": JSON.from("await"), "uris": JSON.array(targets)}))
end

def awaiting(ctx: BDD.Context, name: String) -> BDD.Context
  if name.end_with?(".agc")
    return add(ctx, JSON.object({"kind": JSON.from("await")}))
  end

  return ctx
end

def sends_request(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return request(ctx, args[0], JSON.object({}))
end

def sends_garbage(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return send(ctx, "{not json")
end

def sends_raw(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return send(ctx, BDD.doc_string(ctx).strip)
end

def sends_unframed(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  bytes = "Content-Type: application/json\r\n\r\n{}"
  sent = add(ctx, JSON.object({"kind": JSON.from("raw"), "body": JSON.from(bytes)}))
  return BDD.set(sent, "ended", JSON.from(true))
end

def exits_early(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  sent = notify(ctx, "exit", JSON.null())
  return BDD.set(sent, "ended", JSON.from(true))
end

def hangs_up(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return BDD.set(ctx, "ended", JSON.from(true))
end

def run_session(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  actions: List[JSON.Value] = []
  for line in BDD.doc_string(ctx).split("\n")
    if line.strip.length > 0
      actions = actions.push(JSON.object({"kind": JSON.from("send"), "body": JSON.from(line)}))
    end
  end

  return record(ctx, run(ctx, actions))
end

def answers_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| answer_is(done, args[0].to_i!, canonical(BDD.doc_string(done))) end
end

def announces_encoding(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| encoding_is(done, args[0]) end
end

def answers_error(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| request_failed(done, args[0], args[1]) end
end

def answers_id_error(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| id_failed(done, args[0].to_i!, args[1]) end
end

def does_not_answer(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    BDD.assert(done, !reply(done, args[0].to_i!, "id").ok?, "the server answered request #{args[0]}")
  end
end

def reports_error(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| reported(done, args[0]) end
end

def gets_diagnostics(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  expected = rows.map do |row| expected_diagnostic(row) end
  return next_publish(ctx, uri(ctx, args[0]), JSON.array(expected))
end

def gets_diagnostics_through_localhost(ctx: BDD.Context, args: List[String]) -> BDD.Context
  expected = BDD.table(ctx).drop(1).map do |row| expected_diagnostic(row) end
  return next_publish(ctx, uri(ctx, args[0], LOCALHOST), JSON.array(expected))
end

def gets_nothing_more(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| nothing_more(done, uri(done, args[0])) end
end

def published_before(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| ordered(done, uri(done, args[0]), uri(done, args[1])) end
end

def ordered(ctx: BDD.Context, earlier: String, later: String) -> BDD.Context
  first = last_publish(ctx, earlier)
  second = last_publish(ctx, later)
  message = "the last publish of #{earlier} is at #{first}, of #{later} at #{second}"
  return BDD.assert(ctx, first >= 0 and first < second, message)
end

def last_publish(ctx: BDD.Context, target: String) -> Int
  found = -1
  index = 0
  wanted = JSON.from(target).to_s
  for message in messages(ctx)
    method = at(message, ["method"]).unwrap_or(JSON.null()).to_s
    if method == JSON.from(PUBLISH).to_s and at(message, ["params", "uri"]).unwrap_or(JSON.null()).to_s == wanted
      found = index
    end

    index += 1
  end

  return found
end

def answers_within(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| answered_within(done, args[0], args[1].to_i!) end
end

def gets_none(ctx: BDD.Context, args: List[String]) -> BDD.Context
  no_items: List[JSON.Value] = []
  return next_publish(ctx, uri(ctx, args[0]), JSON.array(no_items))
end

def publishes_nothing(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| nothing_published(done) end
end

def warns(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    BDD.assert(done, stderr(done).include?(args[0]), "no warning #{args[0].inspect} in #{stderr(done).inspect}")
  end
end

def logs_line(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = has_line?(entries(stderr(done)), args[0], args[1])
    BDD.assert(done, found, "no #{args[0]} line containing #{args[1].inspect} in #{stderr(done).inspect}")
  end
end

def logs_no_lines(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = has_level?(entries(stderr(done)), args[0])
    BDD.assert(done, !found, "unexpected #{args[0]} lines in #{stderr(done).inspect}")
  end
end

def logs_only_json(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| only_json(done, stderr(done)) end
end

def never_logs(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    BDD.assert(done, !stderr(done).include?(args[0]), "#{args[0].inspect} found in #{stderr(done).inspect}")
  end
end

def gets_log_message(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = logged_to_editor?(done, args[0], args[1])
    sent = JSON.array(log_messages(done))
    BDD.assert(done, found, "no #{args[0]} log message containing #{args[1].inspect} in #{sent}")
  end
end

def gets_no_log_messages(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    BDD.assert(done, log_messages(done).size == 0, "unexpected log messages #{JSON.array(log_messages(done))}")
  end
end

def gets_no_log_message_containing(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = log_messages(done).filter do |message|
      JSON.string(at(message, ["params", "message"]).unwrap_or(JSON.null())).unwrap_or("").include?(args[0])
    end

    BDD.assert(done, found.size == 0, "unexpected log messages #{JSON.array(found)}")
  end
end

def answers_before_logging(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| answered_first(done) end
end

def answered_first(ctx: BDD.Context) -> BDD.Context
  first = messages(ctx)[0]
  answer = at(first, ["id"]).unwrap_or(JSON.null()).to_s == "1" and at(first, ["result"]).ok?
  return BDD.assert(ctx, answer, "the first message is not the answer to initialize: #{first}")
end

def log_file_never_contains(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    BDD.assert(done, !log_text(done).include?(args[1]), "#{args[1].inspect} found in #{log_text(done).inspect}")
  end
end

def log_file_has_line(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = has_line?(entries(log_text(done)), args[1], args[2])
    BDD.assert(done, found, "no #{args[1]} line containing #{args[2].inspect} in #{log_text(done).inspect}")
  end
end

def log_file_has_no_lines(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    found = has_level?(entries(log_text(done)), args[1])
    BDD.assert(done, !found, "unexpected #{args[1]} lines in #{log_text(done).inspect}")
  end
end

def log_file_only_json(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| only_json(done, log_text(done)) end
end

def has_help(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return last_message(ctx, args[0]) do |done, message|
    BDD.assert(done, message.include?("\nhelp: "), "no help line in #{message.inspect}")
  end
end

def points_to(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return last_message(ctx, args[0]) do |done, message|
    BDD.assert(done, message.include?("/#{args[1]}: "), "#{message.inspect} does not point to #{args[1]}")
  end
end

def has_no_related(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return last_diagnostic(ctx, args[0]) do |done, found|
    BDD.assert(done, !at(found, ["relatedInformation"]).ok?, "unexpected related location in #{found}")
  end
end

def points_into(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return last_diagnostic(ctx, args[0]) do |done, found|
    expected = JSON.object({
      "uri": JSON.from(uri(done, args[1])),
      "range": JSON.object({
        "start": position("#{args[2]}:#{args[3]}"),
        "end": position("#{args[4]}:#{args[5]}"),
      }),
    })
    related_is(done, found, expected)
  end
end

def checks_started(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    started = entries(stderr(done)).filter do |entry|
      entry.text.include?("check started") and entry.text.include?("/#{args[1]} ")
    end

    message = "the server started #{started.size} checks of #{args[1]}; expected #{args[0]}"
    BDD.assert(done, started.size == args[0].to_i!, message)
  end
end

def hover_shows(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_shown(done, args[0], args[1], [args[2]]) end
end

def hover_shows_these(ctx: BDD.Context, args: List[String]) -> BDD.Context
  names = BDD.table(ctx).drop(1).map do |row| row[0] end
  return finished(ctx) do |done| hover_shown(done, args[0], args[1], names) end
end

def hover_shows_type(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_typed(done, args[0], args[1], args[2]) end
end

def hover_shows_declaration(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_declared(done, args[0], args[1], args[2]) end
end

def hover_shows_documentation(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_documented(done, args[0], args[1], args[2]) end
end

def hover_reads(ctx: BDD.Context, args: List[String]) -> BDD.Context
  expected = BDD.doc_string(ctx)
  return finished(ctx) do |done| hover_read(done, args[0], args[1], expected) end
end

def hovers_show_type(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| each_hover_typed(done, args) end
end

def each_hover_typed(ctx: BDD.Context, args: List[String]) -> BDD.Context
  checked = ctx
  for name in names(args[0])
    checked = hover_typed_of(checked, "hover #{name}", args[1], args[2], args[3])
  end

  return checked
end

def earlier_hovers_are_null(ctx: BDD.Context, _args: List[String]) -> BDD.Context
  return finished(ctx) do |done| earlier_are_null(done) end
end

def earlier_are_null(ctx: BDD.Context) -> BDD.Context
  no_items: List[JSON.Value] = []
  ids = JSON.list(BDD.get(ctx, "in a row").unwrap!).unwrap_or(no_items)
  checked = ctx
  for id in ids.take(ids.size - 1)
    result = reply(checked, JSON.int(id).unwrap!, "result")
    message = "expected null for request #{id}; actual #{result}"
    checked = BDD.assert(checked, result.ok? and result.unwrap!.to_s == "null", message)
  end

  return checked
end

def hover_is_fenced(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_fenced(done, args[0], args[1], args[2].to_i!) end
end

def hover_fenced(ctx: BDD.Context, line: String, column: String, width: Int) -> BDD.Context
  case hover_value(ctx, line, column)
    ok(value) ->
      fence = List.repeat("`", width).join("")
      opened = value.start_with?("#{fence}agc\n") or value.include?("\n#{fence}agc\n")
      fenced = opened and value.end_with?("\n#{fence}") and !value.end_with?("`#{fence}")
      message = "the hover at #{line}:#{column} is not fenced with #{width} backticks: #{value.inspect}"
      return BDD.assert(ctx, fenced, message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_is_cancelled(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    id = JSON.int(BDD.get(done, "hover #{args[0]}:#{args[1]}").unwrap!).unwrap!
    id_failed(done, id, "request cancelled")
  end
end

def hover_precedes_shutdown(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| answered_before_shutdown(done, "hover #{args[0]}:#{args[1]}") end
end

def answered_before_shutdown(ctx: BDD.Context, key: String) -> BDD.Context
  hover = position_of(ctx, BDD.get(ctx, key).unwrap!.to_s)
  shutdown = position_of(ctx, BDD.get(ctx, "request shutdown").unwrap!.to_s)
  message = "the answer at #{hover} is not before the shutdown at #{shutdown}"
  return BDD.assert(ctx, hover >= 0 and hover < shutdown, message)
end

def position_of(ctx: BDD.Context, id: String) -> Int
  index = 0
  for message in messages(ctx)
    if at(message, ["id"]).unwrap_or(JSON.null()).to_s == id
      return index
    end

    index += 1
  end

  return -1
end

def hover_does_not_show(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_lacks(done, args[0], args[1], args[2]) end
end

def hover_covers(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_covered(done, args) end
end

def definition_is(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| definition_found(done, args) end
end

def no_definition(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| definition_absent(done, args[0], args[1]) end
end

def symbols_are(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done| symbols_listed(done, args[0], rows) end
end

def no_symbols(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| symbols_absent(done, args[0]) end
end

def symbol_covers(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| symbol_covered(done, args) end
end

def no_hover(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| hover_absent(done, args[0], args[1]) end
end

def signature_shown(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    case result_at(done, "signature", args[0], args[1])
      ok(result) ->
        no_items: List[JSON.Value] = []
        signatures = JSON.list(at(result, ["signatures"]).unwrap_or(JSON.null())).unwrap_or(no_items)
        chosen = JSON.int(at(result, ["activeSignature"]).unwrap_or(JSON.null())).unwrap_or(0)
        active = JSON.int(at(result, ["activeParameter"]).unwrap_or(JSON.null())).unwrap_or(0)
        label = ""
        parameter = ""
        if chosen < signatures.size
          label = JSON.string(at(signatures[chosen], ["label"]).unwrap_or(JSON.null())).unwrap_or("")
          parameters = JSON.list(at(signatures[chosen], ["parameters"]).unwrap_or(JSON.null())).unwrap_or(no_items)
          if active < parameters.size
            parameter = JSON.string(at(parameters[active], ["label"]).unwrap_or(JSON.null())).unwrap_or("")
          end
        end

        found = "#{label} / #{parameter}"
        wanted = "#{args[2]} / #{args[3]}"
        BDD.assert(done, found == wanted, "expected #{wanted}; actual #{found} in #{result}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def signature_unnamed(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    case result_at(done, "signature", args[0], args[1])
      ok(result) ->
        label = ""
        signatures = JSON.list(at(result, ["signatures"]).unwrap_or(JSON.null())).unwrap_or(no_signatures())
        if signatures.size > 0
          label = JSON.string(at(signatures[0], ["label"]).unwrap_or(JSON.null())).unwrap_or("")
        end

        active = at(result, ["activeParameter"]).unwrap_or(JSON.from(0))
        shown = label == args[2] and JSON.null?(active)
        BDD.assert(done, shown, "expected #{args[2]} with no active parameter; actual #{result}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def no_signatures() -> List[JSON.Value]
  none_shown: List[JSON.Value] = []
  return none_shown
end

def no_signature_help(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    case result_at(done, "signature", args[0], args[1])
      ok(result) -> BDD.assert(done, result.to_s == "null", "expected no signature help; actual #{result}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def code_actions_are(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done|
    case result_at(done, "actions", args[0], args[1])
      ok(result) ->
        no_items: List[JSON.Value] = []
        shown = JSON.list(result).unwrap_or(no_items).map do |item| described_action(item) end
        wanted = rows.map do |row| "#{row[0]} | #{row[1]} | #{row[2]}" end
        BDD.assert(done, shown == wanted, "expected #{wanted}; actual #{shown}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def no_code_actions(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    case result_at(done, "actions", args[0], args[1])
      ok(result) ->
        empty = JSON.list(result).ok? and JSON.list(result).unwrap!.size == 0
        BDD.assert(done, empty, "expected no code actions; actual #{result}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def described_action(item: JSON.Value) -> String
  title = JSON.string(at(item, ["title"]).unwrap_or(JSON.null())).unwrap_or("")
  changes = at(item, ["edit", "changes"]).unwrap_or(JSON.null())
  no_items: List[JSON.Value] = []
  edits = no_items
  case JSON.node(changes)
    JSON.Node.Object(by_file) ->
      for file_uri in by_file.keys
        edits = edits.concat(JSON.list(by_file.get(file_uri).unwrap_or(JSON.null())).unwrap_or(no_items))
      end

    _ -> edits = no_items
  end

  if edits.size == 0
    return "#{title} |  | "
  end

  range = at(edits[0], ["range"]).unwrap_or(JSON.null())
  text = JSON.string(at(edits[0], ["newText"]).unwrap_or(JSON.null())).unwrap_or("")
  return "#{title} | #{span_text(range)} | #{text}"
end

def completion_offers(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done| completion_offered(done, args[0], args[1], rows) end
end

def completion_does_not_offer(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| completion_lacks(done, args[0], args[1], args[2]) end
end

def completion_offers_once(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| completion_once(done, args[0], args[1], args[2]) end
end

def completion_offers_nothing(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| completion_empty(done, args[0], args[1]) end
end

def completion_replaces(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| completion_replaced(done, args) end
end

def exits_with(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    code = JSON.int(BDD.get(done, "exit").unwrap!).unwrap!
    BDD.assert(done, code == args[0].to_i!, "expected exit code #{args[0]}; actual #{code}; stderr #{stderr(done)}")
  end
end

def result_at(ctx: BDD.Context, key: String, line: String, column: String) -> Result[JSON.Value]
  id = try JSON.int(try BDD.get(ctx, "#{key} #{line}:#{column}"))
  return reply(ctx, id, "result")
end

def hover_shown(ctx: BDD.Context, line: String, column: String, names: List[String]) -> BDD.Context
  case result_at(ctx, "hover", line, column)
    ok(result) ->
      contents = at(result, ["contents"]).unwrap_or(JSON.null())
      kind = JSON.string(at(contents, ["kind"]).unwrap_or(JSON.null())).unwrap_or("")
      value = JSON.string(at(contents, ["value"]).unwrap_or(JSON.null())).unwrap_or("")
      missing = names.filter do |name| !value.include?("```agc\n#{name}(") end
      shown = kind == "markdown" and missing.size == 0
      return BDD.assert(ctx, shown, "the hover at #{line}:#{column} lacks #{missing.join(", ")} in #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_value(ctx: BDD.Context, line: String, column: String) -> Result[String]
  return hover_value_of(ctx, "hover", line, column)
end

def hover_value_of(ctx: BDD.Context, key: String, line: String, column: String) -> Result[String]
  result = try result_at(ctx, key, line, column)
  if result.to_s == "null"
    return error("no hover at #{line}:#{column}")
  end

  return JSON.string(at(result, ["contents", "value"]).unwrap_or(JSON.null()))
end

def hover_typed(ctx: BDD.Context, line: String, column: String, type: String) -> BDD.Context
  return hover_typed_of(ctx, "hover", line, column, type)
end

def hover_typed_of(ctx: BDD.Context, key: String, line: String, column: String, type: String) -> BDD.Context
  case hover_value_of(ctx, key, line, column)
    ok(value) ->
      shown = value.include?(": #{type}\n```")
      message = "the hover at #{line}:#{column} does not show the type #{type} in #{value.inspect}"
      return BDD.assert(ctx, shown, message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_declared(ctx: BDD.Context, line: String, column: String, signature: String) -> BDD.Context
  case hover_value(ctx, line, column)
    ok(value) ->
      shown = value.start_with?("```agc\n#{signature}\n```\n")
      message = "the hover at #{line}:#{column} does not start with the declaration #{signature} in #{value.inspect}"
      return BDD.assert(ctx, shown, message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_documented(ctx: BDD.Context, line: String, column: String, doc: String) -> BDD.Context
  case hover_value(ctx, line, column)
    ok(value) ->
      shown = value.include?("\n\n#{doc}\n\n") or value.end_with?("\n\n#{doc}")
      message = "the hover at #{line}:#{column} does not show the documentation #{doc} in #{value.inspect}"
      return BDD.assert(ctx, shown, message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_read(ctx: BDD.Context, line: String, column: String, expected: String) -> BDD.Context
  case hover_value(ctx, line, column)
    ok(value) ->
      message = "the hover at #{line}:#{column} reads #{value.inspect}; expected #{expected.inspect}"
      return BDD.assert(ctx, value == expected, message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_lacks(ctx: BDD.Context, line: String, column: String, name: String) -> BDD.Context
  case hover_value(ctx, line, column)
    ok(value) ->
      found = value.include?("```agc\n#{name}(")
      return BDD.assert(ctx, !found, "the hover at #{line}:#{column} shows #{name} in #{value.inspect}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def definition_is_through_localhost(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| located_at(done, args, LOCALHOST) end
end

def definition_found(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return located_at(ctx, args, "")
end

def located_at(ctx: BDD.Context, args: List[String], authority: String) -> BDD.Context
  case result_at(ctx, "definition", args[0], args[1])
    ok(result) ->
      start = position("#{args[3]}:#{args[4]}")
      stop = position("#{args[5]}:#{args[6]}")
      range = JSON.object({"start": start, "end": stop})
      wanted = canonical(JSON.encode(JSON.object({"uri": JSON.from(uri(ctx, args[2], authority)), "range": range})))
      actual = canonical(JSON.encode(result))
      return BDD.assert(ctx, actual == wanted, "expected the location #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def definition_absent(ctx: BDD.Context, line: String, column: String) -> BDD.Context
  case result_at(ctx, "definition", line, column)
    ok(result) ->
      return BDD.assert(ctx, result.to_s == "null", "expected no definition at #{line}:#{column}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def symbols_listed(ctx: BDD.Context, name: String, rows: List[List[String]]) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "symbols #{name}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) ->
      no_items: List[JSON.Value] = []
      top = JSON.list(result).unwrap_or(no_items)
      listed = flattened(top, "")
      actual = JSON.encode(listed.map do |row| row.take(3) end)
      wanted = JSON.encode(rows.map do |row| row.take(3) end)
      misplaced = listed.filter do |row| row[3] != "" end
      checked = BDD.assert(ctx, misplaced.size == 0, "a name is outside its range: #{misplaced}")
      return BDD.assert(checked, actual == wanted, "expected the symbols #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def symbol_covered(ctx: BDD.Context, args: List[String]) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "symbols #{args[1]}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) ->
      no_items: List[JSON.Value] = []
      found = JSON.list(result).unwrap_or(no_items).filter do |symbol|
        JSON.string(at(symbol, ["name"]).unwrap_or(JSON.null())).unwrap_or("") == args[0]
      end

      if found.size == 0
        return BDD.assert(ctx, false, "no symbol #{args[0]} in #{result}")
      end

      actual = span_text(at(found[0], ["range"]).unwrap_or(JSON.null()))
      wanted = "#{args[2]}:#{args[3]}-#{args[4]}:#{args[5]}"
      return BDD.assert(ctx, actual == wanted, "expected the range #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def references_are(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done| references_listed(done, args[0], args[1], rows) end
end

def no_references(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| references_absent(done, args[0], args[1]) end
end

def workspace_symbols_are(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done| workspace_symbols_listed(done, args[0], rows) end
end

def no_workspace_symbols(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| workspace_symbols_absent(done, args[0]) end
end

def search_is_null(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| workspace_symbols_null(done, args[0]) end
end

def prepared_rename(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| rename_prepared(done, args) end
end

def no_prepared_rename(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    case result_at(done, "prepare", args[0], args[1])
      ok(result) ->
        BDD.assert(done, result.to_s == "null", "expected no rename at #{args[0]}:#{args[1]}; actual #{result}")
      error(e) -> BDD.assert(done, false, e.message)
    end
  end
end

def rename_edits(ctx: BDD.Context, args: List[String]) -> BDD.Context
  rows = BDD.table(ctx).drop(1)
  return finished(ctx) do |done| rename_edited(done, args, rows) end
end

def rename_refused(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| rename_failed(done, "rename", args) end
end

def prepared_rename_refused(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| rename_failed(done, "prepare", args) end
end

def rename_prepared(ctx: BDD.Context, args: List[String]) -> BDD.Context
  case result_at(ctx, "prepare", args[0], args[1])
    ok(result) ->
      covered = span_text(at(result, ["range"]).unwrap_or(JSON.null()))
      placeholder = JSON.string(at(result, ["placeholder"]).unwrap_or(JSON.null())).unwrap_or("")
      actual = "#{covered} #{placeholder}"
      wanted = "#{args[2]}:#{args[3]}-#{args[4]}:#{args[5]} #{args[6]}"
      return BDD.assert(ctx, actual == wanted, "expected the rename #{wanted}; actual #{actual} in #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def rename_edited(ctx: BDD.Context, args: List[String], rows: List[List[String]]) -> BDD.Context
  case result_at(ctx, "rename", args[0], args[1])
    ok(result) ->
      shown: List[String] = []
      case JSON.node(at(result, ["changes"]).unwrap_or(JSON.null()))
        JSON.Node.Object(changes) ->
          for file_uri in changes.keys
            shown = shown.concat(edit_rows(ctx, file_uri, changes.get(file_uri).unwrap_or(JSON.null())))
          end

        _ -> shown = shown
      end

      wanted = rows.map do |row| "#{row[0]} #{row[1]} #{row[2]}" end
      message = "expected the edits #{JSON.encode(wanted.sort)}; actual #{JSON.encode(shown.sort)}"
      return BDD.assert(ctx, JSON.encode(shown.sort) == JSON.encode(wanted.sort), message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def edit_rows(ctx: BDD.Context, file_uri: String, edits: JSON.Value) -> List[String]
  no_items: List[JSON.Value] = []
  rows: List[String] = []
  for edit in JSON.list(edits).unwrap_or(no_items)
    place = JSON.object({"uri": JSON.from(file_uri), "range": at(edit, ["range"]).unwrap_or(JSON.null())})
    text = JSON.string(at(edit, ["newText"]).unwrap_or(JSON.null())).unwrap_or("")
    rows = rows.push("#{location_row(ctx, place)} #{text}")
  end

  return rows
end

def rename_failed(ctx: BDD.Context, key: String, args: List[String]) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "#{key} #{args[0]}:#{args[1]}").unwrap!).unwrap!
  case reply(ctx, id, "error")
    ok(found) ->
      message = JSON.string(at(found, ["message"]).unwrap_or(JSON.null())).unwrap_or("")
      code = JSON.int(at(found, ["code"]).unwrap_or(JSON.null())).unwrap_or(0)
      mismatch = "expected the error -32803 with #{args[2].inspect}; actual #{code} #{message.inspect}"
      return BDD.assert(ctx, code == -32_803 and message.include?(args[2]), mismatch)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def formatting_replaces(ctx: BDD.Context, args: List[String]) -> BDD.Context
  wanted = BDD.doc_string(ctx)
  return finished(ctx) do |done| formatting_replaced(done, args[0], args[1].to_i!, args[2].to_i!, wanted) end
end

def formatting_has_no_edits(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| formatting_empty(done, args[0]) end
end

def formatting_is_null(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done| formatting_null(done, args[0]) end
end

def formatting_null(ctx: BDD.Context, name: String) -> BDD.Context
  case formatting_reply(ctx, name)
    ok(result) -> return BDD.assert(ctx, result.to_s == "null", "expected null for #{name}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def formatting_is_cancelled(ctx: BDD.Context, args: List[String]) -> BDD.Context
  return finished(ctx) do |done|
    id_failed(done, JSON.int(BDD.get(done, "format #{args[0]}").unwrap!).unwrap!, "request cancelled")
  end
end

def formatting_reply(ctx: BDD.Context, name: String) -> Result[JSON.Value]
  id = try JSON.int(try BDD.get(ctx, "format #{name}"))
  return reply(ctx, id, "result")
end

def formatting_empty(ctx: BDD.Context, name: String) -> BDD.Context
  case formatting_reply(ctx, name)
    ok(result) -> return BDD.assert(ctx, result.to_s == "[]", "expected no edits for #{name}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def formatting_replaced(ctx: BDD.Context, name: String, line: Int, character: Int, wanted: String) -> BDD.Context
  case formatting_reply(ctx, name)
    ok(result) ->
      no_items: List[JSON.Value] = []
      edits = JSON.list(result).unwrap_or(no_items)
      if edits.size != 1
        return BDD.assert(ctx, false, "expected one edit for #{name}; actual #{result}")
      end

      expected = JSON.object({
        "start": JSON.object({"line": JSON.from(0), "character": JSON.from(0)}),
        "end": JSON.object({"line": JSON.from(line), "character": JSON.from(character)}),
      })
      actual = canonical(JSON.encode(at(edits[0], ["range"]).unwrap_or(JSON.null())))
      same_range = actual == canonical(JSON.encode(expected))
      text = JSON.string(at(edits[0], ["newText"]).unwrap_or(JSON.null())).unwrap_or("")
      ranged = BDD.assert(ctx, same_range, "expected the whole document #{JSON.encode(expected)}; actual #{actual}")
      return BDD.assert(ranged, text == wanted, "expected the text #{wanted.inspect}; actual #{text.inspect}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def references_listed(ctx: BDD.Context, line: String, column: String, rows: List[List[String]]) -> BDD.Context
  case result_at(ctx, "references", line, column)
    ok(result) ->
      no_items: List[JSON.Value] = []
      shown = JSON.list(result).unwrap_or(no_items).map do |found| location_row(ctx, found) end
      actual = shown.sort
      listed = rows.map do |row| "#{row[0]} #{row[1]}" end
      wanted = listed.sort
      message = "expected the references #{JSON.encode(wanted)}; actual #{JSON.encode(actual)}"
      return BDD.assert(ctx, JSON.encode(actual) == JSON.encode(wanted), message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def references_absent(ctx: BDD.Context, line: String, column: String) -> BDD.Context
  case result_at(ctx, "references", line, column)
    ok(result) ->
      return BDD.assert(ctx, result.to_s == "null", "expected no references at #{line}:#{column}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def workspace_symbols_listed(ctx: BDD.Context, name: String, rows: List[List[String]]) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "search #{name}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) ->
      no_items: List[JSON.Value] = []
      shown = JSON.list(result).unwrap_or(no_items).map do |found| symbol_row(ctx, found) end
      actual = shown.sort
      listed = rows.map do |row| "#{row[0]} #{row[1]} #{row[2]} #{row[3]}" end
      wanted = listed.sort
      message = "expected the workspace symbols #{JSON.encode(wanted)}; actual #{JSON.encode(actual)}"
      return BDD.assert(ctx, JSON.encode(actual) == JSON.encode(wanted), message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def workspace_symbols_absent(ctx: BDD.Context, name: String) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "search #{name}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) ->
      message = "expected an empty list for #{name.inspect}; actual #{result}"
      return BDD.assert(ctx, result.to_s == "[]", message)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def workspace_symbols_null(ctx: BDD.Context, name: String) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "search #{name}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) -> return BDD.assert(ctx, result.to_s == "null", "expected null for #{name.inspect}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def location_row(ctx: BDD.Context, location: JSON.Value) -> String
  prefix = uri(ctx, "")
  found = JSON.string(at(location, ["uri"]).unwrap_or(JSON.null())).unwrap_or("")
  file = found
  if found.start_with?(prefix)
    file = found.slice(prefix.length, found.length - prefix.length)
  end

  return "#{file} #{span_text(at(location, ["range"]).unwrap_or(JSON.null()))}"
end

def symbol_row(ctx: BDD.Context, found: JSON.Value) -> String
  name = JSON.string(at(found, ["name"]).unwrap_or(JSON.null())).unwrap_or("")
  container = JSON.string(at(found, ["containerName"]).unwrap_or(JSON.null())).unwrap_or("")
  if container != ""
    name = "#{container}.#{name}"
  end

  kind = JSON.int(at(found, ["kind"]).unwrap_or(JSON.null())).unwrap_or(0)
  place = location_row(ctx, at(found, ["location"]).unwrap_or(JSON.null()))
  return "#{name} #{kind_name(kind)} #{place}"
end

def symbols_absent(ctx: BDD.Context, name: String) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "symbols #{name}").unwrap!).unwrap!
  case reply(ctx, id, "result")
    ok(result) -> return BDD.assert(ctx, result.to_s == "null", "expected no symbols; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def flattened(symbols: List[JSON.Value], parent: String) -> List[List[String]]
  rows: List[List[String]] = []
  for symbol in symbols
    name = JSON.string(at(symbol, ["name"]).unwrap_or(JSON.null())).unwrap_or("")
    qualified = name
    if parent != ""
      qualified = "#{parent}.#{name}"
    end

    kind = JSON.int(at(symbol, ["kind"]).unwrap_or(JSON.null())).unwrap_or(0)
    selection = at(symbol, ["selectionRange"]).unwrap_or(JSON.null())
    outside = ""
    if !inside?(at(symbol, ["range"]).unwrap_or(JSON.null()), selection)
      outside = "outside"
    end

    rows = rows.push([qualified, kind_name(kind), span_text(selection), outside])
    no_items: List[JSON.Value] = []
    children = JSON.list(at(symbol, ["children"]).unwrap_or(JSON.null())).unwrap_or(no_items)
    rows = rows.concat(flattened(children, qualified))
  end

  return rows
end

def kind_name(kind: Int) -> String
  for name in SYMBOL_KINDS.keys
    if SYMBOL_KINDS.get(name).unwrap_or(0) == kind
      return name
    end
  end

  return kind.to_s
end

def span_text(range: JSON.Value) -> String
  return "#{edge_text(range, "start")}-#{edge_text(range, "end")}"
end

def edge_text(range: JSON.Value, edge: String) -> String
  line = JSON.int(at(range, [edge, "line"]).unwrap_or(JSON.null())).unwrap_or(-1)
  character = JSON.int(at(range, [edge, "character"]).unwrap_or(JSON.null())).unwrap_or(-1)
  return "#{line + 1}:#{character + 1}"
end

def inside?(outer: JSON.Value, inner: JSON.Value) -> Bool
  return (
    edge_value(outer, "start") <= edge_value(inner, "start") and
    edge_value(inner, "end") <= edge_value(outer, "end")
  )
end

def edge_value(range: JSON.Value, edge: String) -> Int
  line = JSON.int(at(range, [edge, "line"]).unwrap_or(JSON.null())).unwrap_or(-1)
  character = JSON.int(at(range, [edge, "character"]).unwrap_or(JSON.null())).unwrap_or(-1)
  return line * 1_000_000 + character
end

def hover_absent(ctx: BDD.Context, line: String, column: String) -> BDD.Context
  case result_at(ctx, "hover", line, column)
    ok(result) ->
      return BDD.assert(ctx, result.to_s == "null", "expected no hover at #{line}:#{column}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def hover_covered(ctx: BDD.Context, args: List[String]) -> BDD.Context
  case result_at(ctx, "hover", args[0], args[1])
    ok(result) ->
      start = position("#{args[2]}:#{args[3]}")
      stop = position("#{args[4]}:#{args[5]}")
      wanted = canonical(JSON.encode(JSON.object({"start": start, "end": stop})))
      actual = canonical(JSON.encode(at(result, ["range"]).unwrap_or(JSON.null())))
      return BDD.assert(ctx, actual == wanted, "expected the range #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def completion_offered(ctx: BDD.Context, line: String, column: String, rows: List[List[String]]) -> BDD.Context
  case result_at(ctx, "completion", line, column)
    ok(result) ->
      no_items: List[JSON.Value] = []
      items = JSON.list(result).unwrap_or(no_items)
      missing = rows.filter do |row| !offers?(items, row) end
      return BDD.assert(ctx, missing.size == 0, "the completion at #{line}:#{column} lacks #{missing} in #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def completion_replaced(ctx: BDD.Context, args: List[String]) -> BDD.Context
  case result_at(ctx, "completion", args[1], args[2])
    ok(result) ->
      no_items: List[JSON.Value] = []
      items = JSON.list(result).unwrap_or(no_items).filter do |item|
        JSON.string(at(item, ["label"]).unwrap_or(JSON.null())).unwrap_or("") == args[0]
      end

      if items.size == 0
        return BDD.assert(ctx, false, "the completion at #{args[1]}:#{args[2]} lacks #{args[0]}")
      end

      edit = at(items[0], ["textEdit"]).unwrap_or(JSON.null())
      start = position("#{args[3]}:#{args[4]}")
      stop = position("#{args[5]}:#{args[6]}")
      range = JSON.object({"start": start, "end": stop})
      wanted = canonical(JSON.encode(JSON.object({"range": range, "newText": JSON.from(args[0])})))
      actual = canonical(JSON.encode(edit))
      return BDD.assert(ctx, actual == wanted, "expected the edit #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def completion_lacks(ctx: BDD.Context, line: String, column: String, label: String) -> BDD.Context
  case result_at(ctx, "completion", line, column)
    ok(result) ->
      found = labels(result).filter do |offered| offered == label end
      return BDD.assert(ctx, found.size == 0, "the completion at #{line}:#{column} offers #{label}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def completion_once(ctx: BDD.Context, line: String, column: String, label: String) -> BDD.Context
  case result_at(ctx, "completion", line, column)
    ok(result) ->
      count = labels(result).filter { |found| found == label }.size
      return BDD.assert(ctx, count == 1, "expected one #{label} at #{line}:#{column}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def completion_empty(ctx: BDD.Context, line: String, column: String) -> BDD.Context
  case result_at(ctx, "completion", line, column)
    ok(result) ->
      empty = JSON.list(result).ok? and labels(result).size == 0
      return BDD.assert(ctx, empty, "expected an empty list at #{line}:#{column}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def offers?(items: List[JSON.Value], row: List[String]) -> Bool
  matching = items.filter do |item| item_matches?(item, row) end
  return matching.size > 0
end

def item_matches?(item: JSON.Value, row: List[String]) -> Bool
  label = JSON.string(at(item, ["label"]).unwrap_or(JSON.null())).unwrap_or("")
  kind = JSON.int(at(item, ["kind"]).unwrap_or(JSON.null())).unwrap_or(0)
  detail = JSON.string(at(item, ["detail"]).unwrap_or(JSON.null())).unwrap_or("")
  documentation = JSON.string(at(item, ["documentation", "value"]).unwrap_or(JSON.null())).unwrap_or("")
  if label != row[0] or kind != COMPLETION_KINDS.get(row[1]).unwrap!
    return false
  end

  declared = detail.split("\n")[0].split(" ").last
  named = detail.start_with?("#{row[2]}(") or declared == row[2] or declared.start_with?("#{row[2]}[")
  return row[2] == "" or (named and documentation.length > 0)
end

def labels(result: JSON.Value) -> List[String]
  no_items: List[JSON.Value] = []
  return JSON.list(result).unwrap_or(no_items).map do |item|
    JSON.string(at(item, ["label"]).unwrap_or(JSON.null())).unwrap_or("")
  end
end

def entries(text: String) -> List[Entry]
  found: List[Entry] = []
  for line in text.split("\n")
    case entry_of(line)
      ok(entry) -> found = found.push(entry)
      error(_) -> next
    end
  end

  return found
end

def entry_of(line: String) -> Result[Entry]
  if line.start_with?("{")
    parsed = try JSON.parse(line)
    level = try JSON.string(try JSON.get(parsed, "level"))
    return ok(Entry(level: level, text: line))
  end

  words = line.split(" ")
  if words.size < 3 or LOG_TYPES.get(words[1].downcase).none?
    return error("not a log line")
  end

  return ok(Entry(level: words[1].downcase, text: line))
end

def has_line?(found: List[Entry], level: String, text: String) -> Bool
  matching = found.filter do |entry| entry.level == level and entry.text.include?(text) end
  return matching.size > 0
end

def has_level?(found: List[Entry], level: String) -> Bool
  matching = found.filter do |entry| entry.level == level end
  return matching.size > 0
end

def only_json(ctx: BDD.Context, text: String) -> BDD.Context
  lines = text.split("\n").filter do |line| line.strip.length > 0 end
  for line in lines
    if !JSON.parse(line).ok?
      return BDD.assert(ctx, false, "not a JSON line: #{line.inspect}")
    end
  end

  return BDD.assert(ctx, lines.size > 0, "no lines in #{text.inspect}")
end

def log_messages(ctx: BDD.Context) -> List[JSON.Value]
  return messages(ctx).filter do |message|
    at(message, ["method"]).unwrap_or(JSON.null()).to_s == JSON.from(LOG_MESSAGE).to_s
  end
end

def logged_to_editor?(ctx: BDD.Context, level: String, text: String) -> Bool
  wanted = LOG_TYPES.get(level).unwrap!
  matching = log_messages(ctx).filter do |message|
    kind = JSON.int(at(message, ["params", "type"]).unwrap_or(JSON.null())).unwrap_or(0)
    shown = JSON.string(at(message, ["params", "message"]).unwrap_or(JSON.null())).unwrap_or("")
    kind == wanted and shown.include?(text)
  end

  return matching.size > 0
end

def related_is(ctx: BDD.Context, found: JSON.Value, expected: JSON.Value) -> BDD.Context
  no_items: List[JSON.Value] = []
  entries = JSON.list(at(found, ["relatedInformation"]).unwrap_or(JSON.null())).unwrap_or(no_items)
  if entries.size != 1
    return BDD.assert(ctx, false, "expected one related location in #{found}")
  end

  location = at(entries[0], ["location"]).unwrap_or(JSON.null())
  actual = canonical(JSON.encode(location))
  wanted = canonical(JSON.encode(expected))
  message = JSON.string(at(entries[0], ["message"]).unwrap_or(JSON.null())).unwrap_or("")
  if message == ""
    return BDD.assert(ctx, false, "the related location of #{found} has no message")
  end

  return BDD.assert(ctx, actual == wanted, "expected the location #{wanted}; actual #{actual}")
end

def answered_within(ctx: BDD.Context, method: String, limit: Int) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "request #{method}").unwrap!).unwrap!
  arrivals = JSON.list(BDD.get(ctx, "arrivals").unwrap!).unwrap!
  sent = JSON.int(at(BDD.get(ctx, "sent").unwrap!, [id.to_s]).unwrap!).unwrap!
  index = 0
  for message in messages(ctx)
    if at(message, ["id"]).unwrap_or(JSON.null()).to_s == id.to_s
      waited = JSON.int(arrivals[index]).unwrap! - sent
      return BDD.assert(ctx, waited <= limit, "the answer to #{method} took #{waited} ms; limit #{limit} ms")
    end

    index += 1
  end

  return BDD.assert(ctx, false, "no answer to #{method} among #{JSON.array(messages(ctx))}")
end

def nothing_more(ctx: BDD.Context, target: String) -> BDD.Context
  seen = JSON.int(BDD.get(ctx, "seen #{target}").unwrap_or(JSON.from(0))).unwrap!
  lists = published(ctx, target)
  return BDD.assert(ctx, seen == lists.size, "#{target} got #{lists.size - seen} more publishes: #{lists}")
end

def answer_is(ctx: BDD.Context, id: Int, expected: String) -> BDD.Context
  case reply(ctx, id, "result")
    ok(result) -> return BDD.assert(ctx, result.to_s == expected, "expected #{expected}; actual #{result}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def encoding_is(ctx: BDD.Context, expected: String) -> BDD.Context
  case reply(ctx, 1, "result")
    ok(result) ->
      actual = at(result, ["capabilities", "positionEncoding"]).unwrap_or(JSON.null()).to_s
      wanted = JSON.from(expected).to_s
      return BDD.assert(ctx, actual == wanted, "expected #{wanted}; actual #{actual}")
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def request_failed(ctx: BDD.Context, method: String, name: String) -> BDD.Context
  return id_failed(ctx, JSON.int(BDD.get(ctx, "request #{method}").unwrap!).unwrap!, name)
end

def id_failed(ctx: BDD.Context, id: Int, name: String) -> BDD.Context
  case reply(ctx, id, "error")
    ok(found) -> return expect_error(ctx, found, name)
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def reported(ctx: BDD.Context, name: String) -> BDD.Context
  for message in messages(ctx)
    case at(message, ["error"])
      ok(found) ->
        if at(message, ["id"]).unwrap_or(JSON.from(0)).to_s == "null"
          return expect_error(ctx, found, name)
        end

      error(_) -> next
    end
  end

  return BDD.assert(ctx, false, "no error without an id among #{JSON.array(messages(ctx))}")
end

def initialize(ctx: BDD.Context, capabilities: JSON.Value) -> BDD.Context
  params: Map[String, JSON.Value] = {"capabilities": capabilities}
  options: Map[String, JSON.Value] = {}
  for pair in [["asked log level", "logLevel"], ["asked client log level", "clientLogLevel"]]
    case BDD.get(ctx, pair[0])
      ok(level) -> options = options.put(pair[1], level)
      error(_) -> next
    end
  end

  if options.size > 0
    params = params.put("initializationOptions", JSON.object(options))
  end

  return request(ctx, "initialize", JSON.object(workspace_params(ctx, params)))
end

def workspace_params(ctx: BDD.Context, params: Map[String, JSON.Value]) -> Map[String, JSON.Value]
  case BDD.get(ctx, "workspace")
    ok(offered) ->
      root = file_uri(folder(ctx), "")
      case JSON.string(offered).unwrap_or("")
        "workspace folders" ->
          entry = JSON.object({"uri": JSON.from(root), "name": JSON.from("workspace")})
          return params.put("workspaceFolders", JSON.array([entry]))
        "root URI" -> return params.put("rootUri", JSON.from(root))
        "root path" -> return params.put("rootPath", JSON.from(folder(ctx)))
        "root path of a Windows drive" -> return params.put("rootPath", JSON.from(WINDOWS_ROOT))
        _ -> return params
      end

    error(_) -> return params
  end
end

def request(ctx: BDD.Context, method: String, params: JSON.Value) -> BDD.Context
  id = JSON.int(BDD.get(ctx, "next_id").unwrap_or(JSON.from(1))).unwrap!
  tracked = BDD.set(ctx, "request #{method}", JSON.from(id))
  counted = BDD.set(tracked, "next_id", JSON.from(id + 1))
  body: Map[String, JSON.Value] = {
    "jsonrpc": JSON.from("2.0"),
    "id": JSON.from(id),
    "method": JSON.from(method),
    "params": params,
  }
  return send(counted, JSON.encode(body))
end

def notify(ctx: BDD.Context, method: String, params: JSON.Value) -> BDD.Context
  body: Map[String, JSON.Value] = {"jsonrpc": JSON.from("2.0"), "method": JSON.from(method), "params": params}
  return send(ctx, JSON.encode(body))
end

def send(ctx: BDD.Context, body: String) -> BDD.Context
  return add(ctx, JSON.object({"kind": JSON.from("send"), "body": JSON.from(body)}))
end

def add(ctx: BDD.Context, action: JSON.Value) -> BDD.Context
  no_items: List[JSON.Value] = []
  actions = JSON.list(BDD.get(ctx, "script").unwrap_or(JSON.array(no_items))).unwrap!
  return BDD.set(ctx, "script", JSON.array(actions.push(action)))
end

def finished(ctx: BDD.Context, check: Fn[BDD.Context, BDD.Context]) -> BDD.Context
  if BDD.get(ctx, "messages").ok?
    return check.call(ctx)
  end

  no_items: List[JSON.Value] = []
  base = ctx
  if !BDD.get(ctx, "ended").ok?
    base = notify(request(ctx, "shutdown", JSON.null()), "exit", JSON.null())
  end

  actions = JSON.list(BDD.get(base, "script").unwrap_or(JSON.array(no_items))).unwrap!
  recorded = record(base, run(base, actions))
  if !BDD.get(recorded, "messages").ok?
    return recorded
  end

  return check.call(recorded)
end

def record(ctx: BDD.Context, ran: Result[Session]) -> BDD.Context
  case ran
    ok(done) ->
      with_messages = BDD.set(ctx, "messages", JSON.array(done.messages))
      with_arrivals = BDD.set(with_messages, "arrivals", JSON.array(done.arrivals.map do |ms| JSON.from(ms) end))
      with_sent = BDD.set(with_arrivals, "sent", JSON.object(done.sent))
      with_exit = BDD.set(with_sent, "exit", JSON.from(done.exit_code))
      with_stderr = BDD.set(with_exit, "stderr", JSON.from(done.stderr))
      return BDD.set(with_stderr, "log", JSON.from(done.log))
    error(e) -> return BDD.assert(ctx, false, e.message)
  end
end

def next_publish(ctx: BDD.Context, target: String, expected: JSON.Value) -> BDD.Context
  return finished(ctx) do |done| publish_is(done, target, expected) end
end

def publish_is(ctx: BDD.Context, target: String, expected: JSON.Value) -> BDD.Context
  key = "seen #{target}"
  seen = JSON.int(BDD.get(ctx, key).unwrap_or(JSON.from(0))).unwrap!
  lists = published(ctx, target)
  if seen >= lists.size
    return BDD.assert(ctx, false, "#{target} got #{lists.size} publishes, expected one more; stderr #{stderr(ctx)}")
  end

  actual = canonical(JSON.encode(JSON.array(lists[seen].map do |found| without_message(found) end)))
  wanted = canonical(JSON.encode(expected))
  counted = BDD.set(ctx, key, JSON.from(seen + 1))
  return BDD.assert(counted, actual == wanted, "expected #{wanted}; actual #{actual}")
end

def last_message(ctx: BDD.Context, name: String, check: Fn[BDD.Context, String, BDD.Context]) -> BDD.Context
  return last_diagnostic(ctx, name) do |done, found|
    check.call(done, JSON.string(at(found, ["message"]).unwrap!).unwrap!)
  end
end

def last_diagnostic(ctx: BDD.Context, name: String, check: Fn[BDD.Context, JSON.Value, BDD.Context]) -> BDD.Context
  return finished(ctx) do |done| diagnostic_of(done, name, check) end
end

def nothing_published(ctx: BDD.Context) -> BDD.Context
  for message in messages(ctx)
    if at(message, ["method"]).unwrap_or(JSON.null()).to_s == JSON.from(PUBLISH).to_s
      return BDD.assert(ctx, false, "unexpected publish #{message}")
    end
  end

  return BDD.assert(ctx, true, "")
end

def diagnostic_of(ctx: BDD.Context, name: String, check: Fn[BDD.Context, JSON.Value, BDD.Context]) -> BDD.Context
  lists = published(ctx, uri(ctx, name))
  if lists.size == 0 or lists[lists.size - 1].size == 0
    return BDD.assert(ctx, false, "#{name} has no diagnostic")
  end

  return check.call(ctx, lists[lists.size - 1][0])
end

def published(ctx: BDD.Context, sent: String) -> List[List[JSON.Value]]
  target = JSON.from(sent).to_s
  lists: List[List[JSON.Value]] = []
  for message in messages(ctx)
    method = at(message, ["method"]).unwrap_or(JSON.null()).to_s
    if method == JSON.from(PUBLISH).to_s and at(message, ["params", "uri"]).unwrap_or(JSON.null()).to_s == target
      lists = lists.push(JSON.list(at(message, ["params", "diagnostics"]).unwrap!).unwrap!)
    end
  end

  return lists
end

def expected_diagnostic(row: List[String]) -> JSON.Value
  edges = row[0].split("-")
  return JSON.object({
    "range": JSON.object({"start": position(edges[0]), "end": position(edges[1])}),
    "severity": JSON.from(SEVERITIES.get(row[1]).unwrap!),
    "code": JSON.from(row[2]),
    "source": JSON.from("agentica"),
  })
end

def position(text: String) -> JSON.Value
  parts = text.split(":")
  return JSON.object({
    "line": JSON.from(parts[0].to_i! - 1),
    "character": JSON.from(parts[1].to_i! - 1),
  })
end

def without_message(found: JSON.Value) -> JSON.Value
  fields: Map[String, JSON.Value] = {}
  for key in ["range", "severity", "code", "source"]
    case JSON.get(found, key)
      ok(value) -> fields = fields.put(key, value)
      error(_) -> next
    end
  end

  return JSON.object(fields)
end

def expect_error(ctx: BDD.Context, found: JSON.Value, name: String) -> BDD.Context
  expected = ERROR_CODES.get(name).unwrap!.to_s
  actual = at(found, ["code"]).unwrap_or(JSON.null()).to_s
  return BDD.assert(ctx, actual == expected, "expected the error #{name} (#{expected}); actual #{found}")
end

def run(ctx: BDD.Context, actions: List[JSON.Value]) -> Result[Session]
  dir = folder(ctx)
  no_items: List[JSON.Value] = []
  extra = JSON.list(BDD.get(ctx, "arguments").unwrap_or(JSON.array(no_items))).unwrap!
  words = extra.map do |word| JSON.string(word).unwrap! end
  log_path = ""
  log_file = JSON.string(BDD.get(ctx, "log file").unwrap_or(JSON.from(""))).unwrap_or("")
  if log_file != ""
    log_path = file_path(ctx, log_file)
    words = words.concat(["--log-file", log_path])
  end

  arguments = ["AGC_LSP_CACHE=#{specs_cache()}", launcher_of(ctx)].concat(words)
  start_in = "."
  if BDD.get(ctx, "start in").ok?
    start_in = dir
  end

  ran = session(dir, start_in, "env", arguments, actions, wait_ms(ctx))
  log = ""
  if log_path != ""
    log = File.read_text(log_path, TIMEOUT_MS).unwrap_or("")
  end

  if dir != ""
    _ = Path.remove(dir, TIMEOUT_MS)
  end

  case ran
    ok(done) -> return ok(done.with(log: log))
    error(message) -> return error(message)
  end
end

def wait_ms(ctx: BDD.Context) -> Int
  if BDD.get(ctx, "heavy").ok?
    return HEAVY_TIMEOUT_MS
  end

  return TIMEOUT_MS
end

def launcher_of(ctx: BDD.Context) -> String
  chosen = JSON.string(BDD.get(ctx, "launcher").unwrap_or(JSON.from(""))).unwrap_or("")
  if chosen != ""
    return chosen
  end

  return Path.real(LAUNCHER).unwrap!
end

def specs_cache() -> String
  return Path.join([temp_folder(), SPECS_CACHE]).unwrap!
end

def temp_folder() -> String
  for name in TEMP_VARIABLES
    value = System.env(name).unwrap_or("")
    if value != ""
      return value
    end
  end

  return "/tmp"
end

def session(
  dir: String,
  start_in: String,
  command: String,
  arguments: List[String],
  actions: List[JSON.Value],
  wait_ms: Int,
) -> Result[Session]
  server = try Process.spawn_captured(command, arguments, Process.Options(timeout_ms: wait_ms, chdir: start_in))
  received: List[JSON.Value] = []
  arrivals: List[Int] = []
  sent: Map[String, JSON.Value] = {}
  for action in actions
    sent = noted(sent, action)
    heard = try perform(server, dir, action, wait_ms)
    received = received.concat(heard.messages)
    arrivals = arrivals.concat(heard.arrivals)
  end

  try Process.close_stdin(server, wait_ms)
  rest = try read_rest(server, wait_ms)
  exit_code = try Process.wait(server, wait_ms)
  output = try Process.output(server, wait_ms)
  return ok(Session(
    messages: received.concat(rest.messages),
    arrivals: arrivals.concat(rest.arrivals),
    sent: sent,
    exit_code: exit_code,
    stderr: output.stderr,
    log: "",
  ))
end

def noted(sent: Map[String, JSON.Value], action: JSON.Value) -> Map[String, JSON.Value]
  kind = JSON.string(JSON.get(action, "kind").unwrap_or(JSON.null())).unwrap_or("")
  if kind != "send"
    return sent
  end

  body = JSON.parse(JSON.string(JSON.get(action, "body").unwrap_or(JSON.null())).unwrap_or("")).unwrap_or(JSON.null())
  case JSON.get(body, "id")
    ok(id) -> return sent.put(id.to_s, JSON.from(Time.now_ms()))
    error(_) -> return sent
  end
end

def perform(server: Process, dir: String, action: JSON.Value, wait_ms: Int) -> Result[Heard]
  kind = try JSON.string(try JSON.get(action, "kind"))
  case kind
    "send" ->
      body = try JSON.string(try JSON.get(action, "body"))
      try send_in_pieces(server, frame(body), wait_ms)
      return ok(nothing_heard())
    "raw" ->
      try Process.send(server, try JSON.string(try JSON.get(action, "body")), wait_ms)
      return ok(nothing_heard())
    "await" -> return read_until_diagnostics(server, awaited(action), wait_ms)
    "replies" -> return read_until_replies(server, try JSON.list(try JSON.get(action, "ids")), wait_ms)
    "log" -> return read_until_log(server, try JSON.string(try JSON.get(action, "text")), wait_ms)
    "pause" ->
      Task.sleep(try JSON.int(try JSON.get(action, "ms")))
      return ok(nothing_heard())
    "formatter pid" -> return formatter_pid(dir)
    "write" ->
      path = try Path.join([dir, try JSON.string(try JSON.get(action, "name"))])
      try File.write_text(path, try JSON.string(try JSON.get(action, "text")), TIMEOUT_MS)
      return ok(nothing_heard())
    _ -> return error("unknown action #{kind}")
  end
end

def send_in_pieces(server: Process, text: String, wait_ms: Int) -> Result[Void]
  chars = text.length
  start = 0
  while start < chars
    count = PIECE_CHARS
    if start + count > chars
      count = chars - start
    end

    try Process.send(server, text.slice(start, count), wait_ms)
    start += count
  end

  return ok()
end

def nothing_heard() -> Heard
  return Heard(messages: [], arrivals: [])
end

## Returns the URIs an await action names, as JSON text; none means any one publish ends the wait.
def awaited(action: JSON.Value) -> List[String]
  no_items: List[JSON.Value] = []
  listed = JSON.list(JSON.get(action, "uris").unwrap_or(JSON.array(no_items))).unwrap_or(no_items)
  return listed.map do |target| target.to_s end
end

def read_until_diagnostics(server: Process, uris: List[String], wait_ms: Int) -> Result[Heard]
  received: List[JSON.Value] = []
  arrivals: List[Int] = []
  waiting = uris
  while true
    line = Process.read_line(server, wait_ms)
    if !line.ok? and waiting.size > 0
      return error("no diagnostics for #{waiting.join(", ")} within #{wait_ms} ms: #{line.message}")
    end

    message = try read_body(server, try line, wait_ms)
    received = received.push(message)
    arrivals = arrivals.push(Time.now_ms())
    if at(message, ["method"]).unwrap_or(JSON.null()).to_s == JSON.from(PUBLISH).to_s
      published_uri = at(message, ["params", "uri"]).unwrap_or(JSON.null()).to_s
      waiting = waiting.filter do |target| target != published_uri end
      if waiting.size == 0
        return ok(Heard(messages: received, arrivals: arrivals))
      end
    end
  end

  return ok(Heard(messages: received, arrivals: arrivals))
end

def read_until_replies(server: Process, ids: List[JSON.Value], wait_ms: Int) -> Result[Heard]
  received: List[JSON.Value] = []
  arrivals: List[Int] = []
  waiting = ids.map do |id| id.to_s end
  while waiting.size > 0
    message = try read_body(server, try Process.read_line(server, wait_ms), wait_ms)
    received = received.push(message)
    arrivals = arrivals.push(Time.now_ms())
    answered = at(message, ["result"]).ok? or at(message, ["error"]).ok?
    sender = at(message, ["id"]).unwrap_or(JSON.null()).to_s
    if answered
      waiting = waiting.filter do |id| id != sender end
    end
  end

  return ok(Heard(messages: received, arrivals: arrivals))
end

def read_until_log(server: Process, text: String, wait_ms: Int) -> Result[Heard]
  received: List[JSON.Value] = []
  arrivals: List[Int] = []
  while true
    message = try read_body(server, try Process.read_line(server, wait_ms), wait_ms)
    received = received.push(message)
    arrivals = arrivals.push(Time.now_ms())
    shown = JSON.string(at(message, ["params", "message"]).unwrap_or(JSON.null())).unwrap_or("")
    if at(message, ["method"]).unwrap_or(JSON.null()).to_s == JSON.from(LOG_MESSAGE).to_s and shown.include?(text)
      return ok(Heard(messages: received, arrivals: arrivals))
    end
  end

  return ok(Heard(messages: received, arrivals: arrivals))
end

def read_rest(server: Process, wait_ms: Int) -> Result[Heard]
  received: List[JSON.Value] = []
  arrivals: List[Int] = []
  while true
    header = Process.read_line(server, wait_ms)
    if !header.ok?
      return ok(Heard(messages: received, arrivals: arrivals))
    end

    received = received.push(try read_body(server, header.unwrap!, wait_ms))
    arrivals = arrivals.push(Time.now_ms())
  end

  return ok(Heard(messages: received, arrivals: arrivals))
end

def read_body(server: Process, header: String, wait_ms: Int) -> Result[JSON.Value]
  prefix = "Content-Length: "
  if !header.start_with?(prefix)
    return error("expected a Content-Length header; got #{header.inspect}")
  end

  length = try header.slice(prefix.length, header.length - prefix.length).to_i
  blank = try Process.read_line(server, wait_ms)
  if blank != ""
    return error("expected a blank line after the header; got #{blank.inspect}")
  end

  parts: List[Bytes] = []
  left = length
  while left > 0
    count = left
    if count > READ_BYTES
      count = READ_BYTES
    end

    parts = parts.push(try Process.read_bytes(server, count, wait_ms))
    left -= count
  end

  return JSON.parse(try String.from_bytes(Bytes.concat(parts)))
end

def link(target: String, path: String) -> Result[Void]
  linker = try Process.spawn_captured("ln", ["-s", target, path], Process.Options(timeout_ms: TIMEOUT_MS, chdir: "."))
  status = try Process.wait(linker, TIMEOUT_MS)
  if status != 0
    return error("ln exited with status #{status}")
  end

  return ok()
end

def frame(body: String) -> String
  return "Content-Length: #{body.bytes.size}\r\n\r\n#{body}"
end

def canonical(text: String) -> String
  return JSON.parse(text).unwrap!.to_s
end

def reply(ctx: BDD.Context, id: Int, field: String) -> Result[JSON.Value]
  for message in messages(ctx)
    if at(message, ["id"]).unwrap_or(JSON.null()).to_s == id.to_s
      return JSON.get(message, field)
    end
  end

  return error("no reply to request #{id} among #{JSON.array(messages(ctx))}; stderr #{stderr(ctx)}")
end

def at(value: JSON.Value, keys: List[String]) -> Result[JSON.Value]
  found = value
  for key in keys
    found = try JSON.get(found, key)
  end

  return ok(found)
end

def with_folder(ctx: BDD.Context) -> BDD.Context
  if BDD.get(ctx, "dir").ok?
    return ctx
  end

  path = Path.join([temp_folder(), "agc-lsp-#{Time.now_ms()}-#{Random.int(0, 999_999_999)}"]).unwrap!
  made = Dir.mkdir_private(path, TIMEOUT_MS)
  if !made.ok?
    return BDD.assert(ctx, false, "cannot make #{path}: #{made.message}")
  end

  real = Path.real(path).unwrap!.replace("\\", "/")
  stray = manifest_above(real)
  if stray != ""
    _ = Path.remove(real, TIMEOUT_MS)
    message = (
      "#{stray} exists above the scenario folder #{real}: " +
      "agentica reads it for every file there; remove it to run the specs"
    )
    return BDD.assert(ctx, false, message)
  end

  return BDD.set(ctx, "dir", JSON.from(real))
end

def manifest_above(path: String) -> String
  parent = parent_of(path)
  while true
    candidate = Path.join([parent, MANIFEST]).unwrap!
    if File.stat(candidate, TIMEOUT_MS).ok?
      return candidate
    end

    if parent == "/"
      return ""
    end

    parent = parent_of(parent)
  end

  return ""
end

def parent_of(path: String) -> String
  parts = path.split("/")
  if parts.size <= 2
    return "/"
  end

  return parts.take(parts.size - 1).join("/")
end

def folder(ctx: BDD.Context) -> String
  return JSON.string(BDD.get(ctx, "dir").unwrap_or(JSON.from(""))).unwrap!
end

def file_path(ctx: BDD.Context, name: String) -> String
  return Path.join([folder(ctx), name]).unwrap!
end

def uri(ctx: BDD.Context, name: String, authority: String = "") -> String
  if name.length > 1 and name.at(1) == ":"
    return file_uri(name, authority)
  end

  return file_uri("#{folder(ctx)}/#{name}", authority)
end

def file_uri(path: String, authority: String) -> String
  rooted = path
  if path.length > 1 and path.at(1) == ":"
    rooted = "/#{path.slice(0, 1).downcase}#{path.slice(1, path.length - 1)}"
  end

  return "file://#{authority}#{encoded(rooted)}"
end

def encoded(path: String) -> String
  parts: List[String] = []
  for char in path.split("")
    if char == " " or char == "%" or char == "#" or char == "?" or String.code(char) >= ASCII_LIMIT
      for byte in char.bytes
        parts = parts.push("%#{HEX_DIGITS.at(byte / 16)}#{HEX_DIGITS.at(byte % 16)}")
      end
    else
      parts = parts.push(char)
    end
  end

  return parts.join("")
end

def messages(ctx: BDD.Context) -> List[JSON.Value]
  return JSON.list(BDD.get(ctx, "messages").unwrap!).unwrap!
end

def log_text(ctx: BDD.Context) -> String
  return JSON.string(BDD.get(ctx, "log").unwrap_or(JSON.from(""))).unwrap!
end

def stderr(ctx: BDD.Context) -> String
  return JSON.string(BDD.get(ctx, "stderr").unwrap_or(JSON.from(""))).unwrap!
end
