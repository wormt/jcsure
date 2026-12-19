test:
	gleam test

check:
	gleam check

format:
	gleam format src test dev
	{ find . -type f -iname "*.nix" -exec sh -c 'nixfmt -w 80 -s "$@" >&3 2>&4' _ {} + 2>/dev/null; } 3>&1 4>&2

mem:
	gleam build
	erl -noshell -pa build/dev/erlang/*/ebin -eval '_ = jcsure:encode({text, <<15>>}), tprof:profile(jcsure, encode, [{text, binary:copy(<<15>>, 1024)}], #{type => call_memory}), halt().'
