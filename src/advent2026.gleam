import day07
import gleam/io

pub fn main() {
  io.println("Hello from advent2026!" <> foo())

  let res = day07.day07_1()
  echo res
}

pub fn foo() -> String {
  "hello"
}
