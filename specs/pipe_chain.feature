Feature: A pipe chain over several lines
  Since Agentica 0.40.0 a line that starts with `|>` continues the line before
  it, so the front end reads the chain as one expression: its checks, queries
  and the completion on a step work as they do on one line.

  Scenario: a chain checks, and its steps have a definition and a type
    Given the language server has started
    When the editor opens "app.agc" with:
      """
      def double(n: Int) -> Int
        return n * 2
      end

      def main() -> Void
        total = [1, 2, 3]
          |> map(->(n) { double(n) })
          # a note between the steps
          |> sum()
        puts(total)
      end

      """
    And the editor asks for the definition in "app.agc" at 7:25
    Then "app.agc" gets no diagnostics
    And the definition at 7:25 is in "app.agc" at 1:5-1:11

  Scenario: an error in a step of the chain is published at that step
    Given the language server has started
    When the editor opens "app.agc" with:
      """
      def main() -> Void
        total = [1, 2, 3]
          |> map(->(n) { n + oops })
          |> sum()
        puts(total)
      end

      """
    Then "app.agc" gets these diagnostics:
      | at        | severity | code               |
      | 3:24-3:28 | error    | CHECK-UNKNOWN-NAME |

  Scenario: a function of the program is offered on a step line that does not parse yet
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      def double(n: Int) -> Int
        return n * 2
      end

      def main() -> Void
        total = [1, 2, 3]
          |> map(->(n) { n })
          |> dou
        puts(total)
      end

      """
    And the editor asks for completion in "app.agc" at 8:11
    Then the completion at 8:11 offers:
      | label  | kind     | builtin |
      | double | Function |         |

  Scenario: a function of the program is offered after a pipe on one line
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      def double(n: Int) -> Int
        return n * 2
      end

      def main() -> Void
        one = 1 |> dou
        puts(one)
      end

      """
    And the editor asks for completion in "app.agc" at 6:17
    Then the completion at 6:17 offers:
      | label  | kind     | builtin |
      | double | Function |         |

  Scenario: a function of the program is offered after a |> with nothing after it
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      def double(n: Int) -> Int
        return n * 2
      end

      def main() -> Void
        two = [2]
          |>
        puts(two)
      end

      """
    And the editor asks for completion in "app.agc" at 7:7
    Then the completion at 7:7 offers:
      | label  | kind     | builtin |
      | double | Function |         |

  Scenario: a function of the program is offered after a pipe inside parentheses
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      def double(n: Int) -> Int
        return n * 2
      end

      def main() -> Void
        puts(1 |> dou)
      end

      """
    And the editor asks for completion in "app.agc" at 6:16
    Then the completion at 6:16 offers:
      | label  | kind     | builtin |
      | double | Function |         |
