import Day01

import "./input/d01" as d01 : Str

main! = |args| {
	r = match args.get(0) {
		Err(OutOfBounds) => "Missing day argument; use e.g. '1.1'\n"
		Ok("1.1") => Str.inspect(Day01.p1(d01))
		Ok("1.2") => Str.inspect(Day01.p2(d01))
		# Ok("2.1") => Day02.p1()
		# Ok("2.2") => Day02.p2()
		# Ok("3.1") => Day03.p1()
		# Ok("3.2") => Day03.p2()
		# Ok("4.1") => Day04.p1()
		# Ok("4.2") => Day04.p2()
		# Ok("5.1") => Day05.p1()
		# Ok("5.2") => Day05.p2()
		# Ok("6.1") => Day06.p1()
		# Ok("6.2") => Day06.p2()
		# Ok("7.1") => Day07.p1()
		# Ok("7.2") => Day07.p2()
		# Ok("8.1") => Day08.p1()
		# Ok("8.2") => Day08.p2()
		# Ok("9.1") => Day09.p1()
		# Ok("9.2") => Day09.p2()
		# Ok("10.1") => Day10.p1()
		# Ok("10.2") => Day10.p2()
		# Ok("11.1") => Day11.p1()
		# Ok("11.2") => Day11.p2()
		# Ok("12.1") => Day12.p1()
		# Ok("12.2") => Day12.p2()
		_ => "Unknown day\n"
	}
	echo!(r)
	Ok({})
}
