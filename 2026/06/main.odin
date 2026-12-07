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

// edge has <= 3 connections to non edges (actual edge will just have <= 3 edges)
is_edge :: proc(id: int, edges: Set) -> bool {
    if id in edges do return false
    count := 0
    for eid in adjacent[id] {
        if eid not_in edges {
            count += 1
        }
    }
    return count <= 3
}

is_corner :: proc(id: int, edges: Set) -> bool {
    if id in edges do return false
    count := 0
    for eid in adjacent[id] {
        if eid not_in edges {
            count += 1
        }
    }
    return count <= 2
}

get_layer_indices :: proc(buf: []int, layer, n: int) -> []int {
    end := n - 1 - layer
    count := 0
    for x := layer; x < n - layer; x += 1 {
        buf[count] = layer*n + x
        count += 1
    }
    for y := layer + 1; y < n - layer; y += 1 {
        buf[count] = y*n + end
        count += 1
    }
    for x := end - 1; x >= layer; x -= 1 {
        buf[count] = end*n + x
        count += 1
    }
    for y := end - 1; y > layer; y -= 1 {
        buf[count] = y*n + layer
        count += 1
    }
    return buf[:count]
}

next_edge_id :: proc(current, prev: int, edges: Set) -> int {
    for id in adjacent[current] {
        if id == prev do continue
        if is_edge(id, edges) {
            return id
        }
    }
    return -1
}

fill_grid_layer :: proc(grid: []int, n, layer: int, edges: ^Set, start: ^int) {
    current := start^

    buf: [512]int
    buf2: [512]int
    filled: [dynamic; 512]int
    indices := get_layer_indices(buf[:], layer, n)
    prev_indices := get_layer_indices(buf[:], layer, n)
    prev := current
    for idx in indices {
        grid[idx] = current
        append(&filled, current)
        next := next_edge_id(current, prev, edges^)
        prev = current
        current = next
    }
    for id in filled do edges[id] = {}

    outer: for id in adjacent[start^] {
        for eid in adjacent[id] {
            if is_corner(eid, edges^) {
                start^ = eid
                break
            }
        }
    }
}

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

    // rotations and transposes
    grid_copy := slice.clone(grid)
    for rotations in 0..=3 {
        for _ in 0..<rotations {
            rotate(grid, n)
        }
        coords = { get_coords(grid, n, 1), get_coords(grid, n, 2), get_coords(grid, n, 3) }
        diffs = get_diffs(coords)
        if diffs != correct_diffs {
            fmt.println(rotations, diffs, correct_diffs)
            transpose(grid, n)
            coords = { get_coords(grid, n, 1), get_coords(grid, n, 2), get_coords(grid, n, 3) }
            diffs = get_diffs(coords)
        }
        if diffs == correct_diffs {
            return
        }
        copy(grid, grid_copy)
    }
    if diffs != correct_diffs {
        fmt.println("NOOOOOOOOOO")
    }
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    content := string(data)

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


    light_count := len(adjacent)
    n := int(math.sqrt(f64(light_count)))
    grid := make([]int, n*n)

    edges: Set
    start: int
    for id in adjacent {
        if is_corner(id, edges) {
            start = id
            break
        }
    }
    for layer in 0..=n/2 {
        fill_grid_layer(grid, n, layer, &edges, &start)
    } 

    fmt.println("Part 1:", grid[(n/2)*n + n/2])
    print_grid(grid, n)
    correct_coords := [?]Coord{ Coord{ 47, 30 }, Coord{ 29, 59 }, Coord{ 56, 35 }}
    correct_diffs := get_diffs(correct_coords)
    correct_orientation(grid, n, correct_diffs)
    offset := correct_coords[0] - get_coords(grid, n, 1)
    coords := get_coords(grid, n, 2026) + offset
    fmt.printfln("Part 2: %v,%v", coords[0], coords[1])
}
