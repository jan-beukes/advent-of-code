package main

import "core:math"
import "core:os"
import "core:strings"
import "core:fmt"

@(rodata)
waypoints := "roygbv"

mod :: proc(a, b: int) -> int {
    r := a % b
    return r < 0 ? r + b : r
}

// greedy get the biggest distance from current pos
get_best :: proc(program_colors: []rune, pos: int) -> (idx: int, new_pos: int) {
    for i in 0..<len(waypoints) {
        next := mod(pos - i, len(waypoints))
        best := rune(waypoints[next])
        for c, j in program_colors {
            if c == best {
                return j, next
            }
        }
    }
    return
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    program := strings.trim_space(string(data))
    program_colors: [dynamic]rune

    pos: int
    distance: int
    for c in program {
        append(&program_colors, c)
        if rune(waypoints[pos]) == c {
            distance += len(waypoints)
            continue
        }
        for rune(waypoints[pos]) != c {
            pos = (pos + 1) % len(waypoints)
            distance += 1
        }
    }
    fmt.println("Part 1:", distance)

    pos = 0
    distance = 0
    for len(program_colors) > 0 {
        idx, new_pos := get_best(program_colors[:], pos)
        unordered_remove(&program_colors, idx)
        if new_pos == pos {
            distance += len(waypoints)
        } else {
            distance += mod(new_pos - pos, len(waypoints))
        }
        pos = new_pos
    }
    fmt.println("Part 2:", distance)
}
