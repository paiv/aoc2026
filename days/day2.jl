#!/usr/bin/env julia
import DataStructures: counter


function part1(data)
    rgb = collect("roygbv")
    m = length(rgb)
    v = indexin('r'*strip(data), rgb) |> diff
    sum(x->mod(x,1:m), v)
end


function part2(data)
    rgb = collect("roygbv")
    m = length(rgb)
    v = indexin(strip(data), rgb) |> counter
    p, res = 1, v[1]*m
    for i=m:-1:2
        n = v[i]
        if n > 0
            res += mod(i-p,1:m) + (n-1)*m
            p = i
        end
    end
    return res
end


function @main(args)
    @assert part1("roygbv") == 11
    @assert part1("vbgyor") == 30
    @assert part1("vvvvvv") == 35
    @assert part2("rybryb") == 32
    @assert part2("vrvbvg") == 33
    @assert part2("groovyyoyo") == 55
    @assert part2("roygbvroygbvroygbv") == 103

    fn = isempty(args) ? "day2.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
