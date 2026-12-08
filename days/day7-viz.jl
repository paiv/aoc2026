#!/usr/bin/env julia


function viz(text)
    nodes, edges = "",""
    for line in split(text, '\n', keepempty=false)
        k,_,s... = split(line)
        if s[1] == "at"
            l = s[2]
            nodes *= "$k [label = \"$k\\n$l\"]\n"
        elseif s[1] == "between" && s[3] == "and"
            l,r = s[2],s[4]
            edges *= "$k -> $l [label = \"mid-$r\"]\n"
            edges *= "$k -> $r [label = \"mid-$l\"]\n"
        elseif s[2] == "from"
            v,l = s[3], s[1]
            edges *= "$k -> $v [label = \"$l\"]\n"
        end
    end
 
    """
    digraph {
    bgcolor = "#202124"
    node [color = "#5F626B", fontcolor = "#f1f3f4"]
    edge [color = "#5F626B", fontcolor = "#f1f3f4"]
    $nodes
    $edges
    }
    """
end


function parseargs(args)
    usage = """
    usage: viz.jl [-h] <data.txt>
    """
    if isempty(args)
        print(usage); exit()
    end

    fn = nothing
    state = :args

    for s in args
        if state == :args
            if startswith(s, "-")
                if s == "-"
                    fn = stdin
                elseif s == "-h" || s == "-help" || s == "--help"
                    print(usage); exit()
                else
                    print(stderr, usage)
                    error("unknown option $s")
                end
            else
                fn = s
            end
        end
    end

    isnothing(fn) && (fn = stdin)
    (; fn)
end


function @main(args)
    opt = parseargs(args)
    text = readchomp(opt.fn)
    viz(text) |> print
    return 0
end

