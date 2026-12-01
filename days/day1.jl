#!/usr/bin/env julia
using DataStructures


function parsenotes(text)
    parse.(Int, split(text))
end


function part1(data)
    nums = parsenotes(data)
    kv = nlargest(counter(nums), 3)
    first.(kv) |> prod
end


function part2(data)
    nums = parsenotes(data)
    kv = nsmallest(counter(nums), 3)
    first.(kv) |> prod
end


function @main(args)
    data = raw"""
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """
    @assert part1(data) == 186276
    @assert part2(data) == 193050

    fn = isempty(args) ? "day1.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
