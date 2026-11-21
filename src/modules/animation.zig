//! An animation is a collection of keyframes each of which defines a
//! partial state of the parent object. This module is being used by
//! the built-in animator script in order to play animations on objects.

const std = @import("std");

const Animation = @This();

_allocator: std.mem.Allocator,
_keyframes: std.ArrayList(Keyframe) = .empty,

pub fn new(allocator: std.mem.Allocator) !*Animation {
    const anim = try allocator.create(Animation);
    anim._allocator = allocator;
    anim._keyframes = .empty;
    return anim;
}

pub fn destroy(self: *Animation) void {
    for (self._keyframes.items) |frame| {
        for (frame) |point| {
            const p: *Keypoint = @ptrCast(@alignCast(point));
            self._allocator.destroy(p);
        }
    }
    self._keyframes.deinit(self._allocator);
    self._allocator.destroy(self);
}

pub fn addKeyframe(self: *Animation, frame: Keyframe, comptime len: u8) !void {
    var cloned_frame: [len]*anyopaque = @splat(undefined);
    for (frame, 0..) |point, i| {
        const keypoint = @as(*Keypoint, @ptrCast(@alignCast(point)));
        const cloned_point = try self._allocator.create(Keypoint);
        cloned_point.script = keypoint.script;
        cloned_point.field = keypoint.field;
        cloned_point.value = keypoint.value;
        cloned_frame[i] = cloned_point;
    }
    try self._keyframes.append(self._allocator, &cloned_frame);
}

pub const Keyframe = []*anyopaque; // Slice of keypoints

/// It acts on the root (object) when script equals an empty string.
pub fn KeypointType(comptime script: []const u8, comptime field: []const u8, comptime value: []const u8) type {
    return struct {
        comptime script: []const u8 = script,
        comptime field: []const u8 = field,
        comptime value: []const u8 = value,
    };
}

pub const Keypoint = struct {
    comptime script: []const u8 = "",
    comptime field: []const u8 = "",
    comptime value: []const u8 = "",
};
