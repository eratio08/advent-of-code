import Day01
import Day02
import Day03
import Day04
import Day05
import Day06
import Day07
# import Day08
# import Day09
# import Day10
# import Day11
# import Day12

import "./input/d01" as d01 : Str
import "./input/d02" as d02 : Str
import "./input/d03" as d03 : Str
import "./input/d04" as d04 : Str
import "./input/d05" as d05 : Str
import "./input/d06" as d06 : Str
import "./input/d07" as d07 : Str
# import "./input/d08" as d08 : Str
# import "./input/d09" as d09 : Str
# import "./input/d10" as d10 : Str
# import "./input/d11" as d11 : Str
# import "./input/d12" as d12 : Str

main! = |args| {
	r = match args.get(0) {
		Err(OutOfBounds) => "Missing day argument; use e.g. '1.1'"
		Ok("1.1") => Str.inspect(Day01.p1(d01))
		Ok("1.2") => Str.inspect(Day01.p2(d01))
		Ok("2.1") => Str.inspect(Day02.p1(d02))
		Ok("2.2") => Str.inspect(Day02.p2(d02))
		Ok("3.1") => Str.inspect(Day03.p1(d03))
		Ok("3.2") => Str.inspect(Day03.p2(d03))
		Ok("4.1") => Str.inspect(Day04.p1(d04))
		Ok("4.2") => Str.inspect(Day04.p2(d04))
		Ok("5.1") => Str.inspect(Day05.p1(d05))
		Ok("5.2") => Str.inspect(Day05.p2(d05))
		Ok("6.1") => Str.inspect(Day06.p1(d06))
		Ok("6.2") => Str.inspect(Day06.p2(d06, Dict.from_list([(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]), 2026))
		Ok("7.1") => Str.inspect(Day07.p1(d07))
		Ok("7.2") => {
			# positions = Day07.p2(d07)
			#
			# scale = 50
			#
			# (xs_, ys_) = Dict.fold(positions, ([], []), |(xs, ys), _k, (x, y)| (List.prepend(xs, x), List.prepend(ys, y)))
			# x_max = List.max(xs_) ?? 0
			# x_min = List.min(xs_) ?? 0
			# y_max = List.max(ys_) ?? 0
			# y_min = List.min(ys_) ?? 0
			#
			# cords = Dict.fold(positions, Dict.empty(), |acc, k, (x, y)| Dict.insert(acc, ((x - x_min) / scale, (y - y_min) / scale), k))
			#
			# x_range = x_max - x_min
			# y_range = y_max - y_min
			#
			# x_scaled = x_range / scale
			# y_scaled = y_range / scale
			#
			# dbg ("range", x_range, y_range)
			# dbg cords
			# dbg ("scaled", x_scaled, y_scaled)
			#
			# for y in 0..=y_scaled {
			# 	for x in 0..=x_scaled {
			# 		match Dict.get(cords, (x, y)) {
			# 			Ok(_p) => echo!("X")
			# 			Err(_) => echo!(".")
			# 		}
			# 	}
			# 	echo!("\n")
			# }
			""
		}
		# Ok("8.1") => Str.inspect(Day08.p1(d08))
		# Ok("8.2") => Str.inspect(Day08.p2(d08))
		# Ok("9.1") => Str.inspect(Day09.p1(d09))
		# Ok("9.2") => Str.inspect(Day09.p2(d09))
		# Ok("10.1") => Str.inspect(Day10.p1(d10))
		# Ok("10.2") => Str.inspect(Day10.p2(d10))
		# Ok("11.1") => Str.inspect(Day11.p1(d11))
		# Ok("11.2") => Str.inspect(Day11.p2(d11))
		# Ok("12.1") => Str.inspect(Day12.p1(d12))
		# Ok("12.2") => Str.inspect(Day12.p2(d12))
		_ => "Unknown day"
	}
	echo!("${r}\n")
	Ok({})
}
