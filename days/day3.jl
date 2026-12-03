#!/usr/bin/env julia

const Pos = CartesianIndex{2}


function solve(f, data)
    g = stack(split(data), dims=1) .== '#'
    ix = findall(g)
    n, s = length(ix), 0
    for i=1:n-1, j=i+1:n
        a, b = ix[i], ix[j]
        f(b-a) || continue
        dy,dx = (b-a).I
        d = Pos(dx,-dy)
        s += checkbounds(Bool, g, a+d) && g[a+d] &&
            checkbounds(Bool, g, b+d) && g[b+d]
    end
    return s
end


part1(data) = solve(p->p[1]==0 && p[2]>0, data)
part2(data) = solve(p->p[1]>=0 && p[2]>0, data)


function runtests()
    data = raw"""
    .....
    .....
    .##..
    .##..
    .....
    """
    @assert part1(data) == 1

    data = raw"""
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
    """
    @assert part1(data) == 1

    data = raw"""
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
    """
    @assert part1(data) == 5

    data = raw"""
    #####
    #####
    #####
    #####
    #####
    """
    @assert part1(data) == 30

    data = raw"""
    ..#..
    .....
    #...#
    .....
    ..#..
    """
    @assert part2(data) == 1

    data = raw"""
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
    """
    @assert part2(data) == 5

    data = raw"""
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """
    @assert part2(data) == 196
end


function @main(args)
    runtests()
    fn = isempty(args) ? "day3.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
