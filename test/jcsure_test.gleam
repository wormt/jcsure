import birdie
import gleam/list
import gleam/string
import gleeunit
import jcsure

pub fn main() {
  gleeunit.main()
}

fn float_from_bits(bits: Int) -> Float {
  let assert <<value:64-float>> = <<bits:64>>
  value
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

// 3.2.2.3, Appendix B: all finite IEEE 754 sample values
pub fn rfc_8785_appendix_b_numbers_test() -> Nil {
  let samples = [
    #(0x0000000000000000, "0"),
    #(0x8000000000000000, "0"),
    #(0x0000000000000001, "5e-324"),
    #(0x8000000000000001, "-5e-324"),
    #(0x7fefffffffffffff, "1.7976931348623157e+308"),
    #(0xffefffffffffffff, "-1.7976931348623157e+308"),
    #(0x4340000000000000, "9007199254740992"),
    #(0xc340000000000000, "-9007199254740992"),
    #(0x4430000000000000, "295147905179352830000"),
    #(0x44b52d02c7e14af5, "9.999999999999997e+22"),
    #(0x44b52d02c7e14af6, "1e+23"),
    #(0x44b52d02c7e14af7, "1.0000000000000001e+23"),
    #(0x444b1ae4d6e2ef4e, "999999999999999700000"),
    #(0x444b1ae4d6e2ef4f, "999999999999999900000"),
    #(0x444b1ae4d6e2ef50, "1e+21"),
    #(0x3eb0c6f7a0b5ed8c, "9.999999999999997e-7"),
    #(0x3eb0c6f7a0b5ed8d, "0.000001"),
    #(0x41b3de4355555553, "333333333.3333332"),
    #(0x41b3de4355555554, "333333333.33333325"),
    #(0x41b3de4355555555, "333333333.3333333"),
    #(0x41b3de4355555556, "333333333.3333334"),
    #(0x41b3de4355555557, "333333333.33333343"),
    #(0xbecbf647612f3696, "-0.0000033333333333333333"),
    #(0x43143ff3c1cb0959, "1424953923781206.2"),
  ]

  list.each(samples, fn(sample) {
    let #(bits, expected) = sample
    assert jcsure.encode(jcsure.Number(float_from_bits(bits))) == Ok(expected)
  })
}

// 3.2.2.3: ECMA-262 7.1.12.1 Note 2 tie-to-even in both directions
pub fn rfc_8785_number_note_2_ties_test() -> Nil {
  // Exact 1424953923781206.25 ties down to .2; 1424953923781206.75 ties up to .8.
  assert jcsure.encode(jcsure.Number(float_from_bits(0x43143ff3c1cb0959)))
    == Ok("1424953923781206.2")
  assert jcsure.encode(jcsure.Number(float_from_bits(0x43143ff3c1cb095b)))
    == Ok("1424953923781206.8")
}

// 3.2.2: sample numbers from RFC 8785
pub fn rfc_8785_section_3_2_2_numbers_test() -> Nil {
  let samples = [
    #(333_333_333.33333329, "333333333.3333333"),
    #(1.0e30, "1e+30"),
    #(4.5, "4.5"),
    #(2.0e-3, "0.002"),
    #(0.000000000000000000000000001, "1e-27"),
  ]

  list.each(samples, fn(sample) {
    let #(value, expected) = sample
    assert jcsure.encode(jcsure.Number(value)) == Ok(expected)
  })
}

// 3.2.2.3: RFC 7493 2.2
// safe integers serialize identically to binary64 doubles
pub fn safe_integers_test() -> Nil {
  let samples = [
    #(-9_007_199_254_740_991, "-9007199254740991"),
    #(-1, "-1"),
    #(0, "0"),
    #(100, "100"),
    #(1_000_000_000_000_000, "1000000000000000"),
    #(9_007_199_254_740_991, "9007199254740991"),
  ]

  list.each(samples, fn(sample) {
    let #(value, expected) = sample
    assert jcsure.encode(jcsure.Integer(value)) == Ok(expected)
  })
}
