package main

import "core:os"
import "core:fmt"
import "core:strings"

part_one_count :: proc(grid: []string) -> int {
    n := len(grid)
    count := 0
    for i in 0..<n-1 {
        for j in 0..<n-1 {
            if grid[i][j] != '#' do continue
            max_size := min(n - 1 - i, n - 1 - j)
            for size in 1..=max_size {
                if grid[i+size][j] != '#' do continue
                if grid[i+size][j+size] != '#' do continue
                if grid[i][j+size] != '#' do continue
                count += 1
            }
        }
    }
    return count
}

part_two_count :: proc(grid: []string) -> int {
    n := len(grid)
    count := 0
    for r in 0..<n-1 {
        for c in 0..<n-1 {
            if grid[r][c] != '#' do continue
            // we loop through top left corners so try all the next trees as top right
            for i in r..=n-1 {
                for j in c+1..=n-1 {
                    if grid[i][j] != '#' do continue
                    x := j - c
                    y := i - r
                    if i+x > n-1 || j-y < 0 || r+x > n-1 || c-y < 0 do continue
                    if grid[i+x][j-y] != '#' do continue
                    if grid[r+x][c-y] != '#' do continue
                    count += 1
                }
            }
        }
    }

    return count
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    rows := strings.split_lines(string(data))
    grid := rows[:len(rows)-1]

    count: int
    count = part_one_count(grid)
    fmt.println("Part 1:", count)
    count = part_two_count(grid)
    fmt.println("Part 2:", count)
}
