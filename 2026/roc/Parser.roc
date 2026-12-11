## Based on Monadic Parsing in Haskell - Graham Hutton and Erik Meijer.

import Lib

Parser(a) := (Str -> List((a, Str))).{
	is_eq : _

	item : Parser(Str)
	item = Parser.(
		|cs| match Str.to_utf8(cs) {
			[] => []
			[c, .. as rest] => [(Str.from_utf8_lossy([c]), Str.from_utf8_lossy(rest))]
		},
	)
	expect item.apply("abc") == [("a", "bc")]

	return_ : a -> Parser(a)
	return_ = |a| Parser.(|cs| [(a, cs)])
	expect return_("a").apply("bc") == [("a", "bc")]

	parse : Parser(a), Str -> List((a, Str))
	parse = |Parser.(f), cs| f(cs)
	expect parse(item, "abc") == [("a", "bc")]

	## (>>=)
	fold : Parser(a), (a -> Parser(b)) -> Parser(b)
	fold = |p, f| Parser.(|cs| List.join_map(parse(p, cs), |(a, cs_)| parse(f(a), cs_)))
	expect item.fold(|a| Parser.return_("${a}def")).parse("abc") == [("adef", "bc")]

	zero : Parser(_)
	zero = Parser.(|_cs| [])
	expect zero.parse("abc") == []

	## (++)
	pp : Parser(a), Parser(a) -> Parser(a)
	pp = |p, q| Parser.(|cs| List.concat(parse(p, cs), (parse(q, cs))))
	expect item.pp(item).parse("abc") == [("a", "bc"), ("a", "bc")]

	## (+++)
	choice : Parser(a), Parser(a) -> Parser(a)
	choice = |p, q| Parser.(
		|cs| match parse(pp(p, q), cs) {
			[] => []
			[x, ..] => [x]
		},
	)
	expect zero.choice(item).parse("abc") == [("a", "bc")]
	expect item.choice(zero).parse("abc") == [("a", "bc")]
	expect item.choice(item).parse("abc") == [("a", "bc")]

	sat : (Str -> Bool) -> Parser(Str)
	sat = |p| item.fold(|c| if (p(c)) return_(c) else zero)
	expect sat(|c| c == "a").parse("a") == [("a", "")]
	expect sat(|c| c == "a").parse("abc") == [("a", "bc")]
	expect sat(|c| c == "b").parse("abc") == []

	char : Str -> Parser(Str)
	char = |c| sat(|d| d == c)

	string : Str -> Parser(Str)
	string = |str| match Str.to_utf8(str) {
		[] => return_("")
		[c, .. as cs] => char(Str.from_utf8_lossy([c]))
			.fold(
				|_| string(Str.from_utf8_lossy(cs))
					.fold(|_| return_(List.prepend(cs, c) |> Str.from_utf8_lossy)),
			)
	}

	many : Parser(a) -> Parser(List(a))
	many = |p| many1(p).choice(return_([]))

	many1 : Parser(a) -> Parser(List(a))
	many1 = |p| p.fold(|a| many(p).fold(|as_| return_(List.prepend(as_, a))))

	sep_by : Parser(a), Parser(b) -> Parser(List(a))
	sep_by = |p, sep| sep_by1(p, sep).choice(return_([]))

	sep_by1 : Parser(a), Parser(b) -> Parser(List(a))
	sep_by1 = |p, sep| p.fold(|a| many(sep.fold(|_| p)).fold(|as_| return_(List.prepend(as_, a))))

	chainl : Parser(a), Parser((a, a -> a)), a -> Parser(a)
	chainl = |p, op, a| p.chainl1(op).choice(return_(a))

	chainl1 : Parser(a), Parser((a, a -> a)) -> Parser(a)
	chainl1 = |p, op| p.fold(
		|a| {
			rest = |a_| op.fold(|f| p.fold(|b| rest(f(a_, b)))).choice(return_(a_))
			rest(a)
		},
	)

	space : Parser(Str)
	space = many(sat(is_whitespace)).fold(|cs| List.fold(cs, "", Str.concat) |> return_)

	token : Parser(a) -> Parser(a)
	token = |p| p.fold(|a| space.fold(|_| return_(a)))

	symb : Str -> Parser(Str)
	symb = |cs| token(string(cs))

	apply : Parser(a), Str -> List((a, Str))
	apply = |p, str| parse(space.fold(|_| p), str)

}

is_whitespace : Str -> Bool
is_whitespace = |c| match Str.to_utf8(c) {
	[10] | [13] | [25] | [32] => True
	_ => False
}
