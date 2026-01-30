import earmark_wrapper as em
import filepath
import gleam/list
import gleam/result
import gleam/string
import simplifile

const template_html = "<!doctype html>
<html>
  <head>
    <meta charset=\"utf-8\" />
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\" />
    <title>{{ Title }}</title>
    <link href=\"/index.css\" rel=\"stylesheet\" />
  </head>

  <body>
    <article>
    {{ Content }}
    </article>
  </body>
</html>
"

fn strip_content(path: String) -> String {
  let lines = filepath.split(path)
  case lines {
    [".", "content", ..rest] -> string.join(rest, "/")
    _ -> path
  }
}

pub fn build_static_site(
  src_dir: String,
  dest_dir: String,
) -> Result(Nil, String) {
  use files <- result.try(read_md_files(src_dir))
  use converted_files <- result.try(convert_md_files(files))
  write_html_files(converted_files, dest_dir)
}

fn read_md_files(dir: String) -> Result(List(#(String, String)), String) {
  use file_names <- result.try(
    simplifile.get_files(dir)
    |> result.map_error(fn(err) {
      "could not get files: " <> string.inspect(err)
    }),
  )

  let md_files =
    list.filter(file_names, fn(file_name) { string.ends_with(file_name, ".md") })

  md_files
  |> list.try_map(fn(file_name) {
    use content <- result.try(
      simplifile.read(file_name)
      |> result.map_error(fn(err) {
        "error reading " <> file_name <> ": " <> string.inspect(err)
      }),
    )
    Ok(#(strip_content(file_name), content))
  })
}

fn convert_md_files(
  files: List(#(String, String)),
) -> Result(List(#(String, String)), String) {
  let html_names =
    files
    |> list.map(fn(file) { file.0 |> string.replace(".md", ".html") })

  let html_contents =
    files
    |> list.try_map(fn(file) { build_html_doc(file.1) })

  case html_contents {
    Ok(contents) -> Ok(list.zip(html_names, contents))
    Error(err) -> Error("error converting markdown files: " <> err)
  }
}

fn write_html_files(
  files: List(#(String, String)),
  destination: String,
) -> Result(Nil, String) {
  case files {
    [] -> Ok(Nil)
    [file, ..rest] -> {
      use _ <- result.try(write_html_file(file, destination))
      write_html_files(rest, destination)
    }
  }
}

fn write_html_file(
  file: #(String, String),
  destination: String,
) -> Result(Nil, String) {
  let #(file_name, contents) = file
  let file_path = filepath.join(destination, file_name)
  let directory = filepath.directory_name(file_path)
  use _ <- result.try(
    simplifile.create_directory_all(directory)
    |> result.map_error(fn(err) {
      "failed to create directory: " <> directory <> ": " <> string.inspect(err)
    }),
  )
  use _ <- result.try(
    simplifile.create_file(file_path)
    |> result.map_error(fn(err) {
      "failed to create file: " <> file_path <> ": " <> string.inspect(err)
    }),
  )
  simplifile.write(file_path, contents)
  |> result.map_error(fn(err) {
    "failed to write file: " <> file_path <> ": " <> string.inspect(err)
  })
}

fn extract_title(
  markdown: String,
  cb: fn(String) -> Result(String, String),
) -> Result(String, String) {
  let lines = string.split(markdown, "\n")

  case lines {
    ["#" <> title, ..] -> cb(title |> string.trim())
    _ -> Error("could not find title")
  }
}

fn build_html_doc(markdown: String) -> Result(String, String) {
  use title <- extract_title(markdown)
  use html <- result.try(
    em.as_html(markdown)
    |> from_earmark_result()
    |> result.map_error(fn(err) {
      "failed to convert markdown: " <> string.inspect(err)
    }),
  )

  let rendered =
    template_html
    |> string.replace("{{ Title }}", title)
    |> string.replace("{{ Content }}", html)

  Ok(rendered)
}

fn from_earmark_result(
  earmark_result: em.EarmarkResult,
) -> Result(String, String) {
  case earmark_result {
    em.Ok(html, _) -> Ok(html)
    em.Error(err) -> Error(string.join(err, ", "))
  }
}
