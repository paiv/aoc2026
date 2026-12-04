#!/usr/bin/env julia


function solve(text)
    v = collect(text)
    n = length(v)
    for w=1:n
        all(1:w) do i
            x = unique(@view v[i:w:end])
            k = length(x)
            (k==1) || (k==2 && '?'∈x)
        end && return w
    end
end


part1(data) = sum(solve, split(data))
part2(data) = solve(join(split(data)))


function @main(args)
    data = raw"""
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """
    @assert part1(data) == 16

    data = raw"""
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
    """
    @assert part2(data) == 16

    fn = isempty(args) ? "day4.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
