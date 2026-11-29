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

const shorthand_escapes = "\u{0008}\u{0009}\u{000A}\u{000C}\u{000D}"

const max_safe_integer = 9_007_199_254_740_991

const min_safe_integer = -9_007_199_254_740_991

const surrogate_min = 0xD800

const surrogate_max = 0xDFFF

fn serialize(var x: Json) {
  case x {
    Int -> todo
    Float -> todo
    String -> todo
    Array -> todo
    Object -> todo
  }
}

pub fn encode(value: Json) -> Result(String, EncodeError)
