Lib :: {}.{
	echo : a, Str -> a
	echo = |arg, tag| {
		dbg (tag, arg)
		arg
	}
}
