test:
    gleam test

check:
    gleam check

format:
    gleam format src test dev
    nix fmt

mem:
    gleam build
    erl -noshell -pa build/dev/erlang/*/ebin -eval '_ = jcsure:encode({text, <<15>>}), tprof:profile(jcsure, encode, [{text, binary:copy(<<15>>, 1024)}], #{type => call_memory}), halt().'
