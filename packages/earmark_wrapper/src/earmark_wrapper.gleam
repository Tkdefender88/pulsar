/// Result type for Earmark markdown processing
/// Represents either success with HTML and warnings, or failure with errors
pub type EarmarkResult {
  Ok(html: String, warnings: List(String))
  Error(errors: List(String))
}

/// Convert markdown string to HTML using Earmark
/// Returns Ok with HTML content and any warnings, or Error with error messages
@external(erlang, "Elixir.Earmark", "as_html")
pub fn as_html(markdown: String) -> EarmarkResult
