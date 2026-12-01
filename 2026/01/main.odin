package day01

import "core:os"
import "core:slice"
import "core:strings"
import "core:strconv"
import "core:fmt"
import pq "core:container/priority_queue"

Map_Entry :: slice.Map_Entry(int, int)

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    content := string(data)
    id_numbers: map[int]int
    for line in strings.split_lines_iterator(&content) {
        id, _ := strconv.parse_int(line)
        id_numbers[id] += 1
    }
    entries, _ := slice.map_entries(id_numbers)
    // we want biggest first
    slice.sort_by(entries, proc(a, b: Map_Entry) -> bool { return a.value < b.value })

    product_most := 1
    product_least := 1
    for i in 0..<3 {
        product_least *= entries[i].key
        product_most *= entries[len(entries) - i - 1].key
    }
    fmt.println("Part 1:", product_most)
    fmt.println("Part 2:", product_least)
}
