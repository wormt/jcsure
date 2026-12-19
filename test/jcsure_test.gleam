import birdie
import gleam/string
import gleeunit
import jcsure

pub fn main() {
  gleeunit.main()
}

// 3.2.2.2 serialization of strings
pub fn rfc_8785_string_example_snapshot_test() -> Nil {
  let assert Ok(encoded) =
    jcsure.encode(jcsure.Text("\u{20AC}$\u{000F}\nA'B\"\\/"))

  birdie.snap(content: encoded, title: "rfc 8785 string example")
}

// RFC 7493 2.2, RFC 8785 Appendix B Note 1
pub fn integer_out_of_range_error_snapshot_test() -> Nil {
  let high = jcsure.encode(jcsure.Integer(9_007_199_254_740_992))
  let low = jcsure.encode(jcsure.Integer(-9_007_199_254_740_992))

  birdie.snap(
    content: string.inspect(#(high, low)),
    title: "integer out of range errors",
  )
}
