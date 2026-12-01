import gleam/string

pub fn not_empty(s: String) -> Bool {
  !string.is_empty(s)
}
