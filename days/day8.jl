#!/usr/bin/env julia


function parsenotes(text)
    s,w... = (last∘split).(split(text, '\n', keepempty=false))
    x = parse.(Int, w)
    (s, x...)
end


function part1(data)
    s,S,N = parsenotes(data)
    v = collect(s)
    for i = Iterators.countfrom()
        v = [v; v[i+i-1:-1:i]]
        length(v)>S && break
    end
    join(v[S:S+N-1])
end


ntr(n) = n*(n+1)÷2
itrrt(x) = (isqrt(8x+1)-1)÷2


function traceback(a, x)
    while x > a
        n = itrrt(x-a)
        n += ntr(n) != (x-a)
        x = a + n + ntr(n) - x
    end
    return x
end


function part2(data; A=10^14)
    s,S,N = parsenotes(data)
    i = traceback.(length(s), S+A:S+A+N-1)
    join(s[i])
end


function @main(args)
    data = raw"""
    Seed: abcde
    Password start: 60
    Password length: 8
    """
    @assert part1(data) == "dceacbed"
    @assert part2(data) == "edebcaac"

    fn = isempty(args) ? "day8.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
