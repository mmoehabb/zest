//! Attach this script into objects in order to play some animations on them.
//! See also: Animation, Keyframe, and Property.

const std = @import("std");
const modules = @import("../modules/mod.zig");
const plugins = @import("../plugins/mod.zig");
const types = @import("../types/mod.zig");

const Keypoint = @import("../modules/animation.zig").Keypoint;

const Animator = @This();

_parent: ?*modules.Object = null,
_anim: ?*modules.Animation = null,
_speed: f32 = 1.00,

_script_strategy: modules.ScriptStrategy = modules.ScriptStrategy{
    .start = start,
    .update = update,
    .end = end,
},

_allocator: std.mem.Allocator,

pub fn init(
    allocator: std.mem.Allocator,
    config: struct {
        parent: ?*modules.Object = null,
        anim: ?*modules.Object = null,
        speed: f32 = 1.00,
    },
) !*Animator {
    var script = try allocator.create(Animator);
    script._script_strategy = .{
        .start = start,
        .update = update,
        .end = end,
    };
    script._allocator = allocator;
    script._parent = config.parent;
    script._speed = config.speed;
    script._anim = null;
    return script;
}

pub fn deinit(self: *Animator) void {
    if (self._anim) |anim| anim.destroy();
    self._allocator.destroy(self);
}

pub fn toScript(self: *Animator) modules.Script {
    return modules.Script{
        .name = @typeName(Animator),
        .strategy = &self._script_strategy,
    };
}

fn start(s: *modules.Script, obj: *modules.Object) void {
    const self = @as(*Animator, @constCast(
        @fieldParentPtr("_script_strategy", s.strategy),
    ));
    self._parent = obj;
}

fn update(s: *modules.Script, _: *modules.Object, _: f32) void {
    const self = @as(*Animator, @constCast(
        @fieldParentPtr("_script_strategy", s.strategy),
    ));
    if (self._anim) |anim| {
        for (anim._keyframes.items) |keypoints| {
            for (keypoints) |point| {
                const p: *Keypoint = @ptrCast(@alignCast(point));
                std.debug.print("{s}\n", .{p.value});
            }
        }
    }
}

fn end(_: *modules.Script, _: *modules.Object) void {}

/// NOTE: this destroys the old animation if exists them replaces it with the new passed one.
pub fn play(self: *Animator, animation: *modules.Animation) void {
    if (!self.validateAnim(animation)) {
        std.log.err("[SCRIPT] Animator: animation couldn't be played on object!\n", .{});
        animation.destroy();
        return;
    }
    if (self._anim) |anim| anim.destroy();
    self._anim = animation;
}

/// Validate that a specific modules.Animation can be played on the parent Object.
fn validateAnim(_: *Animator, animation: *modules.Animation) bool {
    for (animation._keyframes.items) |frame| {
        for (frame) |_| {
            // const p: *Keypoint = @ptrCast(@alignCast(point));

            // Check if the script does exist in the object
            // if (p.script.len > 0) return false;

            // Check if the script contains the field
            // if (!@hasField(@TypeOf(self._parent.?.*), p.field)) return false;

            // Check if the type of the field matches the type of the animation value
        }
    }
    return true;
}
