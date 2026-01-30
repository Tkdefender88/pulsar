import app/context.{Context}
import app/converter/converter
import app/static_directory.{copy_contents, static_directory}
import app/web/router
import argv
import gleam/erlang/process
import gleam/io
import gleam/result
import gleam/string
import glint
import mist
import wisp
import wisp/wisp_mist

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

  let secret_key_base = wisp.random_string(64)
  let ctx = Context(static_dir: static_directory())
  let handler = router.handle_request(_, ctx)

  let assert Ok(_) =
    wisp_mist.handler(handler, secret_key_base)
    |> mist.new()
    |> mist.port(8181)
    |> mist.start

  process.sleep_forever()
}

fn build() -> glint.Command(Nil) {
  use <- glint.command_help("Builds the static site from markdown")
  use _, _, _ <- glint.command()
  case build_site() {
    Ok(_) -> io.println("Build complete!")
    Error(err) -> io.println("Build failed: " <> err)
  }
}

fn build_site() -> Result(Nil, String) {
  use _ <- result.try(
    copy_contents("./static", "./public")
    |> result.map_error(fn(err) {
      "failed to copy contents" <> string.inspect(err)
    }),
  )
  use _ <- result.try(converter.build_static_site("./content", "./public"))
  Ok(Nil)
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
