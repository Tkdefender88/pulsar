import app/context.{type Context}
import gleam/option
import gleam/string
import wisp.{type Request, type Response}

pub fn handle_request(req: Request, ctx: Context) -> Response {
  use req <- middleware(req, ctx)

  case wisp.path_segments(req) {
    [] ->
      wisp.ok()
      |> wisp.set_header("content-type", "text/html; charset=utf-8")
      |> wisp.set_body(wisp.File(ctx.static_dir <> "/index.html", 0, option.None))
    _ ->
      wisp.ok()
      |> wisp.set_header("content-type", "text/html; charset=utf-8")
      |> wisp.set_body(wisp.File(
        ctx.static_dir <> "/" <> request_path(req) <> "/index.html",
        0,
        option.None,
      ))
  }
}

fn request_path(req: Request) -> String {
  wisp.path_segments(req)
  |> string.join("/")
}

fn middleware(
  req: Request,
  ctx: Context,
  next: fn(Request) -> Response,
) -> Response {
  let req = wisp.method_override(req)
  use <- wisp.log_request(req)
  use <- wisp.rescue_crashes
  use req <- wisp.handle_head(req)
  use req <- wisp.csrf_known_header_protection(req)
  use <- wisp.serve_static(req, under: "/", from: ctx.static_dir)
  next(req)
}
