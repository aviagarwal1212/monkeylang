defmodule Lexer do
  defstruct input: "", tokens: []

  defguard is_alphabet(ch)
           when ("a" <= ch and ch <= "z") or ("A" <= ch and ch <= "Z") or ch == "_"

  defguard is_whitespace(ch) when ch in [" ", "\t", "\n", "\r"]

  defguard is_numeric(ch) when "0" <= ch and ch <= "9"

  def new(input) do
    %Lexer{input: input}
    |> read_char()
  end

  def out(%Lexer{tokens: tokens}), do: Enum.reverse(tokens)

  def read_char(%Lexer{input: "", tokens: tokens} = lexer) do
    %{lexer | input: "", tokens: [parse_token("") | tokens]}
    |> out()
  end

  def read_char(%Lexer{input: <<ch::binary-size(1), rest::binary>>, tokens: tokens} = lexer) do
    case parse_token(ch) do
      {:ident, ch} ->
        {rest, identifier} = read_identifier(rest, ch)

        %{lexer | input: rest, tokens: [identifier | tokens]}

      {:whitespace, _ch} ->
        %{lexer | input: rest, tokens: tokens}

      {:number, ch} ->
        {rest, number} = read_integer(rest, ch)

        %{lexer | input: rest, tokens: [number | tokens]}

      new_token ->
        %{lexer | input: rest, tokens: [new_token | tokens]}
    end
    |> read_char()
  end

  def read_identifier(<<ch::binary-size(1), rest::binary>>, identifier) when is_alphabet(ch) do
    read_identifier(rest, identifier <> ch)
  end

  def read_identifier(<<rest::binary>>, identifier), do: {rest, parse_identifier(identifier)}

  def read_integer(<<ch::binary-size(1), rest::binary>>, identifier) when is_numeric(ch) do
    read_integer(rest, identifier <> ch)
  end

  def read_integer(rest, identifier), do: {rest, {:int, identifier}}

  def parse_token("="), do: {:assign, "="}
  def parse_token(";"), do: {:semicolon, ";"}
  def parse_token("("), do: {:lparen, "("}
  def parse_token(")"), do: {:rparen, ")"}
  def parse_token(","), do: {:comma, ","}
  def parse_token("+"), do: {:plus, "+"}
  def parse_token("{"), do: {:lbrace, "{"}
  def parse_token("}"), do: {:rbrace, "}"}
  def parse_token(""), do: {:eof, ""}
  def parse_token(ch) when is_alphabet(ch), do: {:ident, ch}
  def parse_token(ch) when is_whitespace(ch), do: {:whitespace, ch}
  def parse_token(ch) when is_numeric(ch), do: {:number, ch}
  def parse_token(ch), do: {:illegal, ch}

  def parse_identifier("let"), do: {:let, "let"}
  def parse_identifier("fn"), do: {:function, "fn"}
  def parse_identifier(identifier), do: {:ident, identifier}
end
