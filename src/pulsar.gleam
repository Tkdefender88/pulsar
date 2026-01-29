import gleam/io
import gleam/string
import earmark_wrapper as em
import glint
import argv

fn hello() -> glint.Command(Nil) {
  use <- glint.command_help("Prints Hello!")
  use _, args, _ <- glint.command()

  let name = case args {
    [] -> "world"
    [name, ..] -> name
  }

  io.println("Hello, " <> name <> "!")
}

fn serve() -> glint.Command(Nil) {
  use <- glint.command_help("Serves the static site")
  use _, _, _ <- glint.command()
  io.println("Serving...")
}

fn build() -> glint.Command(Nil) {
  use <- glint.command_help("Builds the static site from markdown")
  use _, _, _ <- glint.command()

  case em.as_html("# Hello, world!") {
    em.Ok(html, _) -> io.println(html)
    em.Error(errors) -> io.println("Error: " <> errors |> string.join(", "))
  }

  io.println("Building...")
}

pub fn main() -> Nil {
  glint.new()
  |> glint.with_name("pulsar")
  |> glint.pretty_help(glint.default_pretty_help())
  |> glint.add(at: [], do: hello())
  |> glint.add(at: ["serve"], do: serve())
  |> glint.add(at: ["build"], do: build())
  |> glint.run(argv.load().arguments)
}

