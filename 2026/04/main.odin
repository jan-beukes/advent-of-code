package main

import "core:os"
import "core:fmt"
import "core:strings"

// I might be genius
can_repeat :: proc(idx, step: int, barcode: string) -> bool {
    c := barcode[idx]
    // forward
    for i := idx + step; i < len(barcode); i += step {
        // hit something
        if barcode[i] != '?' && barcode[i] != c {
            return false
        }
    }
    // backwards
    for i := idx - step; i >= 0; i -= step {
        if barcode[i] != '?' && barcode[i] != c {
            return false
        }
    }

    return true
}

least_instructions :: proc(barcode: string) -> int {
    indices: [dynamic]int
    // find all the non question mark guys
    for c, i in barcode {
        if c != '?' do append(&indices, i)
    }

    for length in 1..<len(barcode) {
        prints_barcode := true
        for idx in indices {
            if !can_repeat(idx, length, barcode) {
                prints_barcode = false
                break
            }
        }
        if prints_barcode {
            return length
        }
    }
    return len(barcode)
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    content := strings.trim_space(string(data))

    total := 0
    sb: strings.Builder
    for line in strings.split_lines_iterator(&content) {
        total += least_instructions(line)
        strings.write_string(&sb, line)
    }
    mega_barcode := strings.to_string(sb)
    total_mega := least_instructions(mega_barcode)

    fmt.println("Part 1:", total)
    fmt.println("Part 2:", total_mega)
}
