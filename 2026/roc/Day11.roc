import "./input/t11" as t11 : Str

Day11 :: {}.{
	p1 : Str -> I64
	p1 = |input| {
		match P.program.fold(
			|stmts| Parser.return_(
				List.fold(
					stmts,
					2026,
					|acc, stmt| stmt(acc),
				),
			),
		).apply(input) {
			[(i, "")] => i
			_ => crash "p1"
		}
	}

	expect Day11.p1(t11) == 3545

	p2 : Str -> I64
	p2 = |_input| 0

	expect Day11.p2(t11) == 0
}

# sign ::= "+" | "-"
# <number> ::= "0" | ... | "9"
# <numbers> ::= <number>*
# <signed-numbers> ::= <numbers> | <sign><numbers>
# <addition> ::= acc + <signed-number>
# <substation> ::= <signed-number> - acc
# <operation> ::= <addition> | <subtraction>
# <comparator> ::= < | >
# <condition> ::= if acc <comparator> <number>
# <conditional_operation> :: <operation> | <operation> <condition>
# <assignment> ::= acc = <conditional-operation>

import Parser
import Lib

P := {}.{
	sign : Parser(U64 -> I64)
	sign = Parser.symb("+").choice(Parser.symb("-")).fold(
		|s| match s {
			"-" => Parser.return_((|n| U64.to_i64_wrap(n) * -1))
			"+" => Parser.return_((|n| U64.to_i64_wrap(n)))
			_ => crash "sign"
		},
	)
	expect sign.fold(|s| Parser.return_(s(1))).apply(" + ") == [(1, "")]
	expect sign.fold(|s| Parser.return_(s(1))).apply(" - ") == [(-1, "")]

	integer : Parser(U64)
	integer = Parser.many1(Parser.token(Parser.sat(|c| U8.from_str(c) |> Try.is_ok))).fold(
		|digits| {
			(Str.join_with(digits, "") |> U64.from_str ?? crash "integer") |> Parser.return_
		},
	)
	expect integer.apply("1234") == [(1234, "")]

	signed_integer : Parser(I64)
	signed_integer = sign.fold(|sign_f| integer.fold(|i| Parser.return_(sign_f(i)))).choice(integer.fold(|i| Parser.return_(U64.to_i64_wrap(i))))
	expect signed_integer.apply("-1234") == [(-1234, "")]
	expect signed_integer.apply("+1234") == [(1234, "")]
	expect signed_integer.apply("1234") == [(1234, "")]

	addition = Parser.symb("acc +").fold(|_| signed_integer.fold(|i| Parser.return_((|acc| acc + i))))
	expect addition.fold(|op| Parser.return_(op(0))).apply("acc + -123") == [(-123, "")]

	substraction = signed_integer.fold(|i| Parser.symb("- acc").fold(|_| Parser.return_(|acc| i - acc)))
	expect substraction.fold(|op| Parser.return_(op(0))).apply("-123 - acc") == [(-123, "")]

	operation = addition.choice(substraction)

	lt = Parser.symb("<")
	expect lt.apply(" < ") == [("<", "")]
	gt = Parser.symb(">")
	expect gt.apply(" > ") == [(">", "")]

	comparator = lt.choice(gt).fold(
		|c| match c {
			">" => Parser.return_((|a, b| a > b))
			"<" => Parser.return_((|a, b| a < b))
			_ => crash "comparator"
		},
	)
	expect comparator.fold(|comp| Parser.return_(comp(1, 2))).apply(" < ") == [(True, "")]
	expect comparator.fold(|comp| Parser.return_(comp(1, 2))).apply(" > ") == [(False, "")]

	condition : Parser(I64 -> Bool)
	condition = Parser.symb("if acc").fold(|_| comparator.fold(|comp| signed_integer.fold(|i| Parser.return_((|acc| comp(acc, i))))))
	expect condition.fold(|cond| Parser.return_(cond(1))).apply("if acc < 2") == [(True, "")]
	expect condition.fold(|cond| Parser.return_(cond(1))).apply("if acc > 2") == [(False, "")]

	conditional_operation = operation
		.fold(|op| condition.fold(|cond| Parser.return_((|acc| if (cond(acc)) op(acc) else acc))))
		.choice(operation.fold(|op| Parser.return_((|acc| op(acc)))))
	expect conditional_operation.fold(|op| Parser.return_(op(1))).apply("acc + -1 if acc > 0") == [(0, "")]

	statement = Parser.symb("acc =").fold(|_| conditional_operation)

	program = Parser.many1(statement)
}
