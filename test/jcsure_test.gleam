import birdie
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
