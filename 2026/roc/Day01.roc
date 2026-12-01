import "./input/t01" as t01 : Str
import Lib

Day01 :: {}.{
	p1 : Str -> I64
	p1 = |input|
		input |> to_list
			|> List.sort_with_reversed(
				|t1, t2| {
					Dec.order_relative_to(t1.1, t2.1)
				},
			)
			|> product

	expect Day01.p1(t01) == 186276

	p2 : Str -> I64
	p2 = |input|
		input |> to_list
			|> List.sort_with(
				|t1, t2| {
					Dec.order_relative_to(t1.1, t2.1)
				},
			)
			|> product

	expect Day01.p2(t01) == 193050
}

product : List((I64, Dec)) -> I64
product = |ls|
	ls |> List.take_first(3)
		|> List.fold(1, |acc, t| acc * t.0)

to_list = |input|
	input |> get_input
		|> List.fold(
			Dict.empty(),
			|acc, i| {
				Dict.update(
					acc,
					i,
					|v| match v {
						Err(Missing) => Ok(1)
						Ok(count) => Ok(count + 1)
					},
				)
			},
		)
		|> Dict.to_list

get_input : Str -> List(I64)
get_input = |input| {
	split = input.split_on("\n")
	ints = List.fold(
		split,
		[],
		|acc, s| {
			match I64.from_str(s) {
				Err(BadNumStr) => acc
				Ok(i) => List.prepend(acc, i)

			}
		},
	)
	List.rev(ints)
}
