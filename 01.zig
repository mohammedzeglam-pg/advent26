const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = std.heap.page_allocator;
    const result = try multipleMostRecurrenThree(allocator, io);
    std.debug.print("{d}", .{result});
}

fn multipleMostRecurrenThree(allocator: std.mem.Allocator, io: std.Io) !u32 {
    var map = std.AutoHashMap(u32, u32).init(allocator);
    defer map.deinit();

    const file_content = try std.Io.Dir.cwd().readFileAlloc(io, "./01.txt", allocator, .unlimited);
    defer allocator.free(file_content);

    var lines = std.mem.splitScalar(u8, file_content, '\n');

    while (lines.next()) |line| {
        const k = std.fmt.parseInt(u32, line, 10) catch |e| switch (e) {
            error.Overflow => return e,
            error.InvalidCharacter => continue,
        };
        const v = map.get(k) orelse 0;
        try map.put(k, v + 1);
    }

    var iter = map.iterator();

    var max = [3][2]u32{ [_]u32{ 0, 0 }, [_]u32{ 0, 0 }, [_]u32{ 0, 0 } };
    for (0..3) |i| {
        while (iter.next()) |entry| {
            if (entry.value_ptr.* > max[i][0]) {
                max[i][0] = entry.value_ptr.*;
                max[i][1] = entry.key_ptr.*;
                continue;
            }
        }
        _ = map.remove(max[i][1]);
        iter.index = 0;
    }

    var result: u32 = 1;
    for (max) |entry| {
        result *= entry[1];
    }
    return result;
}

test "day1" {
    const testing = std.testing;
    const io = testing.io;
    const allocator = testing.allocator;

    const result = try multipleMostRecurrenThree(allocator, io);
    try testing.expectEqual(result, 76923790);
}
