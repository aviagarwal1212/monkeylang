defmodule LexerTest do
  use ExUnit.Case, async: true

  doctest Lexer

  test "=+(){},;" do
    input = "=+(){},;"

    expected_output = [
      {:assign, "="},
      {:plus, "+"},
      {:lparen, "("},
      {:rparen, ")"},
      {:lbrace, "{"},
      {:rbrace, "}"},
      {:comma, ","},
      {:semicolon, ";"},
      {:eof, ""}
    ]

    assert Lexer.new(input) == expected_output
  end

  test "a simple program" do
    input = """
    let five = 5;
    let ten = 10;
    let add = fn(x, y) {
      x + y;
    };

    let result = add(five, ten);
    """

    expected_output =
      [
        {:let, "let"},
        {:ident, "five"},
        {:assign, "="},
        {:int, "5"},
        {:semicolon, ";"},
        {:let, "let"},
        {:ident, "ten"},
        {:assign, "="},
        {:int, "10"},
        {:semicolon, ";"},
        {:let, "let"},
        {:ident, "add"},
        {:assign, "="},
        {:function, "fn"},
        {:lparen, "("},
        {:ident, "x"},
        {:comma, ","},
        {:ident, "y"},
        {:rparen, ")"},
        {:lbrace, "{"},
        {:ident, "x"},
        {:plus, "+"},
        {:ident, "y"},
        {:semicolon, ";"},
        {:rbrace, "}"},
        {:semicolon, ";"},
        {:let, "let"},
        {:ident, "result"},
        {:assign, "="},
        {:ident, "add"},
        {:lparen, "("},
        {:ident, "five"},
        {:comma, ","},
        {:ident, "ten"},
        {:rparen, ")"},
        {:semicolon, ";"},
        {:eof, ""}
      ]

    assert Lexer.new(input) == expected_output
  end
end
