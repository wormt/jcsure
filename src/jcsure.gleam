import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import gleam/string_tree
import splitter

pub type EncodeError {
  DuplicateProperty(name: String)
  IntegerOutOfRange(value: Int)
}

pub type Json {
  Null
  Boolean(Bool)
  Integer(Int)
  Number(Float)
  Text(String)
  Array(List(Json))
  Object(List(#(String, Json)))
}

const max_safe_integer = 9_007_199_254_740_991

const min_safe_integer = -9_007_199_254_740_991

// RFC 7493 2.2, RFC 8785 Appendix B Note 1: safe IEEE 754 integer range
fn validate_integer(value: Int) -> Result(Nil, EncodeError) {
  case value >= min_safe_integer && value <= max_safe_integer {
    True -> Ok(Nil)
    False -> Error(IntegerOutOfRange(value))
  }
}

fn validate(value: Json) -> Result(Nil, EncodeError) {
  case value {
    Null | Boolean(_) -> Ok(Nil)
    Text(_) -> Ok(Nil)
    Integer(value) -> validate_integer(value)
    // 3.2.2.3: BEAM floats are finite by construction
    Number(_) -> Ok(Nil)
    Array(items) -> list.try_each(items, validate)
    // TODO: "Objects in I-JSON messages MUST NOT have members with duplicate names"
    Object(items) -> list.try_each(items, fn(entry) { validate(entry.1) })
  }
}

const escape_patterns = [
  "\"",
  "\\",
  "\u{0000}",
  "\u{0001}",
  "\u{0002}",
  "\u{0003}",
  "\u{0004}",
  "\u{0005}",
  "\u{0006}",
  "\u{0007}",
  "\u{0008}",
  "\u{0009}",
  "\u{000A}",
  "\u{000B}",
  "\u{000C}",
  "\u{000D}",
  "\u{000E}",
  "\u{000F}",
  "\u{0010}",
  "\u{0011}",
  "\u{0012}",
  "\u{0013}",
  "\u{0014}",
  "\u{0015}",
  "\u{0016}",
  "\u{0017}",
  "\u{0018}",
  "\u{0019}",
  "\u{001A}",
  "\u{001B}",
  "\u{001C}",
  "\u{001D}",
  "\u{001E}",
  "\u{001F}",
]

// 3.2.2.2 serialization of strings
fn serialize_string(text: String) -> String {
  let escape_splitter = splitter.new(escape_patterns)
  escape(text, escape_splitter, string_tree.from_string("\""))
  |> string_tree.append("\"")
  |> string_tree.to_string
}

fn escape(
  remaining: String,
  escape_splitter: splitter.Splitter,
  tree: string_tree.StringTree,
) -> string_tree.StringTree {
  case splitter.split(escape_splitter, remaining) {
    #(prefix, "", "") ->
      case prefix {
        "" -> tree
        _ -> string_tree.append(tree, prefix)
      }
    #(prefix, matched, rest) -> {
      let tree = case prefix {
        "" -> tree
        _ -> string_tree.append(tree, prefix)
      }
      // 3.2.2.2: control characters use shorthand escapes or lowercase \u00xx.
      let escaped = case matched {
        "\"" -> "\\\""
        "\\" -> "\\\\"
        "\u{0000}" -> "\\u0000"
        "\u{0001}" -> "\\u0001"
        "\u{0002}" -> "\\u0002"
        "\u{0003}" -> "\\u0003"
        "\u{0004}" -> "\\u0004"
        "\u{0005}" -> "\\u0005"
        "\u{0006}" -> "\\u0006"
        "\u{0007}" -> "\\u0007"
        "\u{0008}" -> "\\b"
        "\u{0009}" -> "\\t"
        "\u{000A}" -> "\\n"
        "\u{000B}" -> "\\u000b"
        "\u{000C}" -> "\\f"
        "\u{000D}" -> "\\r"
        "\u{000E}" -> "\\u000e"
        "\u{000F}" -> "\\u000f"
        "\u{0010}" -> "\\u0010"
        "\u{0011}" -> "\\u0011"
        "\u{0012}" -> "\\u0012"
        "\u{0013}" -> "\\u0013"
        "\u{0014}" -> "\\u0014"
        "\u{0015}" -> "\\u0015"
        "\u{0016}" -> "\\u0016"
        "\u{0017}" -> "\\u0017"
        "\u{0018}" -> "\\u0018"
        "\u{0019}" -> "\\u0019"
        "\u{001A}" -> "\\u001a"
        "\u{001B}" -> "\\u001b"
        "\u{001C}" -> "\\u001c"
        "\u{001D}" -> "\\u001d"
        "\u{001E}" -> "\\u001e"
        "\u{001F}" -> "\\u001f"
        other -> other
      }
      escape(rest, escape_splitter, string_tree.append(tree, escaped))
    }
  }
}

// 3.2.2.3 serialization of numbers (ECMA-262 7.1.12.1)
fn serialize_number(value: Float) -> String {
  // gleam/float.absolute_value(-0.0) is currently incorrect in gleam_stdlib 1.3.2
  // https://github.com/gleam-lang/stdlib/issues/975 
  let magnitude = float.absolute_value(value)
  case value <. 0.0 {
    True -> "-" <> serialize_positive_number(magnitude)
    False -> serialize_positive_number(magnitude)
  }
}

// Relies on OTP 25+ Ryu float_to_binary(magnitude, [short]) for ECMA-262
// 7.1.12.1 step 5 and Note 2 shortest round-trip digits.
fn serialize_positive_number(magnitude: Float) -> String {
  todo
}

// ECMA-262 7.1.12.1 steps 6, 8, 9, and 10 for Erlang scientific output
fn format_scientific(significand: String, exponent: Int) -> String {
  todo
}

fn strip_trailing_dot_zero(text: String) -> String {
  todo
}

fn significand_digits(significand: String) -> String {
  todo
}

fn serialize(value: Json) -> Result(String, EncodeError) {
  case value {
    Null -> todo
    Boolean(_) -> todo
    // RFC 7493 2.2: validated safe integers are already canonical in base 10
    Integer(value) -> Ok(int.to_string(value))
    Number(value) -> Ok(serialize_number(value))
    Text(value) -> Ok(serialize_string(value))
    Array(_) -> todo
    Object(_) -> todo
  }
}

pub fn encode(value: Json) -> Result(String, EncodeError) {
  use _ <- result.try(validate(value))
  serialize(value)
}
