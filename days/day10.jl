#!/usr/bin/env julia
import DataStructures: PriorityQueue


const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos
const neibs = [U,D,L,R]


function parsegrid(text)
    grid = stack(split(text), dims=1)
    start = findall(==('@'), grid) |> Tuple
    goal = findall(==('S'), grid) |> Tuple
    g = grid .!= '#'
    return (g, start, goal)
end


function parsenotes(text)
    parsegrid.(split(text, "\n\n", keepempty=false))
end


function solve(grid, start, goal)
    fringe = [(0, start)]
    seen = Set{Pos}()
    for (w,p) in fringe
        (p==goal) && return w
        p∈seen && continue
        push!(seen, p)
        for d in neibs
            if grid[p+d]
                push!(fringe, (w+1, p+d))
            end
        end
    end
end


function solve1(grid, start, goal)
    sum(zip(start, goal)) do (s,t)
        solve(grid, s, t)
    end
end


dist(a::Pos, b::Pos) = abs(a[1]-b[1]) + abs(a[2]-b[2])


function solve2(grid, start, goal)
    n = length(start)
    fringe = PriorityQueue((0,start)=>0)
    seen = Set{NTuple{n,Pos}}()
    while !isempty(fringe)
        (w,p),_ = popfirst!(fringe)
        (p==goal) && return w
        p∈seen && continue
        push!(seen, p)
        s = Set{NTuple{n,Pos}}()
        for d in neibs
            q = Tuple(grid[x+d] ? (x+d) : x for x=p)
            k = (w+1,q)
            k∈keys(fringe) && continue
            h = w+1 + maximum(dist.(q,goal))
            push!(fringe, k=>h)
        end
    end
end


part1(data) = prod(splat(solve1), parsenotes(data))
part2(data) = prod(splat(solve2), parsenotes(data))


function @main(args)
    data = raw"""
    ###################
    #@#...#@....#@....#
    #.#.#.#.###.#.#####
    #...#.#.#.#.#.#...#
    #.#####.#.#.#.#.#.#
    #....S#...#S#...#S#
    ###################

    #########################
    #@..#.#@....#@..#.#@....#
    #.###.#.#####.#.#.#####.#
    #.....#.#...#.#.#.#.#...#
    #####.#.#.###.###.#.#.###
    #....S#....S#....S#....S#
    #########################

    #########################
    #@..#...#@....#.#@......#
    #.#.#.#.#.#####.#.#.#####
    #.#...#.#.#.....#.#.....#
    #.#######.#.###.#.#####.#
    #...#...#.#...#.#.#...#.#
    #.#.#.###.###.#.#.###.#.#
    #.#....S#.....#S#...#..S#
    #########################
    """
    @assert part1(data) == 48384
    @assert part2(data) == 21*16*34

    fn = isempty(args) ? "day10.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
