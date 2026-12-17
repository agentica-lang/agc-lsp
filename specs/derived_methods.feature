Feature: Derived methods and comptime
  `@Derive(...)` gives a struct the methods of a derivation group: some belong
  to a value and some to the type. The editor offers them, shows them and finds
  their functions, and it reads the bodies of `comptime for` and `comptime if`.

  Scenario: the derived methods of a struct of the file are offered after a value or after the type
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      @Derive(row, key)
      struct User
        id: Int
      end

      @Derive(row)
      struct Box[T]
        item: T
      end

      struct Plain
        id: Int
      end

      @Derivation(row)
      def to_row[T](value: T) -> String = "row"

      @Derivation(row)
      def row_schema[T]() -> String = "schema"

      def main() -> Void
        user = User(id: 1)
        plain = Plain(id: 2)
        boxes = [Box(item: 3)]
        maybe = some(user)
        puts(user.to_row)
        puts(User.row_schema)
        puts(Box[Int].row_schema)
        puts(boxes[0].to_row)
        puts(plain.id)
        puts(Plain.members)
        puts(maybe&.to_row)
      end

      """
    And the editor asks for completion in "app.agc" at 26:13
    And the editor asks for completion in "app.agc" at 27:13
    And the editor asks for completion in "app.agc" at 28:17
    And the editor asks for completion in "app.agc" at 29:17
    And the editor asks for completion in "app.agc" at 30:14
    And the editor asks for completion in "app.agc" at 31:14
    And the editor asks for completion in "app.agc" at 32:15
    Then the completion at 26:13 offers:
      | label  | kind   | builtin |
      | id     | Field  |         |
      | to_row | Method |         |
      | key    | Method |         |
    And the completion at 26:13 does not offer "row_schema"
    And the completion at 27:13 offers:
      | label      | kind   | builtin |
      | row_schema | Method |         |
    And the completion at 27:13 does not offer "to_row"
    And the completion at 28:17 offers:
      | label      | kind   | builtin |
      | row_schema | Method |         |
    And the completion at 29:17 offers:
      | label  | kind   | builtin |
      | item   | Field  |         |
      | to_row | Method |         |
    And the completion at 30:14 offers:
      | label | kind  | builtin |
      | id    | Field |         |
    And the completion at 30:14 does not offer "to_row"
    And the completion at 31:14 offers nothing
    And the completion at 32:15 offers:
      | label  | kind   | builtin |
      | to_row | Method |         |

  Scenario: the derived methods of a struct of an imported module are offered while the line is typed
    Given the language server has loaded the builtin catalog
    And the file "orm.agc" contains:
      """
      @Derive(row)
      struct Account
        id: Int
      end

      @Derivation(row)
      def to_row[T](value: T) -> String = "row"

      @Derivation(row)
      def row_schema[T]() -> String = "schema"
      """
    When the editor opens "app.agc" with:
      """
      import Orm from "orm"
      import {Account} from "orm"

      @Derive(Orm.row)
      struct User
        id: Int
      end

      def main() -> Void
        user = User(id: 1)
        account = Orm.Account(id: 2)
        puts(user.id + account.id)
        puts(Account(id: 3).to_row)
        puts(Account.row_schema)
        puts(Orm.Account.
      end

      """
    And the editor asks for completion in "app.agc" at 15:20
    And the editor types in "app.agc":
      """
      import Orm from "orm"

      @Derive(Orm.row)
      struct User
        id: Int
      end

      def main() -> Void
        user = User(id: 1)
        account = Orm.Account(id: 2)
        puts(user.id)
        puts(account.to
      end

      """
    And the editor asks for completion in "app.agc" at 12:18
    And the editor types in "app.agc":
      """
      import Orm from "orm"
      import {Account} from "orm"

      @Derive(Orm.row)
      struct User
        id: Int
      end

      def main() -> Void
        user = User(id: 1)
        puts(Account.row_schema)
        puts(user.id)
      end

      """
    And the editor asks for completion in "app.agc" at 11:16
    And the editor asks for completion in "app.agc" at 12:13
    Then the completion at 15:20 offers:
      | label      | kind   | builtin |
      | row_schema | Method |         |
    And the completion at 15:20 does not offer "to_row"
    And the completion at 12:18 offers:
      | label  | kind   | builtin |
      | to_row | Method |         |
    And the completion at 12:18 does not offer "id"
    And the completion at 11:16 offers:
      | label      | kind   | builtin |
      | row_schema | Method |         |
    And the completion at 12:13 offers:
      | label  | kind   | builtin |
      | id     | Field  |         |
      | to_row | Method |         |
    And the completion at 12:13 does not offer "row_schema"

  Scenario: a derived call and a group of an attribute lead to the functions of the group
    Given the language server has started
    And the file "orm.agc" contains:
      """
      ## Returns the cells.
      @Derivation(row)
      def to_row[T](value: T) -> String = "row"

      """
    When the editor opens "app.agc" with:
      """
      import Orm from "orm"

      @Derive(Orm.row)
      struct User
        id: Int
      end

      def main() -> Void
        user = User(id: 1)
        puts(user.to_row)
      end

      """
    And the editor hovers over "app.agc" at 10:14
    And the editor asks for the definition in "app.agc" at 10:14
    And the editor asks for the definition in "app.agc" at 3:14
    And the editor asks for the references in "app.agc" at 10:14
    And the editor asks for the references in "app.agc" at 3:14
    Then the hover at 10:14 shows the declaration "to_row[T](value: T) -> String"
    And the hover at 10:14 shows the documentation "Returns the cells."
    And the definition at 10:14 is in "orm.agc" at 3:5-3:11
    And the definition at 3:14 is in "orm.agc" at 3:5-3:11
    And the references at 10:14 are:
      | file    | at          |
      | app.agc | 3:13-3:16   |
      | app.agc | 10:13-10:19 |
      | orm.agc | 2:13-2:16   |
      | orm.agc | 3:5-3:11    |
    And the references at 3:14 are:
      | file    | at          |
      | app.agc | 3:13-3:16   |
      | app.agc | 10:13-10:19 |
      | orm.agc | 2:13-2:16   |
      | orm.agc | 3:5-3:11    |

  Scenario: completion and symbols work in the bodies of comptime for and comptime if
    Given the language server has loaded the builtin catalog
    When the editor opens "app.agc" with:
      """
      struct User
        id: Int
      end

      def show[T](value: T) -> String
        out = ""
        comptime for field in T.members
          label = field.name
          comptime if field.type == Int
            out = out + label.upcase
          else
            out = field.name
          end
        end

        out
      end

      def main() -> Void
        puts(show(User(id: 1)))
      end

      """
    And the editor asks for completion in "app.agc" at 10:27
    And the editor asks for completion in "app.agc" at 12:15
    And the editor asks for the symbols of "app.agc"
    Then the completion at 10:27 offers:
      | label  | kind   | builtin |
      | upcase | Method |         |
    And the completion at 12:15 offers:
      | label | kind     | builtin |
      | field | Variable |         |
    And the symbols of "app.agc" are:
      | symbol  | kind     | at          |
      | User    | Struct   | 1:8-1:12    |
      | User.id | Field    | 2:3-2:5     |
      | show    | Function | 5:5-5:9     |
      | main    | Function | 19:5-19:9   |

  Scenario: a qualified type keeps its derived methods when its name is also an import alias
    Given the language server has loaded the builtin catalog
    And the file "orm.agc" contains:
      """
      @Derive(row)
      struct User
        id: Int
      end

      @Derivation(row)
      def schema[T]() -> String = "schema"
      """
    And the file "other.agc" contains:
      """
      def answer() -> Int = 42
      """
    When the editor opens "app.agc" with:
      """
      import Orm from "orm"
      import User from "other"

      def main() -> Void
        puts(User.answer)
        puts(Orm.User.schema)
      end

      """
    And the editor asks for completion in "app.agc" at 6:17
    Then the completion at 6:17 offers:
      | label  | kind   | builtin |
      | schema | Method |         |
    And the completion at 6:17 does not offer "answer"
