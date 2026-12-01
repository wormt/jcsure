import gleam/json
import gleam/list
import ieee_float

pub type EncodeError {
  DuplicateProperty(name: String)
  IntegerOutOfRange(value: Int)
  FloatNotFinite(value: Float)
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

const shorthand_escapes = "\u{0008}\u{0009}\u{000A}\u{000C}\u{000D}"

const max_safe_integer = 9_007_199_254_740_991

const min_safe_integer = -9_007_199_254_740_991

// RFC 7493: I-JSON should not include numbers outside the range of IEEE 754
// double precision numbers.
fn validate_integer(value: Int) -> Result(Nil, EncodeError) {
  case value >= min_safe_integer && value <= max_safe_integer {
    True -> Ok(Nil)
    False -> Error(IntegerOutOfRange(value))
  }
}

// RFC 7493: I-JSON should not express numbers with greater magnitude than an
// IEEE 754 double precision number provides.
fn validate_number(value: Float) -> Result(Nil, EncodeError) {
  case ieee_float.is_finite(ieee_float.finite(value)) {
    True -> Ok(Nil)
    False -> Error(FloatNotFinite(value))
  }
}

fn validate(value: Json) -> Result(Nil, EncodeError) {
  case value {
    Null | Boolean(_) -> Ok(Nil)
    Text(_) -> Ok(Nil)
    Integer(value) -> validate_integer(value)
    Number(value) -> validate_number(value)
    Array(items) -> list.try_each(items, validate)
    // TODO: "Objects in I-JSON messages MUST NOT have members with duplicate names"
    Object(items) -> list.try_each(items, fn(entry) { validate(entry.1) })
  }
}

fn serialize(value: Json) -> Result(String, EncodeError) {
  case value {
    Null -> todo
    Boolean(_) -> todo
    Integer(_) -> todo
    Number(_) -> todo
    Text(_) -> todo
    Array(_) -> todo
    Object(_) -> todo
  }
}

pub fn encode(value: Json) -> Result(String, EncodeError) {
  let _value = validate(value)
  serialize(value)
}
