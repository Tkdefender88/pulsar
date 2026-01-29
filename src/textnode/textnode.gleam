pub type TextType {
  Text(text: String)
  Bold(text: String)
  Italic(text: String)
  Code(code: String)
  Link(anchor: String, url: String)
  Image(alt: String, url: String)
}

pub type TextNode {
  TextNode(text: String, text_type: TextType, url: String)
}

pub fn text_node_to_string(text_node: TextNode) -> String {
  case text_node {
    TextNode(text, text_type, url) -> {
      "TextNode(" <> text <> ", " <> text_type_to_string(text_type) <> ", " <> url <> ")"
    }
  }
}

pub fn text_type_to_string(text_type: TextType) -> String {
  case text_type {
    Text(_) -> "Text()"
    Bold(_) -> "Bold()"
    Italic(_) -> "Italic()"
    Code(_) -> "Code()"
    Link(_, _) -> "Link()"
    Image(_, _) -> "Image()"
  }
}

