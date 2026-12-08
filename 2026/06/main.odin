package main

import "core:strconv"
import "core:math"
import "core:slice"
import "core:os"
import "core:fmt"
import "core:strings"

Set :: map[int]struct{}
Coord :: [2]int

adjacent: map[int][dynamic]int

is_edge :: proc(id: int) -> bool { return len(adjacent[id]) <= 3 }
is_corner :: proc(id: int) -> bool { return len(adjacent[id]) == 2 }

get_coords :: proc(grid: []int, n, id: int) -> Coord {
    for light, i in grid {
        if light == id {
            return Coord{ i / n, i % n }
        }
    }
    return {}
}

get_diffs :: proc(coords: [3]Coord) -> [3]Coord {
    return { coords[1] - coords[0], coords[2] - coords[1], coords[2] - coords[0] }
}

print_grid :: proc(grid: []int, n: int) {
    for i in 0..<n do fmt.print("-----")
    fmt.println()
    for y in 0..<n {
        fmt.printf("%4d", grid[y*n])
        for x in 1..<n {
            fmt.printf(",%4d", grid[y*n + x])
        }
        fmt.println()
    }
    for i in 0..<n do fmt.print("-----")
    fmt.println()
}

rotate :: proc(grid: []int, n: int) {
    rotated := make([]int, len(grid), context.temp_allocator)
    for id, i in grid {
        col := i % n
        row := i / n
        new_col := n - 1 - row
        new_row := col
        rotated[new_row*n + new_col] = id
    }
    copy(grid, rotated)
    free_all(context.temp_allocator)
}

transpose :: proc(grid: []int, n: int) {
    transposed := make([]int, len(grid), context.temp_allocator)
    for id, i in grid {
        col := i % n
        row := i / n
        transposed[col*n + row] = id
    }
    copy(grid, transposed)
    free_all(context.temp_allocator)

}

correct_orientation :: proc(grid: []int, n: int, correct_diffs: [3]Coord) {
    coords := [3]Coord{ get_coords(grid, n, 1), get_coords(grid, n, 2), get_coords(grid, n, 3) }
    diffs := get_diffs(coords)
    if diffs == correct_diffs do return

    grid_copy := slice.clone(grid)
    // try all rotations and a possible transpose after
    for rotations in 0..=3 {
        for _ in 0..<rotations {
            rotate(grid, n)
        }
        coords = { get_coords(grid, n, 1), get_coords(grid, n, 2), get_coords(grid, n, 3) }
        diffs = get_diffs(coords)
        if diffs != correct_diffs {
            transpose(grid, n)
            coords = { get_coords(grid, n, 1), get_coords(grid, n, 2), get_coords(grid, n, 3) }
            diffs = get_diffs(coords)
        }
        if diffs == correct_diffs {
            return
        }
        copy(grid, grid_copy)
    }

    assert(diffs == correct_diffs)
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    content := string(data)

    // Parse the graph
    for line in strings.split_lines_iterator(&content) {
        idx := strings.index(line, "-")
        light_id, _ := strconv.parse_int(line[:idx])
        edge_list := line[idx+1:]
        if adjacent[light_id] == nil {
            adjacent[light_id] = make([dynamic]int)
        } 
        for id_str in strings.split_iterator(&edge_list, ",") {
            id, _ := strconv.parse_int(id_str)
            if adjacent[id] == nil {
                adjacent[id] = make([dynamic]int)
            }
            append(&adjacent[id], light_id)
            append(&adjacent[light_id], id)
        }
    }

    n := int(math.sqrt(f64(len(adjacent))))
    grid := make([]int, n*n)

    // Get a corner to start with
    current: int
    for id in adjacent {
        if is_corner(id) {
            current = id
            break
        }
    }

    visited: Set
    // Fill first row
    for i in 0..<n {
        grid[i] = current
        visited[current] = {}
        for id in adjacent[current] {
            if is_edge(id) && id not_in visited {
                current = id
                break
            }
        }
    }

    // Fill row by row by taking light above current that has not been visited
    for row in 1..<n {
        for col in 0..<n {
            prev_row_id := grid[(row-1)*n + col]
            for id in adjacent[prev_row_id] {
                if id not_in visited {
                    grid[row*n + col] = id
                    visited[id] = {}
                    break
                }
            }
        }
    } 

    fmt.println("Part 1:", grid[(n/2)*n + n/2])
    correct_coords := [?]Coord{ Coord{ 47, 30 }, Coord{ 29, 59 }, Coord{ 56, 35 }}
    correct_diffs := get_diffs(correct_coords)
    correct_orientation(grid, n, correct_diffs)
    offset := correct_coords[0] - get_coords(grid, n, 1)
    coords := get_coords(grid, n, 2026) + offset
    fmt.printfln("Part 2: %v,%v", coords[0], coords[1])
}
