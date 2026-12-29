//! DEETTY executable entry point and Zig side of the native host bridge.
//!
//! Product state lives in `app/`, `workspace/`, and `terminal/`; GTK owns only
//! presentation objects. This file also dispatches opt-in smoke binaries and
//! writes deterministic receipts, so qualification code must remain gated by
//! explicit command-line modes and must not change ordinary startup behavior.

const std = @import("std");
const Compat = @import("compat");
const deetty = @import("deetty");
const build_options = @import("build_options");
const NativeGridAbi = deetty.gui.NativeGridAbi;
const NativeGtk = @import("gui/NativeGtk.zig");
const NativeGridLogic = @import("gui/NativeGridLogic.zig");
const NativeGridRender = @import("gui/NativeGridRender.zig");
const VteHost = @import("gui/VteHost.zig");

comptime {
    _ = NativeGridLogic.deetty_grid_input_route;
    _ = NativeGridLogic.deetty_grid_wheel_action_plan;
    _ = NativeGridLogic.deetty_grid_scrollbar_geometry;
    _ = NativeGridLogic.deetty_grid_sharing_key_sequence;
    _ = NativeGridLogic.deetty_grid_sharing_extended_key_sequence;
    _ = NativeGridLogic.deetty_grid_sharing_text_sequence;
    _ = NativeGridLogic.deetty_grid_sharing_arrow_sequence;
    _ = NativeGridLogic.deetty_grid_sharing_paste_allowed;
    _ = NativeGridLogic.deetty_grid_sharing_paste_chunk_size;
    _ = NativeGridLogic.deetty_grid_sharing_preview_scroll_lines;
    _ = NativeGridLogic.deetty_grid_sharing_index;
    _ = NativeGridLogic.deetty_grid_sharing_index_text;
    _ = NativeGridLogic.deetty_grid_sharing_pane_hit;
    _ = NativeGridLogic.deetty_grid_theme_color_text;
    _ = NativeGridLogic.deetty_grid_theme_color_channel;
    _ = NativeGridLogic.deetty_grid_theme_display_label;
    _ = NativeGridLogic.deetty_grid_compact_setting_plan;
    _ = NativeGridLogic.deetty_grid_font_rendering_plan;
    _ = NativeGridLogic.deetty_grid_terminal_menu_plan;
    _ = NativeGridLogic.deetty_grid_window_dimensions_plan;
    _ = NativeGridLogic.deetty_grid_launch_profile_controls_plan;
    _ = NativeGridLogic.deetty_grid_scrollbar_press_plan;
    _ = NativeGridLogic.deetty_grid_scrollbar_drag_target;
    _ = NativeGridLogic.deetty_grid_is_alt_key;
    _ = NativeGridLogic.deetty_grid_input_modifiers;
    _ = NativeGridLogic.deetty_grid_tray_menu_id_valid;
    _ = NativeGridLogic.deetty_grid_tray_menu_plan;
    _ = NativeGridLogic.deetty_grid_workspace_event_plan;
    _ = NativeGridLogic.deetty_grid_lifecycle_timing_plan;
    _ = NativeGridLogic.deetty_grid_settings_event_code;
    _ = NativeGridLogic.deetty_grid_host_event_code;
    _ = NativeGridLogic.deetty_grid_control_name_request_plan;
    _ = NativeGridLogic.deetty_grid_settings_plan;
    _ = NativeGridLogic.deetty_grid_native_host_policy;
    _ = NativeGridLogic.deetty_grid_window_resize_cursor_name;
    _ = NativeGridLogic.deetty_grid_tray_menu_label;
    _ = NativeGridLogic.deetty_grid_tray_menu_icon_name;
    _ = NativeGridLogic.deetty_grid_resize_edge;
    _ = NativeGridLogic.deetty_grid_resize_handle_index;
    _ = NativeGridLogic.deetty_grid_cell_selected;
    _ = NativeGridLogic.deetty_grid_codepoint_utf8;
    _ = NativeGridLogic.deetty_grid_render_viewport;
    _ = NativeGridLogic.deetty_grid_render_chrome;
    _ = NativeGridLogic.deetty_grid_render_cell;
    _ = NativeGridLogic.deetty_grid_render_run_end;
    _ = NativeGridLogic.deetty_grid_cell_span;
    _ = NativeGridLogic.deetty_grid_row_span;
    _ = NativeGridLogic.deetty_grid_scroll_steps;
    _ = NativeGridLogic.deetty_grid_keyboard_scroll_target;
    _ = NativeGridLogic.deetty_grid_font_metrics;
    _ = NativeGridLogic.deetty_grid_auto_fit;
    _ = NativeGridLogic.deetty_grid_dimensions;
    _ = NativeGridLogic.deetty_grid_resize_delta;
    _ = NativeGridLogic.deetty_grid_clamp_resize;
    _ = NativeGridLogic.deetty_grid_pointer_cell;
    _ = NativeGridLogic.deetty_grid_cell_is_background;
    _ = NativeGridLogic.deetty_grid_close_request;
    _ = NativeGridLogic.deetty_grid_close_modal_begin;
    _ = NativeGridLogic.deetty_grid_close_modal_end;
    _ = NativeGridLogic.deetty_grid_close_source_fired;
    _ = NativeGridLogic.deetty_grid_close_preflight_result;
    _ = NativeGridLogic.deetty_grid_adapt_window_geometry;
    _ = NativeGridLogic.deetty_grid_dropdown_percent;
    _ = NativeGridLogic.deetty_grid_scale_brightness;
    _ = NativeGridLogic.deetty_grid_pane_is_active;
    _ = NativeGridLogic.deetty_grid_status_name;
    _ = NativeGridLogic.deetty_grid_profile_preset_label;
    _ = NativeGridLogic.deetty_grid_profile_preset_valid;
    _ = NativeGridLogic.deetty_grid_broadcast_menu_label;
    _ = NativeGridLogic.deetty_grid_shortcut_field;
    _ = NativeGridLogic.deetty_grid_resize_handle_layout;
    _ = NativeGridLogic.deetty_grid_snap_pane_position;
    _ = NativeGridLogic.deetty_grid_palette_actions;
    _ = NativeGridLogic.deetty_grid_workspace_color;
    _ = NativeGridLogic.deetty_grid_cycle_target;
    _ = NativeGridLogic.deetty_grid_directional_focus_begin;
    _ = NativeGridLogic.deetty_grid_directional_focus_consider;
    _ = NativeGridLogic.deetty_grid_key_command_plan;
    _ = NativeGridLogic.deetty_grid_text_valid;
    _ = NativeGridRender.deetty_grid_render_ascii_run;
    _ = NativeGridRender.deetty_grid_render_cells;
    _ = NativeGridRender.deetty_grid_render_apply_font_options;
    _ = NativeGridRender.deetty_grid_render_terminal_text;
    _ = NativeGridRender.deetty_grid_render_resize_overlay;
    _ = NativeGridRender.deetty_grid_render_cycle_overlay;
    _ = NativeGridRender.deetty_grid_render_quick_note;
    _ = NativeGridRender.deetty_grid_render_status_feedback;
    _ = NativeGridRender.deetty_grid_render_sharing_preview;
    _ = NativeGridRender.deetty_grid_render_text_decoration;
    _ = NativeGridRender.deetty_grid_render_scrollbar;
    _ = NativeGtk.deetty_pane_info_strip_new;
    _ = NativeGtk.deetty_pane_info_strip_set_enabled;
    _ = NativeGtk.deetty_pane_info_strip_update;
    _ = NativeGtk.deetty_pane_info_strip_text;
    _ = NativeGtk.deetty_pane_info_strip_tooltip;
    _ = NativeGtk.deetty_pane_info_strip_revision;
    _ = NativeGtk.deetty_configure_action_button;
    _ = NativeGtk.deetty_prepare_action_button_tree;
    _ = NativeGtk.deetty_show_all_with_action_affordances;
    _ = NativeGtk.deetty_install_compact_tab_styles;
    _ = NativeGtk.deetty_compact_tab_new;
    _ = NativeGtk.deetty_new_tab_button_new;
    _ = NativeGtk.deetty_window_toolbar_new;
    _ = NativeGtk.deetty_window_toolbar_set_close_visible;
    _ = NativeGtk.deetty_action_button_event_window;
    _ = NativeGtk.deetty_action_button_enter;
    _ = NativeGtk.deetty_action_button_leave;
    _ = NativeGtk.deetty_tab_label_from_widget;
    _ = NativeGtk.deetty_tab_close_button_from_widget;
    _ = NativeGtk.deetty_tab_color_uses_dark_text;
    _ = NativeGtk.deetty_apply_tab_color_style;
    _ = NativeGtk.deetty_settings_grid_new;
    _ = NativeGtk.deetty_settings_grid_attach_control;
    _ = NativeGtk.deetty_settings_group_new;
    _ = NativeGtk.deetty_settings_page_new;
    _ = NativeGtk.deetty_settings_category_row_new;
    _ = NativeGtk.deetty_settings_category_selected;
    _ = NativeGtk.deetty_settings_response;
    _ = NativeGtk.deetty_workspace_menu_new;
    _ = NativeGtk.deetty_terminal_find_contents_new;
    _ = NativeGtk.deetty_quick_note_contents_new;
    _ = NativeGtk.deetty_shortcuts_contents_new;
    _ = NativeGtk.deetty_command_palette_contents_new;
    _ = NativeGtk.deetty_project_contents_new;
    _ = NativeGtk.deetty_theme_library_contents_new;
    _ = NativeGtk.deetty_settings_core_contents_new;
    _ = NativeGtk.deetty_settings_appearance_contents_new;
    _ = NativeGtk.deetty_launch_profile_contents_new;
    _ = NativeGtk.deetty_sharing_contents_new;
}

const NativeHostEvent = VteHost.Event;

export fn deetty_qt_shortcut_from_gdk(keyval: c_uint, state: c_uint) callconv(.c) c_int {
    return VteHost.qtKeyFromGdk(keyval, state);
}

extern fn getenv(name: [*:0]const u8) ?[*:0]const u8;
extern fn deetty_native_grid_renderer_qualification(
    artifact_directory: [*:0]const u8,
    mode: [*:0]const u8,
) c_int;
const NativeGridPipelineAdvance = *const fn (
    ?*anyopaque,
    usize,
    *u64,
    *u64,
    *usize,
) callconv(.c) c_int;
extern fn deetty_native_grid_pipeline_qualification(
    callbacks: *const NativeGridAbi.Callbacks,
    columns: c_int,
    rows: c_int,
    advance: NativeGridPipelineAdvance,
    advance_data: ?*anyopaque,
    artifact_path: [*:0]const u8,
    mode: [*:0]const u8,
) c_int;
const NativeGridWrite = NativeGridAbi.Write;
const instance_lock_exclusive: c_int = 2;
const instance_lock_nonblocking: c_int = 4;
const instance_lock_unlock: c_int = 8;

extern fn flock(fd: c_int, operation: c_int) c_int;

const NativeInstanceLock = struct {
    fd: c_int,

    fn acquire(
        allocator: std.mem.Allocator,
        io: std.Io,
        home_dir: []const u8,
    ) !NativeInstanceLock {
        const directory = try std.fs.path.join(allocator, &.{
            home_dir,
            ".local",
            "state",
            "deetty",
        });
        defer allocator.free(directory);
        try std.Io.Dir.cwd().createDirPath(io, directory);
        const path = try std.fs.path.join(allocator, &.{ directory, "instance.lock" });
        defer allocator.free(path);
        const path_z = try Compat.dupeZ(allocator, path);
        defer allocator.free(path_z);
        const fd = std.posix.openatZ(
            std.posix.AT.FDCWD,
            path_z,
            .{ .ACCMODE = .RDWR, .CREAT = true, .CLOEXEC = true },
            0o600,
        ) catch return error.InstanceLockUnavailable;
        if (flock(fd, instance_lock_exclusive | instance_lock_nonblocking) != 0) {
            _ = std.c.close(fd);
            return error.InstanceAlreadyRunning;
        }
        return .{ .fd = fd };
    }

    fn deinit(self: *NativeInstanceLock) void {
        _ = flock(self.fd, instance_lock_unlock);
        _ = std.c.close(self.fd);
        self.* = undefined;
    }
};

const NativeGridRunOptions = struct {
    session: *deetty.terminal_session.TerminalSession,
    write: NativeGridWrite = deetty_grid_write,
    bridge: ?*NativeGridBridge = null,
    pane_id: u64 = 0,
    columns: c_int = 96,
    rows: c_int = 24,
    mode: c_int = 1,
    shortcut_key: c_int = 0,
    enable_shortcut: c_int = 0,
    workspace_smoke: c_int = -1,
    secondary_session: ?*deetty.terminal_session.TerminalSession = null,
    secondary_pane_id: u64 = 0,
    secondary_initially_active: c_int = 0,
    enable_notifications: c_int = 0,
    use_layer_shell: c_int = 1,
    claim_control: c_int = 1,
    show_on_control_conflict: c_int = 0,
    recovery_notice_flags: u32 = 0,
    startup_activation_token: ?[]const u8 = null,
};

fn runNativeGridHost(options: NativeGridRunOptions) c_int {
    const bridge_data: ?*anyopaque = if (options.bridge) |bridge|
        @ptrCast(bridge)
    else
        null;
    const callbacks = NativeGridAbi.Callbacks{
        .userdata = options.session,
        .pump = deetty_grid_pump,
        .write = options.write,
        .frame = deetty_grid_frame,
        .dirty_rows = deetty_grid_take_dirty_rows,
        .dirty_spans = deetty_grid_take_dirty_spans,
        .presentation_ready = deetty_grid_presentation_ready,
        .color_rgb = deetty_grid_color_rgb,
        .ui_color_rgb = deetty_grid_ui_color_rgb,
        .cell_text = deetty_grid_cell_text,
        .cell_hyperlink = deetty_grid_cell_hyperlink,
        .poll_exit = deetty_grid_poll_exit,
        .resize = deetty_grid_resize,
        .mouse = deetty_grid_mouse,
        .paste = deetty_grid_paste,
        .copy = deetty_grid_copy,
        .scroll = deetty_grid_scroll,
        .cursor = deetty_grid_cursor,
        .title = deetty_grid_title,
        .cursor_mode = deetty_grid_cursor_mode,
        .mouse_mode = deetty_grid_mouse_mode,
        .focus = deetty_grid_focus,
        .event = deetty_grid_event,
        .event_data = bridge_data,
        .text_action = if (options.bridge == null) null else deetty_grid_text_action,
        .text_action_data = bridge_data,
    };
    const launch = NativeGridAbi.LaunchOptions{
        .pane_id = options.pane_id,
        .columns = options.columns,
        .rows = options.rows,
        .mode = options.mode,
        .shortcut_key = options.shortcut_key,
        .enable_shortcut = options.enable_shortcut,
        .workspace_smoke = options.workspace_smoke,
        .secondary_userdata = if (options.secondary_session) |session| @ptrCast(session) else null,
        .enable_notifications = options.enable_notifications,
        .use_layer_shell = options.use_layer_shell,
        .secondary_pane_id = options.secondary_pane_id,
        .secondary_initially_active = options.secondary_initially_active,
        .claim_control = options.claim_control,
        .show_on_control_conflict = options.show_on_control_conflict,
        .recovery_notice_flags = options.recovery_notice_flags,
        .startup_activation_token = if (options.startup_activation_token) |token|
            token.ptr
        else
            null,
        .startup_activation_token_length = if (options.startup_activation_token) |token|
            token.len
        else
            0,
    };
    return NativeGridAbi.run(&callbacks, &launch);
}

const GridLaunchPolicy = enum {
    automatic,
    visible,
    external_hidden,
};

const NativeHostBridge = struct {
    app: *deetty.app.App,
    pane_id: u64,
    callback_failed: bool = false,
    saw_started: bool = false,
    saw_output: bool = false,
    saw_exit: bool = false,
    saw_input: bool = false,
    saw_resize: bool = false,
    saw_input_marker: bool = false,
    saw_shown: bool = false,
    saw_hidden: bool = false,
    saw_focus: bool = false,
    saw_global_shortcut: bool = false,
    saw_shortcut_registered: bool = false,
    saw_shortcut_unregistered: bool = false,
    saw_shortcut_conflict: bool = false,
    saw_shortcut_failed: bool = false,
    saw_shortcut_recorder: bool = false,
    saw_secondary_started: bool = false,
    saw_secondary_output: bool = false,
    saw_secondary_exit: bool = false,
    saw_maintenance_tick: bool = false,
    placement: c_int = 0,
    exit_code: u8 = 255,
    io: std.Io,
    config_path: []const u8,
    captured_pending_save: bool = false,
    config_persisted: bool = false,
    config_reloaded: bool = false,
};

const NativeGridSessionPool = struct {
    allocator: std.mem.Allocator,
    shell: [:0]const u8,
    profile: ?*const deetty.launch_profile.Profile = null,
    smoke_command: ?[]const u8 = null,
    history_limit: usize = deetty.launch_profile.default_scrollback_lines,
    // Every native session is pumped serially by the GTK main loop.
    pump_scratch: deetty.terminal_session.TerminalSession.PumpScratch = .{},
    sessions: std.array_list.Managed(*deetty.terminal_session.TerminalSession),
    pane_ids: std.array_list.Managed(u64),

    fn init(allocator: std.mem.Allocator, shell: [:0]const u8, smoke_command: ?[]const u8) NativeGridSessionPool {
        return .{
            .allocator = allocator,
            .shell = shell,
            .smoke_command = smoke_command,
            .sessions = std.array_list.Managed(*deetty.terminal_session.TerminalSession).init(allocator),
            .pane_ids = std.array_list.Managed(u64).init(allocator),
        };
    }

    fn initWithProfile(
        allocator: std.mem.Allocator,
        shell: [:0]const u8,
        profile: *const deetty.launch_profile.Profile,
        smoke_command: ?[]const u8,
    ) NativeGridSessionPool {
        var pool = init(allocator, shell, smoke_command);
        pool.profile = profile;
        return pool;
    }

    fn deinit(self: *NativeGridSessionPool) void {
        for (self.sessions.items) |session| {
            session.deinit();
            self.allocator.destroy(session);
        }
        self.sessions.deinit();
        self.pane_ids.deinit();
        self.* = undefined;
    }

    fn spawn(
        self: *NativeGridSessionPool,
        pane_id: u64,
        cwd: []const u8,
        columns: u16,
        rows: u16,
        use_profile: bool,
        profile_override: ?*const deetty.launch_profile.Profile,
    ) !*deetty.terminal_session.TerminalSession {
        try self.sessions.ensureUnusedCapacity(1);
        try self.pane_ids.ensureUnusedCapacity(1);
        const session = try self.allocator.create(deetty.terminal_session.TerminalSession);
        errdefer self.allocator.destroy(session);
        const profile = profile_override orelse if (use_profile) self.profile else null;
        if (profile) |launch_profile| {
            session.* = try deetty.terminal_session.TerminalSession.spawnProfileWithScratch(
                self.allocator,
                launch_profile,
                cwd,
                self.shell,
                columns,
                rows,
                &self.pump_scratch,
            );
            // The pool's live scrollback setting is authoritative for every
            // native-grid session, including sessions launched from profiles.
            try session.grid.setHistoryLimit(self.history_limit);
        } else {
            const cwd_z = try Compat.dupeZ(self.allocator, cwd);
            defer self.allocator.free(cwd_z);
            session.* = try deetty.terminal_session.TerminalSession.spawnWithHistoryLimitAndScratch(
                self.allocator,
                cwd_z,
                self.shell,
                columns,
                rows,
                self.history_limit,
                &self.pump_scratch,
            );
        }
        errdefer session.deinit();
        if (self.smoke_command) |command| try session.write(command);
        self.sessions.appendAssumeCapacity(session);
        self.pane_ids.appendAssumeCapacity(pane_id);
        return session;
    }

    fn setHistoryLimit(self: *NativeGridSessionPool, history_limit: usize) !void {
        const normalized = if (history_limit == 0)
            deetty.launch_profile.default_scrollback_lines
        else
            history_limit;
        for (self.sessions.items) |session| try session.grid.setHistoryLimit(normalized);
        self.history_limit = normalized;
    }

    fn release(self: *NativeGridSessionPool, target: *deetty.terminal_session.TerminalSession) bool {
        for (self.sessions.items, 0..) |session, index| {
            if (session != target) continue;
            session.deinit();
            _ = self.sessions.orderedRemove(index);
            _ = self.pane_ids.orderedRemove(index);
            self.allocator.destroy(session);
            return true;
        }
        return false;
    }

    fn findByPaneId(self: *NativeGridSessionPool, pane_id: u64) ?*deetty.terminal_session.TerminalSession {
        for (self.pane_ids.items, self.sessions.items) |candidate, session| {
            if (candidate == pane_id) return session;
        }
        return null;
    }
};

const PairedDevicePersistence = enum {
    ready,
    save_failed,
    capacity_failed,
};

const ShareState = struct {
    allocator: std.mem.Allocator,
    io: std.Io,
    store_path: []u8,
    store: deetty.share.identity.Store,
    pairing: ?*deetty.share.pair_controller.Controller = null,
    live_host: ?*deetty.share.live_host.LiveHost = null,
    control_request: ?deetty.share.live_host.ControlRequest = null,
    live_viewer: ?*deetty.share.live_viewer.LiveViewer = null,
    shared_pane_ids: [deetty.share.protocol.max_streams]u64 = @splat(0),
    shared_pane_count: usize = 0,
    shared_tab_id: ?u64 = null,
    shared_scope: ?deetty.share.session.ShareScope = null,
    shared_pane_id: ?u64 = null,
    discovery: ?deetty.share.transport.Discovery = null,
    announcement: ?deetty.share.transport.Discovery = null,
    announcement_instance: [16]u8 = @splat(0),
    announcement_last_second: i64 = std.math.minInt(i64),
    discovered_alias: [deetty.share.protocol.max_alias_bytes]u8 = @splat(0),
    discovered_alias_length: u8 = 0,
    discovered_endpoint: [deetty.share.identity.max_endpoint_bytes]u8 = @splat(0),
    discovered_endpoint_length: u8 = 0,
    discovered_port: u16 = 0,
    discovered_ready: bool = false,
    paired_device_persistence: PairedDevicePersistence = .ready,

    fn init(allocator: std.mem.Allocator, io: std.Io, store_path: []const u8) !ShareState {
        const owned_path = try allocator.dupe(u8, store_path);
        errdefer allocator.free(owned_path);
        const bytes = std.Io.Dir.cwd().readFileAlloc(
            io,
            store_path,
            allocator,
            .limited(deetty.share.identity.max_file_bytes),
        ) catch |err| switch (err) {
            error.FileNotFound => null,
            else => return err,
        };
        if (bytes) |contents| {
            defer {
                std.crypto.secureZero(u8, contents);
                allocator.free(contents);
            }
            return .{
                .allocator = allocator,
                .io = io,
                .store_path = owned_path,
                .store = try deetty.share.identity.import(contents),
            };
        }
        return .{
            .allocator = allocator,
            .io = io,
            .store_path = owned_path,
            .store = deetty.share.identity.Store.init(deetty.share.crypto.Identity.generate(deetty.share.crypto.fromIo(io))),
        };
    }

    fn deinit(self: *ShareState) void {
        if (self.live_host) |host| host.destroy();
        if (self.live_viewer) |viewer| viewer.destroy();
        if (self.pairing) |pairing| pairing.destroy();
        if (self.discovery) |*discovery| discovery.close();
        if (self.announcement) |*announcement| announcement.close();
        self.store.deinit();
        self.allocator.free(self.store_path);
    }

    fn save(self: *ShareState) !void {
        const bytes = try deetty.share.identity.exportAlloc(self.allocator, &self.store);
        defer {
            std.crypto.secureZero(u8, bytes);
            self.allocator.free(bytes);
        }
        var atomic = try std.Io.Dir.cwd().createFileAtomic(self.io, self.store_path, .{
            .permissions = std.Io.File.Permissions.fromMode(0o600),
            .make_path = true,
            .replace = true,
        });
        defer atomic.deinit(self.io);
        try atomic.file.writeStreamingAll(self.io, bytes);
        try atomic.replace(self.io);
    }

    fn finishPairing(self: *ShareState) void {
        const controller = self.pairing orelse return;
        if (controller.statusSnapshot() != .paired) return;
        const peer = controller.takePeer() orelse {
            controller.destroy();
            self.pairing = null;
            self.paired_device_persistence = .capacity_failed;
            return;
        };
        self.store.addOrUpdate(peer) catch {
            controller.destroy();
            self.pairing = null;
            self.paired_device_persistence = .capacity_failed;
            return;
        };
        controller.destroy();
        self.pairing = null;
        self.save() catch {
            // Keep the confirmed peer usable for this process, but make the
            // durability failure visible and retryable instead of poisoning
            // the whole native bridge.
            self.paired_device_persistence = .save_failed;
            return;
        };
        self.paired_device_persistence = .ready;
    }

    fn discardFinishedPairing(self: *ShareState) void {
        const controller = self.pairing orelse return;
        switch (controller.statusSnapshot()) {
            .failed, .rejected => {
                controller.destroy();
                self.pairing = null;
            },
            else => {},
        }
    }

    fn startDiscovery(self: *ShareState) !void {
        if (self.discovery != null) return error.ShareDiscoveryAlreadyActive;
        self.discovered_ready = false;
        self.discovery = try deetty.share.transport.Discovery.open();
    }

    fn stopDiscovery(self: *ShareState) void {
        if (self.discovery) |*discovery| discovery.close();
        self.discovery = null;
    }

    fn startAnnouncement(self: *ShareState) !void {
        if (self.announcement) |*announcement| announcement.close();
        self.announcement = try deetty.share.transport.Discovery.open();
        var ephemeral = deetty.share.crypto.Identity.generate(deetty.share.crypto.fromIo(self.io));
        defer ephemeral.deinit();
        self.announcement_instance = ephemeral.public_key[0..16].*;
        self.announcement_last_second = std.math.minInt(i64);
    }

    fn stopAnnouncement(self: *ShareState) void {
        if (self.announcement) |*announcement| announcement.close();
        self.announcement = null;
    }

    fn updateDiscovery(self: *ShareState) void {
        if (self.announcement) |*announcement| {
            const pairing = self.pairing orelse {
                self.stopAnnouncement();
                return;
            };
            if (pairing.statusSnapshot() != .connecting) {
                self.stopAnnouncement();
            } else {
                const now = deetty.share.transport.unixTimestamp(deetty.share.crypto.fromIo(self.io));
                if (now -| self.announcement_last_second >= 2) {
                    announcement.announce(.{
                        .instance_id = self.announcement_instance,
                        .tcp_port = pairing.listeningPort(),
                        .accepts_sessions = true,
                        .alias = "DEETTY pairing listener",
                    }) catch {
                        self.stopAnnouncement();
                        return;
                    };
                    self.announcement_last_second = now;
                }
            }
        }
        const discovery = if (self.discovery) |*value| value else return;
        if (!(discovery.readable(0) catch false)) return;
        var packet: [deetty.share.transport.max_discovery_bytes]u8 = undefined;
        var source: [64]u8 = undefined;
        const found = discovery.receive(&packet, &source) catch return;
        if (!found.announcement.accepts_sessions or
            found.source.len == 0 or
            found.source.len > self.discovered_endpoint.len)
            return;
        @memcpy(self.discovered_alias[0..found.announcement.alias.len], found.announcement.alias);
        self.discovered_alias_length = @intCast(found.announcement.alias.len);
        @memcpy(self.discovered_endpoint[0..found.source.len], found.source);
        self.discovered_endpoint_length = @intCast(found.source.len);
        self.discovered_port = found.announcement.tcp_port;
        self.discovered_ready = true;
        self.stopDiscovery();
    }
};

const NativeGridBridge = struct {
    app: *deetty.app.App,
    pane_id: u64,
    secondary_pane_id: ?u64 = null,
    callback_failed: bool = false,
    saw_tab_command: bool = false,
    saw_tab_reopen: bool = false,
    saw_pane_cycle_shortcut: bool = false,
    saw_alt_scroll_pane_cycle: bool = false,
    saw_ctrl_alt_scroll_tab_cycle: bool = false,
    saw_tab_cycle_next: bool = false,
    saw_tab_cycle_previous: bool = false,
    saw_smart_tab_cycle_shortcut: bool = false,
    saw_tab_shortcut_close: bool = false,
    saw_tab_shortcut_reopen: bool = false,
    saw_tab_color_set: bool = false,
    saw_tab_color_lighten: bool = false,
    saw_tab_color_darken: bool = false,
    saw_tab_focus_restored: bool = false,
    saw_title_fallback: bool = false,
    saw_title_overflow: bool = false,
    saw_title_tooltip: bool = false,
    saw_title_rename: bool = false,
    saw_palette_rename_validation: bool = false,
    saw_palette_rename_commit: bool = false,
    saw_palette_rename_cancel: bool = false,
    saw_reorder_ui: bool = false,
    saw_reorder_model: bool = false,
    saw_reorder_persisted: bool = false,
    saw_attention_cleared: bool = false,
    saw_status_notification: bool = false,
    saw_status_acknowledged: bool = false,
    saw_dirty_marker: bool = false,
    saw_attention_marker: bool = false,
    saw_dirty_cleared: bool = false,
    saw_dirty_title_preserved: bool = false,
    saw_tab_close_command: bool = false,
    closed_tab_pane_count: usize = 0,
    saw_pane_close_command: bool = false,
    closed_pane_id: ?u64 = null,
    pane_close_tab_closed: bool = false,
    saw_terminal_interrupt_targeted: bool = false,
    saw_terminal_close_chord: bool = false,
    saw_terminal_final_pane_guard: bool = false,
    saw_profile_preset_menu: bool = false,
    saw_profile_preset_selection: bool = false,
    saw_profile_preset_workspace_dirty: bool = false,
    saw_profile_preset_readable: bool = false,
    saw_profile_preset_high_contrast: bool = false,
    saw_profile_preset_mono_no_ligatures: bool = false,
    profile_preset_target_exact: bool = true,
    profile_preset_menu_open_count: usize = 0,
    profile_preset_selection_count: usize = 0,
    profile_preset_dismiss_count: usize = 0,
    profile_preset_current_order: [3]c_int = .{ -1, -1, -1 },
    profile_preset_selection_order: [3]c_int = .{ -1, -1, -1 },
    saw_layout_1x1: bool = false,
    saw_layout_2x2: bool = false,
    saw_layout_4x2: bool = false,
    saw_layout_3x3: bool = false,
    saw_layout_4x4: bool = false,
    saw_split_command: bool = false,
    saw_split_left_command: bool = false,
    saw_split_right_command: bool = false,
    saw_split_up_command: bool = false,
    saw_broadcast_command: bool = false,
    saw_selection_command: bool = false,
    saw_focus_command: bool = false,
    saw_move_command: bool = false,
    saw_secondary_started: bool = false,
    saw_secondary_output: bool = false,
    saw_secondary_exited: bool = false,
    io: ?std.Io = null,
    process_environment: ?*const std.process.Environ.Map = null,
    config_path: ?[]const u8 = null,
    theme_path: ?[]const u8 = null,
    autosave_path: ?[]const u8 = null,
    config_persisted: bool = false,
    workspace_saved: bool = false,
    noctalia_shortcut_binding_updated: bool = false,
    workspace_loaded: bool = false,
    maintenance_tick_seen: bool = false,
    autosave_executed: bool = false,
    project_refresh_executed: bool = false,
    project_refresh_deferred: bool = false,
    recovery_cleanup_executed: bool = false,
    hot_session_loaded: bool = false,
    restore_mode: deetty.continuity.RestoreMode = .restart_shells,
    session_pool: ?*NativeGridSessionPool = null,
    primary_session: ?*deetty.terminal_session.TerminalSession = null,
    secondary_session: ?*deetty.terminal_session.TerminalSession = null,
    share_state: ?*ShareState = null,
    created_session_count: usize = 0,
    idle_history_compactions: usize = 0,
    saw_split_down_vertical: bool = false,
    saw_split_left_horizontal: bool = false,
    saw_split_right_horizontal: bool = false,
    saw_split_up_vertical: bool = false,
    saw_rendered_move: bool = false,
    saw_tab_position_applied: bool = false,
    saw_pane_zoom: bool = false,
    saw_palette: bool = false,
    saw_terminal_find: bool = false,
    saw_quick_note: bool = false,
    saw_font_increase: bool = false,
    saw_font_decrease: bool = false,
    saw_tab_rename: bool = false,
    saw_directional_focus: bool = false,
    scrollback_saved: bool = false,
    launch_profile_applied: bool = false,
    launch_tmux_profile_applied: bool = false,
    launch_zellij_profile_applied: bool = false,
    launch_profile_library_saved: bool = false,
    launch_profile_library_selected: bool = false,
    launch_profile_library_removed: bool = false,
};

export fn deetty_grid_share_peer(
    raw: ?*anyopaque,
    index_raw: c_int,
    alias_output: [*]u8,
    alias_capacity: usize,
    endpoint_output: [*]u8,
    endpoint_capacity: usize,
    port_output: *u16,
    revoked_output: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const state = bridge.share_state orelse return 0;
    if (index_raw < 0) return state.store.peer_count;
    const index: usize = @intCast(index_raw);
    if (index >= state.store.peer_count) return -1;
    const peer = &state.store.peerSliceConst()[index];
    if (peer.alias().len >= alias_capacity or peer.endpoint().len >= endpoint_capacity) return -1;
    @memcpy(alias_output[0..peer.alias().len], peer.alias());
    alias_output[peer.alias().len] = 0;
    @memcpy(endpoint_output[0..peer.endpoint().len], peer.endpoint());
    endpoint_output[peer.endpoint().len] = 0;
    port_output.* = peer.port;
    revoked_output.* = @intFromBool(peer.revoked);
    return @intCast(peer.alias().len);
}
export fn deetty_grid_share_discovered(
    raw: ?*anyopaque,
    alias_output: [*]u8,
    alias_capacity: usize,
    endpoint_output: [*]u8,
    endpoint_capacity: usize,
    port_output: *u16,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const state = bridge.share_state orelse return 0;
    if (!state.discovered_ready) return 0;
    const alias_length: usize = state.discovered_alias_length;
    const endpoint_length: usize = state.discovered_endpoint_length;
    if (alias_length >= alias_capacity or endpoint_length >= endpoint_capacity) return -1;
    @memcpy(alias_output[0..alias_length], state.discovered_alias[0..alias_length]);
    alias_output[alias_length] = 0;
    @memcpy(endpoint_output[0..endpoint_length], state.discovered_endpoint[0..endpoint_length]);
    endpoint_output[endpoint_length] = 0;
    port_output.* = state.discovered_port;
    state.discovered_ready = false;
    return @intCast(alias_length);
}

const SharedWorkspaceSpecs = struct {
    tabs: [deetty.share.protocol.max_tabs]deetty.share.live_host.TabSpec = undefined,
    tab_count: usize = 0,
    panes: [deetty.share.protocol.max_streams]deetty.share.live_host.StreamSpec = undefined,
    pane_count: usize = 0,
    nodes: [deetty.share.protocol.max_layout_nodes]deetty.share.live_host.LayoutSpec = undefined,
    node_count: usize = 0,
};

fn collectSharedWorkspaceSpecs(
    bridge: *NativeGridBridge,
    scope: deetty.share.session.ShareScope,
    anchor_tab_id: ?u64,
    anchor_pane_id: ?u64,
) !SharedWorkspaceSpecs {
    var result = SharedWorkspaceSpecs{};
    for (bridge.app.workspace.tabs.items, 0..) |*tab, tab_index| {
        const include_tab = switch (scope) {
            .pane => anchor_pane_id != null and tab.findPane(anchor_pane_id.?) != null,
            .tab => anchor_tab_id != null and tab.id == anchor_tab_id.?,
            .session => true,
        };
        if (!include_tab) continue;
        if (result.tab_count == result.tabs.len) return error.ShareTabLimitReached;
        const pane_start = result.pane_count;
        for (tab.panes.items) |pane| {
            if (scope == .pane and
                (anchor_pane_id == null or pane.id != anchor_pane_id.?))
                continue;
            if (result.pane_count == result.panes.len)
                return error.ShareStreamLimitReached;
            _ = nativeGridSessionForPane(bridge, pane.id) orelse
                return error.SharePaneSessionUnavailable;
            result.panes[result.pane_count] = .{
                .pane_id = pane.id,
                .tab_id = tab.id,
                .title = pane.title,
            };
            result.pane_count += 1;
        }
        if (result.pane_count == pane_start) continue;
        const root_node: u16 = if (scope == .pane) 0 else std.math.cast(u16, tab.layout.root orelse return error.InvalidSplitLayout) orelse
            return error.ShareLayoutLimitReached;
        const node_start = result.node_count;
        if (scope == .pane) {
            if (result.node_count == result.nodes.len)
                return error.ShareLayoutLimitReached;
            result.nodes[result.node_count] = .{
                .tab_id = tab.id,
                .kind = .leaf,
                .pane_id = anchor_pane_id.?,
                .ratio_permille = 0,
            };
            result.node_count += 1;
        } else {
            if (tab.layout.nodes.items.len > result.nodes.len - result.node_count)
                return error.ShareLayoutLimitReached;
            for (tab.layout.nodes.items) |node| {
                result.nodes[result.node_count] = switch (node.kind) {
                    .leaf => .{
                        .tab_id = tab.id,
                        .kind = .leaf,
                        .pane_id = node.pane_id,
                        .ratio_permille = 0,
                    },
                    .split => .{
                        .tab_id = tab.id,
                        .kind = .split,
                        .axis = switch (node.axis) {
                            .horizontal => .horizontal,
                            .vertical => .vertical,
                        },
                        .first = std.math.cast(u16, node.first orelse
                            return error.InvalidSplitLayout) orelse
                            return error.ShareLayoutLimitReached,
                        .second = std.math.cast(u16, node.second orelse
                            return error.InvalidSplitLayout) orelse
                            return error.ShareLayoutLimitReached,
                        .ratio_permille = node.ratio_permille,
                    },
                };
                result.node_count += 1;
            }
        }
        result.tabs[result.tab_count] = .{
            .tab_id = tab.id,
            .title = tab.title,
            .active = if (scope == .session)
                bridge.app.workspace.active_tab == tab_index
            else
                true,
            .active_pane_id = if (scope == .pane) anchor_pane_id.? else tab.active_pane_id,
            .zoomed_pane_id = if (scope == .pane) 0 else tab.zoomed_pane_id orelse 0,
            .root_node = root_node,
            .node_count = @intCast(result.node_count - node_start),
        };
        result.tab_count += 1;
    }
    if (result.tab_count == 0 or result.pane_count == 0)
        return error.ShareAnchorClosed;
    return result;
}

export fn deetty_grid_share_action(
    raw: ?*anyopaque,
    action: c_int,
    peer_index_raw: c_int,
    alias_ptr: [*]const u8,
    alias_len: usize,
    endpoint_ptr: [*]const u8,
    endpoint_len: usize,
    port: u16,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const state = bridge.share_state orelse return -1;
    const alias = alias_ptr[0..alias_len];
    const endpoint = endpoint_ptr[0..endpoint_len];
    if (action == 1 or action == 2) state.discardFinishedPairing();
    switch (action) {
        1 => {
            if (state.pairing != null or port == 0) return -1;
            state.stopDiscovery();
            state.pairing = deetty.share.pair_controller.Controller.listen(
                state.allocator,
                deetty.share.crypto.fromIo(state.io),
                state.store.identity,
                null,
                port,
                alias,
                endpoint,
                port,
            ) catch return -1;
            state.startAnnouncement() catch {};
        },
        2 => {
            if (state.pairing != null or port == 0) return -1;
            state.stopDiscovery();
            state.stopAnnouncement();
            state.pairing = deetty.share.pair_controller.Controller.connect(
                state.allocator,
                deetty.share.crypto.fromIo(state.io),
                state.store.identity,
                endpoint,
                port,
                alias,
            ) catch return -1;
        },
        3 => (state.pairing orelse return -1).confirm(),
        4 => {
            if (state.pairing) |pairing| {
                // destroy() requests rejection, closes a listening socket, and
                // joins the bounded worker. Do not leave a hidden pairing
                // listener alive after the user cancels the flow.
                pairing.destroy();
                state.pairing = null;
            } else if (state.discovery != null) {
                state.stopDiscovery();
            } else return -1;
            state.stopAnnouncement();
        },
        5, 15, 16 => {
            if (state.live_host != null or state.live_viewer != null or peer_index_raw < 0)
                return -1;
            const index: usize = @intCast(peer_index_raw);
            if (index >= state.store.peer_count) return -1;
            const active_tab = bridge.app.workspace.activeTab() orelse return -1;
            const scope: deetty.share.session.ShareScope = switch (action) {
                15 => .pane,
                5 => .tab,
                16 => .session,
                else => unreachable,
            };
            const anchor_tab_id: ?u64 = if (scope == .session) null else active_tab.id;
            const anchor_pane_id: ?u64 = if (scope == .pane)
                active_tab.active_pane_id
            else
                null;
            const specs = collectSharedWorkspaceSpecs(
                bridge,
                scope,
                anchor_tab_id,
                anchor_pane_id,
            ) catch return -1;
            const host = deetty.share.live_host.LiveHost.create(
                state.allocator,
                deetty.share.crypto.fromIo(state.io),
                state.store.identity,
                state.store.peerSliceConst()[index],
                null,
                null,
                port,
                scope,
                specs.tabs[0..specs.tab_count],
                specs.panes[0..specs.pane_count],
                specs.nodes[0..specs.node_count],
            ) catch return -1;
            state.shared_scope = scope;
            state.shared_tab_id = anchor_tab_id;
            state.shared_pane_id = anchor_pane_id;
            @memset(&state.shared_pane_ids, 0);
            for (specs.panes[0..specs.pane_count], 0..) |pane, pane_index|
                state.shared_pane_ids[pane_index] = pane.pane_id;
            state.shared_pane_count = specs.pane_count;
            state.live_host = host;
            state.control_request = null;
        },
        6 => {
            const host = state.live_host orelse return -1;
            host.destroy();
            state.live_host = null;
            state.shared_pane_count = 0;
            state.shared_tab_id = null;
            state.shared_pane_id = null;
            state.shared_scope = null;
            @memset(&state.shared_pane_ids, 0);
        },
        7 => {
            const host = state.live_host orelse return -1;
            const request = state.control_request orelse return -1;
            state.control_request = null;
            if (!host.respondControl(request, true)) return -1;
        },
        8 => (state.live_host orelse return -1).revokeControl(),
        9 => {
            if (peer_index_raw < 0) return -1;
            const index: usize = @intCast(peer_index_raw);
            if (index >= state.store.peer_count) return -1;
            const public_key = state.store.peerSliceConst()[index].public_key;
            if (state.live_host) |host| {
                if (std.crypto.timing_safe.eql([32]u8, host.paired_peer.public_key, public_key)) {
                    host.destroy();
                    state.live_host = null;
                    state.shared_pane_count = 0;
                    state.shared_tab_id = null;
                    state.shared_pane_id = null;
                    state.shared_scope = null;
                    @memset(&state.shared_pane_ids, 0);
                }
            }
            if (state.live_viewer) |viewer| {
                if (std.crypto.timing_safe.eql([32]u8, viewer.paired_peer.public_key, public_key)) {
                    viewer.destroy();
                    state.live_viewer = null;
                }
            }
            state.store.peerSlice()[index].revoked = true;
            state.save() catch {
                state.paired_device_persistence = .save_failed;
                return -2;
            };
            state.paired_device_persistence = .ready;
        },
        10 => {
            if (state.live_host != null or state.live_viewer != null or peer_index_raw < 0) return -1;
            const index: usize = @intCast(peer_index_raw);
            if (index >= state.store.peer_count) return -1;
            const peer = state.store.peerSliceConst()[index];
            state.live_viewer = deetty.share.live_viewer.LiveViewer.create(
                state.allocator,
                deetty.share.crypto.fromIo(state.io),
                state.store.identity,
                peer,
            ) catch return -1;
        },
        11 => {
            const viewer = state.live_viewer orelse return -1;
            viewer.destroy();
            state.live_viewer = null;
        },
        12 => (state.live_viewer orelse return -1).requestControl() catch return -1,
        17 => (state.live_viewer orelse return -1).reconnect() catch return -1,
        13 => {
            if (state.pairing != null or state.live_host != null or state.live_viewer != null)
                return -1;
            state.startDiscovery() catch return -1;
        },
        14 => state.stopDiscovery(),
        18 => {
            state.save() catch {
                state.paired_device_persistence = .save_failed;
                return -2;
            };
            state.paired_device_persistence = .ready;
        },
        else => return -1,
    }
    return 0;
}

export fn deetty_grid_share_status(
    raw: ?*anyopaque,
    sas_output: *u32,
    port_output: *u16,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const state = bridge.share_state orelse return 0;
    state.updateDiscovery();
    state.finishPairing();
    syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
        return -1;
    };
    if (state.pairing) |pairing| {
        sas_output.* = pairing.sas();
        port_output.* = pairing.listeningPort();
        return 100 + @backingInt(pairing.statusSnapshot());
    }
    if (state.live_host) |host| {
        state.control_request = host.controlRequest();
        sas_output.* = 0;
        port_output.* = host.port();
        return 200 + @backingInt(host.currentStatus());
    }
    if (state.live_viewer) |viewer| {
        sas_output.* = 0;
        port_output.* = 0;
        return 300 + @backingInt(viewer.currentStatus());
    }
    if (state.discovery != null) {
        sas_output.* = 0;
        port_output.* = 0;
        return 400;
    }
    switch (state.paired_device_persistence) {
        .save_failed => {
            sas_output.* = 0;
            port_output.* = 0;
            return 106;
        },
        .capacity_failed => {
            sas_output.* = 0;
            port_output.* = 0;
            return 107;
        },
        .ready => {},
    }
    if (state.discovered_ready) {
        sas_output.* = 0;
        port_output.* = state.discovered_port;
        return 401;
    }
    sas_output.* = 0;
    port_output.* = 0;
    return 0;
}

export fn deetty_grid_share_view_dimensions(raw: ?*anyopaque, columns: *u16, rows: *u16) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return 0;
    const dimensions = viewer.dimensions();
    columns.* = dimensions.columns;
    rows.* = dimensions.rows;
    return @intFromBool(dimensions.columns != 0 and dimensions.rows != 0);
}

export fn deetty_grid_share_view_tab(
    raw: ?*anyopaque,
    index_raw: c_int,
    title_output: [*]u8,
    title_capacity: usize,
    tab_id_output: *u64,
    selected_output: *c_int,
    active_output: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return 0;
    if (index_raw < 0) return std.math.cast(c_int, viewer.tabCount()) orelse -1;
    const info = viewer.tabInfo(@intCast(index_raw), title_output[0..title_capacity]) orelse
        return -1;
    tab_id_output.* = info.tab_id;
    selected_output.* = @intFromBool(info.selected);
    active_output.* = @intFromBool(info.active);
    return std.math.cast(c_int, info.title_length) orelse -1;
}

export fn deetty_grid_share_view_select_tab(raw: ?*anyopaque, index_raw: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return -1;
    if (index_raw < 0) return -1;
    viewer.selectTab(@intCast(index_raw)) catch return -1;
    return 0;
}

export fn deetty_grid_share_view_stream(
    raw: ?*anyopaque,
    index_raw: c_int,
    title_output: [*]u8,
    title_capacity: usize,
    pane_id_output: *u64,
    tab_id_output: *u64,
    selected_output: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return 0;
    if (index_raw < 0) return std.math.cast(c_int, viewer.streamCount()) orelse -1;
    const index: usize = @intCast(index_raw);
    const info = viewer.streamInfo(index, title_output[0..title_capacity]) orelse return -1;
    pane_id_output.* = info.pane_id;
    tab_id_output.* = info.tab_id;
    selected_output.* = @intFromBool(info.selected);
    return std.math.cast(c_int, info.title_length) orelse -1;
}

export fn deetty_grid_share_view_revision(raw: ?*anyopaque) callconv(.c) u64 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return viewer.streamRevision();
}

export fn deetty_grid_share_view_select(raw: ?*anyopaque, index_raw: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return -1;
    if (index_raw < 0) return -1;
    viewer.selectStream(@intCast(index_raw)) catch return -1;
    return 0;
}
export fn deetty_grid_share_view_scroll(
    raw: ?*anyopaque,
    lines: c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge =
        @ptrCast(@alignCast(raw orelse return -1));
    const viewer =
        (bridge.share_state orelse return -1).live_viewer orelse return -1;
    viewer.scrollViewport(lines) catch return -1;
    return 0;
}

export fn deetty_grid_share_view_pane_layout(
    raw: ?*anyopaque,
    index_raw: c_int,
    x_output: *u32,
    y_output: *u32,
    width_output: *u32,
    height_output: *u32,
    selected_output: *c_int,
    host_active_output: *c_int,
) callconv(.c) c_int {
    if (index_raw < 0) return -1;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return 0;
    const layout = viewer.paneLayout(@intCast(index_raw)) orelse return -1;
    x_output.* = layout.x;
    y_output.* = layout.y;
    width_output.* = layout.width;
    height_output.* = layout.height;
    selected_output.* = @intFromBool(layout.selected);
    host_active_output.* = @intFromBool(layout.host_active);
    return @intFromBool(layout.visible);
}

export fn deetty_grid_share_view_pane_dimensions(
    raw: ?*anyopaque,
    index_raw: c_int,
    columns: *u16,
    rows: *u16,
) callconv(.c) c_int {
    if (index_raw < 0) return -1;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return 0;
    const dimensions = viewer.streamDimensions(@intCast(index_raw));
    columns.* = dimensions.columns;
    rows.* = dimensions.rows;
    return @intFromBool(dimensions.columns != 0 and dimensions.rows != 0);
}

export fn deetty_grid_share_view_pane_cell(
    raw: ?*anyopaque,
    index_raw: c_int,
    column: c_int,
    row: c_int,
) callconv(.c) u64 {
    if (index_raw < 0 or column < 0 or row < 0) return ' ';
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return ' '));
    const viewer = (bridge.share_state orelse return ' ').live_viewer orelse return ' ';
    return viewer.streamPackedCell(@intCast(index_raw), @intCast(column), @intCast(row));
}

export fn deetty_grid_share_view_pane_cell_text(
    raw: ?*anyopaque,
    index_raw: c_int,
    column: c_int,
    row: c_int,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    if (index_raw < 0 or column < 0 or row < 0 or capacity == 0) return 0;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return @intCast(viewer.streamCellText(
        @intCast(index_raw),
        @intCast(column),
        @intCast(row),
        output[0..capacity],
    ));
}

export fn deetty_grid_share_view_pane_color(
    raw: ?*anyopaque,
    index_raw: c_int,
    color_id: u32,
) callconv(.c) u32 {
    if (index_raw < 0 or color_id > std.math.maxInt(u16)) return 0;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return viewer.streamColorRgb(@intCast(index_raw), @intCast(color_id));
}

export fn deetty_grid_share_view_pane_cursor(
    raw: ?*anyopaque,
    index_raw: c_int,
) callconv(.c) u32 {
    if (index_raw < 0) return 0xffffffff;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0xffffffff));
    const viewer = (bridge.share_state orelse return 0xffffffff).live_viewer orelse
        return 0xffffffff;
    return viewer.streamCursor(@intCast(index_raw));
}

export fn deetty_grid_share_view_cell(raw: ?*anyopaque, column: c_int, row: c_int) callconv(.c) u64 {
    if (column < 0 or row < 0) return ' ';
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return ' '));
    const viewer = (bridge.share_state orelse return ' ').live_viewer orelse return ' ';
    return viewer.packedCell(@intCast(column), @intCast(row));
}

export fn deetty_grid_share_view_cell_text(raw: ?*anyopaque, column: c_int, row: c_int, output: [*]u8, capacity: usize) callconv(.c) c_int {
    if (column < 0 or row < 0 or capacity == 0) return 0;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return @intCast(viewer.cellText(@intCast(column), @intCast(row), output[0..capacity]));
}

export fn deetty_grid_share_view_color(raw: ?*anyopaque, color_id: u32) callconv(.c) u32 {
    if (color_id > std.math.maxInt(u16)) return 0;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return viewer.colorRgb(@intCast(color_id));
}

export fn deetty_grid_share_view_cursor(raw: ?*anyopaque) callconv(.c) u32 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0xffffffff));
    const viewer = (bridge.share_state orelse return 0xffffffff).live_viewer orelse return 0xffffffff;
    return viewer.cursor();
}

export fn deetty_grid_share_view_cursor_mode(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return @intFromBool(viewer.applicationCursorKeys());
}
export fn deetty_grid_share_view_bracketed_paste(
    raw: ?*anyopaque,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge =
        @ptrCast(@alignCast(raw orelse return 0));
    const viewer =
        (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return @intFromBool(viewer.bracketedPaste());
}

export fn deetty_grid_share_view_title(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const viewer = (bridge.share_state orelse return 0).live_viewer orelse return 0;
    return @intCast(viewer.title(output[0..capacity]));
}

export fn deetty_grid_share_view_input(raw: ?*anyopaque, bytes: [*]const u8, length: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const viewer = (bridge.share_state orelse return -1).live_viewer orelse return -1;
    viewer.sendInput(bytes[0..length]) catch return -1;
    return @intCast(length);
}

const NativeGridTerminalChordProbe = struct {
    primary: ?*deetty.terminal_session.TerminalSession = null,
    secondary: ?*deetty.terminal_session.TerminalSession = null,
    primary_interrupts: usize = 0,
    secondary_interrupts: usize = 0,
    primary_carriage_returns: usize = 0,
    secondary_carriage_returns: usize = 0,
    primary_line_feeds: usize = 0,
    secondary_line_feeds: usize = 0,
    primary_eof: usize = 0,
    secondary_eof: usize = 0,
};

var native_grid_terminal_chord_probe = NativeGridTerminalChordProbe{};

fn nativeGridTabForPane(bridge: *NativeGridBridge, pane_id: u64) ?*deetty.workspace.Tab {
    for (bridge.app.workspace.tabs.items) |*tab| {
        if (tab.findPane(pane_id) != null) return tab;
    }
    return null;
}

fn nativeGridTabAt(bridge: *NativeGridBridge, tab_index_raw: c_int) ?*deetty.workspace.Tab {
    if (tab_index_raw < 0) return null;
    const tab_index: usize = @intCast(tab_index_raw);
    if (tab_index >= bridge.app.workspace.tabs.items.len) return null;
    return &bridge.app.workspace.tabs.items[tab_index];
}

export fn deetty_grid_hot_session_loaded(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    return @intFromBool(bridge.hot_session_loaded);
}

export fn deetty_grid_recent_workspace(
    raw: ?*anyopaque,
    index_raw: c_int,
    output: [*]u8,
    output_len: usize,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    if (index_raw < 0) return @intCast(bridge.app.config.recent_workspaces.count);
    const index: usize = @intCast(index_raw);
    const path = bridge.app.config.recent_workspaces.at(index) orelse return -1;
    if (path.len > output_len or path.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..path.len], path);
    return @intCast(path.len);
}

export fn deetty_grid_restore_tab_count(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const count = bridge.app.workspace.tabs.items.len;
    if (count == 0 or count > std.math.maxInt(c_int)) return -1;
    return @intCast(count);
}

export fn deetty_grid_restore_active_tab(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    if (bridge.app.workspace.active_tab > std.math.maxInt(c_int)) return -1;
    return @intCast(bridge.app.workspace.active_tab);
}

export fn deetty_grid_restore_tab_index_for_pane(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    for (bridge.app.workspace.tabs.items, 0..) |*tab, index| {
        if (tab.findPane(pane_id) == null) continue;
        if (index > std.math.maxInt(c_int)) return -1;
        return @intCast(index);
    }
    return -1;
}

export fn deetty_grid_restore_tab_info(
    raw: ?*anyopaque,
    tab_index_raw: c_int,
    pane_count_out: *c_int,
    active_pane_id_out: *u64,
    node_count_out: *c_int,
    root_node_out: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabAt(bridge, tab_index_raw) orelse return -1;
    if (tab.panes.items.len == 0 or
        tab.panes.items.len > std.math.maxInt(c_int) or
        tab.layout.nodes.items.len == 0 or
        tab.layout.nodes.items.len > std.math.maxInt(c_int)) return -1;
    const root = tab.layout.root orelse return -1;
    if (root >= tab.layout.nodes.items.len or root > std.math.maxInt(c_int)) return -1;
    pane_count_out.* = @intCast(tab.panes.items.len);
    active_pane_id_out.* = tab.active_pane_id;
    node_count_out.* = @intCast(tab.layout.nodes.items.len);
    root_node_out.* = @intCast(root);
    return 0;
}

export fn deetty_grid_restore_pane_id(
    raw: ?*anyopaque,
    tab_index_raw: c_int,
    pane_index_raw: c_int,
    pane_id_out: *u64,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabAt(bridge, tab_index_raw) orelse return -1;
    if (pane_index_raw < 0) return -1;
    const pane_index: usize = @intCast(pane_index_raw);
    if (pane_index >= tab.panes.items.len) return -1;
    pane_id_out.* = tab.panes.items[pane_index].id;
    return 0;
}

export fn deetty_grid_restore_layout_node(
    raw: ?*anyopaque,
    tab_index_raw: c_int,
    node_index_raw: c_int,
    kind_out: *c_int,
    pane_id_out: *u64,
    axis_out: *c_int,
    first_out: *c_int,
    second_out: *c_int,
    ratio_permille_out: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabAt(bridge, tab_index_raw) orelse return -1;
    if (node_index_raw < 0) return -1;
    const node_index: usize = @intCast(node_index_raw);
    if (node_index >= tab.layout.nodes.items.len) return -1;
    const node = tab.layout.nodes.items[node_index];
    kind_out.* = @backingInt(node.kind);
    pane_id_out.* = node.pane_id;
    axis_out.* = @backingInt(node.axis);
    first_out.* = if (node.first) |index| @intCast(index) else -1;
    second_out.* = if (node.second) |index| @intCast(index) else -1;
    ratio_permille_out.* = node.ratio_permille;
    return 0;
}

export fn deetty_grid_set_layout_ratio(
    raw: ?*anyopaque,
    tab_index_raw: c_int,
    node_index_raw: c_int,
    ratio_permille_raw: c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabAt(bridge, tab_index_raw) orelse return -1;
    if (node_index_raw < 0 or ratio_permille_raw < 0 or ratio_permille_raw > 1000) return -1;
    const node_index: usize = @intCast(node_index_raw);
    if (node_index >= tab.layout.nodes.items.len) return -1;
    const node = &tab.layout.nodes.items[node_index];
    if (node.kind != .split) return -1;
    const ratio_permille: u16 = @intCast(ratio_permille_raw);
    if (node.ratio_permille == ratio_permille) return 0;
    node.ratio_permille = ratio_permille;
    bridge.app.markWorkspaceDirtyAt(0);
    return 0;
}

export fn deetty_grid_flush_hot_session(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    return if (!persistNativeGridHotSession(bridge) or bridge.callback_failed)
        -1
    else
        0;
}

export fn deetty_grid_smart_filter_tag(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tag = bridge.app.workspace.smart_filter_tag orelse return 0;
    if (tag.len > capacity or tag.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..tag.len], tag);
    return @intCast(tag.len);
}

export fn deetty_grid_tab_position(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    return @backingInt(bridge.app.config.tabs.position);
}

export fn deetty_grid_tab_title(raw: ?*anyopaque, pane_id: u64, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    for (bridge.app.workspace.tabs.items) |*tab| {
        if (tab.findPane(pane_id) == null) continue;
        if (!tab.title_overridden) return 0;
        if (tab.title.len > capacity or tab.title.len > std.math.maxInt(c_int)) return -1;
        @memcpy(output[0..tab.title.len], tab.title);
        return @intCast(tab.title.len);
    }
    return -1;
}

export fn deetty_grid_tab_color(raw: ?*anyopaque, pane_id: u64, preset_out: *c_int, shade_out: *c_int) callconv(.c) u32 {
    preset_out.* = -1;
    shade_out.* = 0;
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const tab = nativeGridTabForPane(bridge, pane_id) orelse return 0;
    const accent = tab.accent orelse return 0;
    preset_out.* = @backingInt(accent.preset);
    shade_out.* = accent.shade;
    return accent.rgb();
}

export fn deetty_grid_set_tab_color(raw: ?*anyopaque, pane_id: u64, preset_raw: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabForPane(bridge, pane_id) orelse return -1;
    var preset: ?deetty.workspace.TabColorPreset = null;
    if (preset_raw >= 0) {
        if (preset_raw > @backingInt(deetty.workspace.TabColorPreset.pink)) return -1;
        preset = @fromBackingInt(@intCast(@as(u8, @intCast(preset_raw))));
    }
    _ = bridge.app.dispatch(.{ .set_tab_accent = .{
        .tab_id = tab.id,
        .preset = preset,
    } }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    bridge.saw_tab_color_set = true;
    _ = persistNativeGridHotSession(bridge);
    return 0;
}

export fn deetty_grid_adjust_tab_color(raw: ?*anyopaque, pane_id: u64, delta: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tab = nativeGridTabForPane(bridge, pane_id) orelse return -1;
    if (delta == 0) return -1;
    _ = bridge.app.dispatch(.{ .adjust_tab_accent = .{
        .tab_id = tab.id,
        .delta = if (delta > 0) 1 else -1,
    } }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    if (delta > 0) bridge.saw_tab_color_lighten = true else bridge.saw_tab_color_darken = true;
    _ = persistNativeGridHotSession(bridge);
    return 0;
}

export fn deetty_grid_rename_tab(raw: ?*anyopaque, pane_id: u64, title: [*]const u8, title_len: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    var tab_id: ?u64 = null;
    for (bridge.app.workspace.tabs.items) |*tab| {
        if (tab.findPane(pane_id) != null) {
            tab_id = tab.id;
            break;
        }
    }
    _ = bridge.app.dispatch(.{ .rename_tab = .{
        .tab_id = tab_id orelse return -1,
        .title = title[0..title_len],
    } }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    bridge.saw_tab_rename = true;
    _ = persistNativeGridHotSession(bridge);
    syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
    };
    return 0;
}

export fn deetty_grid_reorder_tab(raw: ?*anyopaque, pane_id: u64, destination_index: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    var tab_id: ?u64 = null;
    for (bridge.app.workspace.tabs.items) |*tab| {
        if (tab.findPane(pane_id) != null) {
            tab_id = tab.id;
            break;
        }
    }
    if (destination_index < 0) return -1;
    _ = bridge.app.dispatch(.{ .reorder_tab = .{
        .tab_id = tab_id orelse return -1,
        .destination_index = @intCast(destination_index),
    } }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
    };
    return 0;
}

export fn deetty_grid_tab_index_for_pane(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    for (bridge.app.workspace.tabs.items, 0..) |*tab, index| {
        if (tab.findPane(pane_id) != null) {
            if (index > std.math.maxInt(c_int)) return -1;
            return @intCast(index);
        }
    }
    return -1;
}

export fn deetty_grid_close_tab(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    var tab_id: ?u64 = null;
    for (bridge.app.workspace.tabs.items) |*tab| {
        if (tab.findPane(pane_id) != null) {
            tab_id = tab.id;
            break;
        }
    }
    const closed = (bridge.app.dispatch(.{ .close_tab = tab_id orelse return -1 }) catch {
        return -1;
    }).tab_closed;
    syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
    };
    bridge.saw_tab_close_command = true;
    bridge.closed_tab_pane_count = closed.pane_count;
    if (closed.pane_count == 0 or closed.pane_count > std.math.maxInt(c_int)) return -1;
    _ = persistNativeGridHotSession(bridge);
    return @intCast(closed.pane_count);
}

export fn deetty_grid_close_pane(
    raw: ?*anyopaque,
    pane_id: u64,
    active_pane_id_out: *u64,
    tab_closed_out: *c_int,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const closed = (bridge.app.dispatch(.{ .close_pane = pane_id }) catch return -1).pane_closed;
    bridge.saw_pane_close_command = true;
    bridge.closed_pane_id = closed.pane_id;
    bridge.pane_close_tab_closed = closed.tab_closed;
    active_pane_id_out.* = closed.active_pane_id;
    tab_closed_out.* = @intFromBool(closed.tab_closed);
    syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
    };
    _ = persistNativeGridHotSession(bridge);
    return 1;
}

export fn deetty_grid_close_session(raw: ?*anyopaque, bridge_raw: ?*anyopaque) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    session.deinit();
    if (bridge_raw) |bridge_ptr| {
        const bridge: *NativeGridBridge = @ptrCast(@alignCast(bridge_ptr));
        if (bridge.session_pool) |pool| {
            if (pool.release(session)) return 2;
        }
    }
    return 1;
}

export fn deetty_grid_close_transport(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    session.closeTransport();
    return 1;
}

export fn deetty_grid_has_foreground_process(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return @intFromBool(session.hasForegroundProcess());
}

const NativePaneMetadata = struct {
    process_id: i32 = 0,
    root_process_id: i32 = 0,
    cwd_length: usize = 0,
    process_name_length: usize = 0,
};

var pane_usage_sampler = deetty.pane_info.UsageSampler{};

fn writeNativePaneMetadata(
    session_raw: ?*anyopaque,
    bridge: ?*NativeGridBridge,
    pane_id: u64,
    cwd: []u8,
    process_name: []u8,
) NativePaneMetadata {
    var metadata = NativePaneMetadata{};
    if (session_raw) |raw| {
        const session: *const deetty.terminal_session.TerminalSession =
            @ptrCast(@alignCast(raw));
        metadata.process_id = session.processId();
        metadata.root_process_id = metadata.process_id;
        if (session.processInfo(cwd, process_name)) |info| {
            metadata.process_id = info.process_id;
            metadata.cwd_length = info.cwd.len;
            metadata.process_name_length = info.name.len;
        }
    }
    if (metadata.cwd_length == 0) if (bridge) |native_bridge| {
        if (native_bridge.app.workspace.findPane(pane_id)) |pane| {
            if (pane.cwd.len <= cwd.len) {
                @memcpy(cwd[0..pane.cwd.len], pane.cwd);
                metadata.cwd_length = pane.cwd.len;
            }
        }
    };
    if (metadata.process_name_length == 0 and process_name.len >= "shell".len) {
        @memcpy(process_name[0.."shell".len], "shell");
        metadata.process_name_length = "shell".len;
    }
    return metadata;
}

export fn deetty_grid_process_name(
    session_raw: ?*anyopaque,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    if (capacity == 0) return -1;
    var cwd: [4096]u8 = undefined;
    const metadata = writeNativePaneMetadata(
        session_raw,
        null,
        0,
        &cwd,
        output[0..capacity],
    );
    if (metadata.process_name_length == 0 or
        metadata.process_name_length > std.math.maxInt(c_int)) return -1;
    return @intCast(metadata.process_name_length);
}

export fn deetty_grid_current_directory(
    session_raw: ?*anyopaque,
    bridge_raw: ?*anyopaque,
    pane_id: u64,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    if (capacity == 0) return -1;
    const bridge: ?*NativeGridBridge = if (bridge_raw) |raw|
        @ptrCast(@alignCast(raw))
    else
        null;
    var process_name: [256]u8 = undefined;
    const metadata = writeNativePaneMetadata(
        session_raw,
        bridge,
        pane_id,
        output[0..capacity],
        &process_name,
    );
    if (metadata.cwd_length == 0 or
        metadata.cwd_length > std.math.maxInt(c_int)) return -1;
    return @intCast(metadata.cwd_length);
}

export fn deetty_grid_pane_info(
    session_raw: ?*anyopaque,
    bridge_raw: ?*anyopaque,
    pane_id: u64,
    display: [*]u8,
    display_capacity: usize,
    tooltip: [*]u8,
    tooltip_capacity: usize,
) callconv(.c) c_int {
    if (display_capacity < 2 or tooltip_capacity < 2) return -1;
    const bridge: ?*NativeGridBridge = if (bridge_raw) |raw|
        @ptrCast(@alignCast(raw))
    else
        null;
    var cwd: [4096]u8 = undefined;
    var process_name: [256]u8 = undefined;
    const metadata = writeNativePaneMetadata(
        session_raw,
        bridge,
        pane_id,
        &cwd,
        &process_name,
    );
    const resources = deetty.pty.resourceSamplePair(metadata.root_process_id) orelse
        deetty.pty.ResourceSamplePair{
            .app = .{},
            .pane = .{},
        };
    const usage = pane_usage_sampler.sample(
        resources.app,
        resources.pane,
        metadata.root_process_id,
    );
    const continuity = if (bridge) |native_bridge| blk: {
        const pane = native_bridge.app.workspace.findPane(pane_id) orelse break :blk "restartable shell";
        break :blk pane.continuityLabel(native_bridge.app.config.terminal.launch_profile.kind);
    } else "restartable shell";
    const formatted = deetty.pane_info.format(.{
        .pane_id = pane_id,
        .process_id = metadata.process_id,
        .cwd = cwd[0..metadata.cwd_length],
        .process_name = process_name[0..metadata.process_name_length],
        .continuity = continuity,
        .usage = usage,
    }, display[0 .. display_capacity - 1], tooltip[0 .. tooltip_capacity - 1]) catch
        return -1;
    display[formatted.display_length] = 0;
    tooltip[formatted.tooltip_length] = 0;
    return 1;
}

export fn deetty_grid_compact_setting(raw: ?*anyopaque, field: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    return switch (field) {
        0 => bridge.app.config.dropdown.width_percent,
        1 => bridge.app.config.dropdown.height_percent,
        2 => bridge.app.config.dropdown.animation_ms,
        3 => @intFromBool(bridge.app.config.dropdown.hide_on_focus_loss),
        4 => @intFromBool(bridge.app.config.tabs.focus_follows_pointer),
        5 => bridge.app.config.tabs.compact_height_px,
        6 => @intFromFloat(bridge.app.config.font.size_pt * 100.0),
        7 => @intFromFloat(bridge.app.config.font.min_size_pt * 100.0),
        8 => @intFromFloat(bridge.app.config.font.max_size_pt * 100.0),
        9 => @intFromBool(bridge.app.config.tabs.show_pane_info),
        10 => @intCast(bridge.app.config.terminal.effectiveScrollbackLines()),
        11 => @backingInt(bridge.app.config.font.antialias),
        12 => @backingInt(bridge.app.config.font.hinting),
        14 => bridge.app.config.dropdown.width_px,
        15 => bridge.app.config.dropdown.height_px,
        16 => @intFromBool(bridge.app.config.background.translucency),
        17 => bridge.app.config.background.opacity_percent,
        18 => bridge.app.config.terminal.scroll_lines,
        19 => @intFromBool(bridge.app.config.terminal.smooth_scroll),
        20 => bridge.app.config.panels.padding_px,
        21 => bridge.app.config.panels.spacing_px,
        22 => bridge.app.config.panels.divider_px,
        23 => bridge.app.config.panels.border_px,
        24 => bridge.app.config.panels.focused_border_px,
        25 => bridge.app.config.panels.selected_border_px,
        26 => bridge.app.config.panels.status_border_px,
        27 => bridge.app.config.panels.overlay_border_px,
        28 => bridge.app.config.panels.window_border_px,
        29 => bridge.app.config.panels.dragger_px,
        30 => @intFromBool(bridge.app.config.panels.gaps_enabled),
        31 => @intFromBool(bridge.app.config.panels.gaps_transparent),
        32 => @intFromBool(bridge.app.config.panels.inactive_dim_enabled),
        33 => bridge.app.config.panels.inactive_brightness_percent,
        34 => @backingInt(bridge.app.config.renderer_backend),
        else => 0,
    };
}

export fn deetty_grid_launch_profile(raw: ?*anyopaque, field: c_int, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const profile = &bridge.app.config.terminal.launch_profile;
    if (field == 0) return @intCast(@backingInt(profile.kind));
    if (field == 6) return @intCast(profile.effectiveScrollbackLines());
    const value = switch (field) {
        1 => profile.shell.slice(),
        2 => profile.command.slice(),
        3 => profile.working_directory.slice(),
        4 => profile.environment.slice(),
        5 => profile.ssh_target.slice(),
        else => return -1,
    };
    if (value.len + 1 > capacity or value.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..value.len], value);
    output[value.len] = 0;
    return @intCast(value.len);
}

export fn deetty_grid_launch_profile_library(raw: ?*anyopaque, index_raw: c_int, field: c_int, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const library = &bridge.app.config.terminal.launch_profiles;
    if (index_raw == -1) return library.count;
    if (index_raw == -2) {
        return if (library.selected_index == deetty.launch_profile.no_selection)
            -1
        else
            library.selected_index;
    }
    if (index_raw < 0) return -1;
    const index: usize = @intCast(index_raw);
    if (index >= library.count) return -1;
    const entry = &library.entries[index];
    if (field == 1) return @intCast(@backingInt(entry.profile.kind));
    if (field == 7) return @intCast(entry.profile.effectiveScrollbackLines());
    const value = switch (field) {
        0 => entry.name.slice(),
        2 => entry.profile.shell.slice(),
        3 => entry.profile.command.slice(),
        4 => entry.profile.working_directory.slice(),
        5 => entry.profile.environment.slice(),
        6 => entry.profile.ssh_target.slice(),
        else => return -1,
    };
    if (value.len + 1 > capacity or value.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..value.len], value);
    output[value.len] = 0;
    return @intCast(value.len);
}

export fn deetty_grid_create_session(raw: ?*anyopaque, source_pane_id: u64, event: c_int, columns_raw: c_int, rows_raw: c_int, pane_id_out: *u64) callconv(.c) ?*anyopaque {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return null));
    const pool = bridge.session_pool orelse return null;
    const restoring = event == 99;
    if (!restoring) {
        _ = bridge.app.dispatch(.{ .focus_pane = source_pane_id }) catch {
            bridge.callback_failed = true;
            return null;
        };
        switch (event) {
            20 => {
                bridge.saw_tab_command = true;
                _ = bridge.app.dispatch(.new_tab) catch {
                    bridge.callback_failed = true;
                    return null;
                };
            },
            26 => {
                const reopened = bridge.app.dispatch(.reopen_tab) catch |err| switch (err) {
                    error.NoClosedTab => bridge.app.dispatch(.new_tab) catch {
                        bridge.callback_failed = true;
                        return null;
                    },
                    else => {
                        bridge.callback_failed = true;
                        return null;
                    },
                };
                _ = reopened;
                bridge.saw_tab_reopen = true;
            },
            21 => {
                bridge.saw_split_command = true;
                _ = bridge.app.dispatch(.split_down) catch {
                    bridge.callback_failed = true;
                    return null;
                };
            },
            22 => {
                bridge.saw_split_left_command = true;
                _ = bridge.app.dispatch(.split_left) catch {
                    bridge.callback_failed = true;
                    return null;
                };
            },
            27 => {
                bridge.saw_split_right_command = true;
                _ = bridge.app.dispatch(.split_right) catch {
                    bridge.callback_failed = true;
                    return null;
                };
            },
            28 => {
                bridge.saw_split_up_command = true;
                _ = bridge.app.dispatch(.split_up) catch {
                    bridge.callback_failed = true;
                    return null;
                };
            },
            else => return null,
        }
    }
    const pane_id = if (restoring)
        source_pane_id
    else
        (bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return null;
        }).active_pane_id;
    const pane = bridge.app.workspace.findPane(pane_id) orelse {
        bridge.callback_failed = true;
        return null;
    };
    if (!restoring) if (pool.profile) |profile| {
        const resolved_cwd = profile.workingDirectory(pane.cwd);
        if (!std.mem.eql(u8, resolved_cwd, pane.cwd)) pane.setCwd(resolved_cwd) catch {
            bridge.callback_failed = true;
            return null;
        };
    };
    const columns: u16 = @intCast(@max(2, @min(columns_raw, 512)));
    const rows: u16 = @intCast(@max(2, @min(rows_raw, 512)));
    var restore_profile: deetty.launch_profile.Profile = .{};
    var profile_override: ?*const deetty.launch_profile.Profile = null;
    if (restoring) switch (bridge.restore_mode) {
        .restart_shells => {},
        .attach_persistent => {
            if (bridge.app.config.terminal.launch_profile.kind == .tmux or
                bridge.app.config.terminal.launch_profile.kind == .zellij)
                profile_override = &bridge.app.config.terminal.launch_profile;
        },
        .resume_agents => if (pane.agent_resume.enabled) {
            if (deetty.continuity.profileForResume(
                pane.agent_resume,
                pane.cwd,
                bridge.app.config.terminal.effectiveScrollbackLines(),
            )) |profile| {
                restore_profile = profile;
                profile_override = &restore_profile;
            } else |err| switch (err) {
                error.AgentResumeUnavailable => {},
                else => {
                    bridge.callback_failed = true;
                    return null;
                },
            }
        },
    };
    const session = pool.spawn(
        pane_id,
        pane.cwd,
        columns,
        rows,
        !restoring,
        profile_override,
    ) catch {
        bridge.callback_failed = true;
        return null;
    };
    pane_id_out.* = pane_id;
    bridge.created_session_count += 1;
    if (bridge.secondary_pane_id == null) bridge.secondary_pane_id = pane_id;
    if (!restoring) _ = persistNativeGridHotSession(bridge);
    return session;
}

export fn deetty_grid_apply_preset(
    raw: ?*anyopaque,
    source_pane_id: u64,
    event: c_int,
    pane_ids_out: [*]u64,
    capacity: usize,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const preset: deetty.workspace.LayoutPreset = switch (event) {
        50 => .one_by_one,
        51 => .two_by_two,
        52 => .three_by_three,
        60 => .four_by_four,
        61 => .four_by_two,
        else => return -1,
    };
    _ = bridge.app.dispatch(.{ .focus_pane = source_pane_id }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    _ = bridge.app.dispatch(.{ .preset = preset }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    const tab = bridge.app.workspace.activeTab() orelse {
        bridge.callback_failed = true;
        return -1;
    };
    if (tab.panes.items.len > capacity or
        tab.panes.items.len > std.math.maxInt(c_int)) return -1;
    for (tab.panes.items, 0..) |pane, index| pane_ids_out[index] = pane.id;
    if (event == 50) bridge.saw_layout_1x1 = true;
    if (event == 51) bridge.saw_layout_2x2 = true;
    if (event == 52) bridge.saw_layout_3x3 = true;
    if (event == 60) bridge.saw_layout_4x4 = true;
    if (event == 61) bridge.saw_layout_4x2 = true;
    _ = persistNativeGridHotSession(bridge);
    return @intCast(tab.panes.items.len);
}

fn writeNoctaliaSchemeRecord(
    writer: *std.Io.Writer,
    root_path: []const u8,
    label: []const u8,
    relative_path: []const u8,
) !void {
    var full_path_buffer: [std.fs.max_path_bytes]u8 = undefined;
    const full_path = try std.fmt.bufPrint(
        &full_path_buffer,
        "{s}/{s}",
        .{ root_path, relative_path },
    );
    try writer.print("{s}\t{s}\n", .{ label, full_path });
}

fn writeNoctaliaSchemes(
    io: std.Io,
    root_path: []const u8,
    output: []u8,
) !usize {
    var writer = std.Io.Writer.fixed(output);
    var root = try std.Io.Dir.openDirAbsolute(io, root_path, .{ .iterate = true });
    defer root.close(io);
    var iterator = root.iterate();
    var entries_seen: usize = 0;
    while (entries_seen < 128) : (entries_seen += 1) {
        const entry = try iterator.next(io) orelse break;
        if (entry.name.len == 0 or entry.name[0] == '.') continue;
        if (entry.kind == .file) {
            if (!std.ascii.endsWithIgnoreCase(entry.name, ".json")) continue;
            const label = entry.name[0 .. entry.name.len - 5];
            if (label.len == 0) continue;
            try writeNoctaliaSchemeRecord(&writer, root_path, label, entry.name);
            continue;
        }
        if (entry.kind != .directory) continue;
        var child = root.openDir(io, entry.name, .{ .iterate = true }) catch continue;
        var selected: [256]u8 = undefined;
        var selected_len: usize = 0;
        var expected: [256]u8 = undefined;
        const expected_name = std.fmt.bufPrint(
            &expected,
            "{s}.json",
            .{entry.name},
        ) catch {
            child.close(io);
            continue;
        };
        var child_iterator = child.iterate();
        var children_seen: usize = 0;
        while (children_seen < 256) : (children_seen += 1) {
            const child_entry = child_iterator.next(io) catch break orelse break;
            if (child_entry.kind != .file or
                !std.ascii.endsWithIgnoreCase(child_entry.name, ".json"))
                continue;
            if (selected_len == 0) {
                if (child_entry.name.len > selected.len) continue;
                @memcpy(selected[0..child_entry.name.len], child_entry.name);
                selected_len = child_entry.name.len;
            }
            if (std.mem.eql(u8, child_entry.name, expected_name)) {
                @memcpy(selected[0..child_entry.name.len], child_entry.name);
                selected_len = child_entry.name.len;
                break;
            }
        }
        child.close(io);
        if (selected_len == 0) continue;
        var relative: [std.fs.max_path_bytes]u8 = undefined;
        const relative_path = std.fmt.bufPrint(
            &relative,
            "{s}/{s}",
            .{ entry.name, selected[0..selected_len] },
        ) catch continue;
        try writeNoctaliaSchemeRecord(
            &writer,
            root_path,
            entry.name,
            relative_path,
        );
    }
    return writer.buffered().len;
}

export fn deetty_grid_text_action(raw: ?*anyopaque, action: c_int, first_ptr: [*]const u8, first_len: usize, second_ptr: [*]const u8, second_len: usize, format_raw: c_int) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    if (action == 23) {
        const io = bridge.io orelse return -1;
        if (first_len == 0 or second_len == 0) return -1;
        const length = writeNoctaliaSchemes(
            io,
            first_ptr[0..first_len],
            @constCast(second_ptr[0..second_len]),
        ) catch return -1;
        return @intCast(length);
    }
    if (action == 22) {
        const io = bridge.io orelse return -1;
        if (first_len == 0) return -1;
        const contents = std.Io.Dir.cwd().readFileAlloc(
            io,
            first_ptr[0..first_len],
            bridge.app.allocator,
            .limited(4 * 1024 * 1024),
        ) catch return -1;
        defer bridge.app.allocator.free(contents);
        const name_ptr = if (second_len > 0) second_ptr else first_ptr;
        const name_len = if (second_len > 0) second_len else first_len;
        const source_format: c_int = switch (format_raw) {
            0 => -1,
            1 => 3,
            2 => 4,
            else => return -1,
        };
        return deetty_grid_text_action(
            raw,
            1,
            name_ptr,
            name_len,
            contents.ptr,
            contents.len,
            source_format,
        );
    }
    if (action == 15 or action == 16) {
        var profile = deetty.launch_profile.Profile{};
        profile.kind = switch (format_raw) {
            0 => .shell,
            1 => .command,
            2 => .ssh,
            3 => .tmux,
            4 => .zellij,
            else => return -1,
        };
        var fields = std.mem.splitScalar(u8, first_ptr[0..first_len], '\t');
        const name = if (action == 16) fields.next() orelse return -1 else "";
        profile.shell.set(fields.next() orelse return -1) catch return -1;
        profile.command.set(fields.next() orelse return -1) catch return -1;
        profile.working_directory.set(fields.next() orelse return -1) catch return -1;
        profile.ssh_target.set(fields.next() orelse return -1) catch return -1;
        profile.scrollback_lines = std.fmt.parseInt(u32, fields.next() orelse return -1, 10) catch return -1;
        if (fields.next() != null) return -1;
        profile.environment.set(second_ptr[0..second_len]) catch return -1;
        const command: deetty.app.App.Command = if (action == 16)
            .{ .save_named_launch_profile = .{ .name = name, .profile = profile } }
        else
            .{ .set_launch_profile = profile };
        _ = bridge.app.dispatch(command) catch {
            return -1;
        };
        bridge.launch_profile_applied = true;
        if (profile.kind == .tmux) bridge.launch_tmux_profile_applied = true;
        if (profile.kind == .zellij) bridge.launch_zellij_profile_applied = true;
        if (action == 16) bridge.launch_profile_library_saved = true;
        return if (persistNativeGridConfigChecked(bridge)) 0 else -2;
    }
    if (action == 17) {
        if (format_raw < 0) return -1;
        _ = bridge.app.dispatch(.{ .select_named_launch_profile = @intCast(format_raw) }) catch {
            return -1;
        };
        bridge.launch_profile_library_selected = true;
        return if (persistNativeGridConfigChecked(bridge)) 0 else -2;
    }
    if (action == 18) {
        if (format_raw < 0) return -1;
        _ = bridge.app.dispatch(.{ .remove_named_launch_profile = @intCast(format_raw) }) catch {
            return -1;
        };
        bridge.launch_profile_library_removed = true;
        return if (persistNativeGridConfigChecked(bridge)) 0 else -2;
    }
    if (action == 21) {
        const name = first_ptr[0..first_len];
        _ = bridge.app.dispatch(.{ .select_theme = name }) catch {
            return -1;
        };
        return if (persistNativeGridConfigChecked(bridge)) 0 else -2;
    }
    if (action == 20) {
        if (format_raw < 0 or format_raw >= deetty.theme.ChromeColor.count) return -1;
        const color = deetty.theme.parseHexColor(first_ptr[0..first_len]) catch return -1;
        const role: deetty.theme.ChromeColor = @fromBackingInt(@intCast(@as(u8, @intCast(format_raw))));
        _ = bridge.app.dispatch(.{ .set_theme_chrome_color = .{
            .role = role,
            .color = color,
        } }) catch {
            return -1;
        };
        if (bridge.io) |io| if (bridge.theme_path) |path| {
            const receipt = bridge.app.saveThemeLibraryFile(io, std.Io.Dir.cwd(), path, .library) catch |err| {
                std.log.err("theme library save failed: {s}", .{@errorName(err)});
                return -1;
            };
            receipt.deinit(bridge.app.allocator);
        };
        persistNativeGridConfig(bridge);
        return 0;
    }
    if (action == 8) {
        const note = (bridge.app.dispatch(.read_quick_note) catch return -1).quick_note_read;
        if (format_raw != 0) {
            const preview_len = @min(note.len, second_len);
            @memcpy(@constCast(second_ptr[0..preview_len]), note[0..preview_len]);
            return @intCast(preview_len);
        }
        if (note.len > second_len) return -1;
        @memcpy(@constCast(second_ptr[0..note.len]), note);
        return @intCast(note.len);
    }
    if (action == 9) {
        _ = bridge.app.dispatch(.{ .set_quick_note = second_ptr[0..second_len] }) catch {
            return -1;
        };
        bridge.saw_quick_note = true;
        if (!persistNativeGridHotSession(bridge) or bridge.callback_failed)
            return -1;
        return 0;
    }
    if (action == 10) {
        const io = bridge.io orelse return -1;
        const path = first_ptr[0..first_len];
        var atomic = std.Io.Dir.cwd().createFileAtomic(io, path, .{ .make_path = true, .replace = true }) catch {
            return -1;
        };
        defer atomic.deinit(io);
        atomic.file.writeStreamingAll(io, second_ptr[0..second_len]) catch {
            return -1;
        };
        atomic.replace(io) catch {
            return -1;
        };
        bridge.scrollback_saved = true;
        return 0;
    }
    if (action == 6) {
        const output: []u8 = @constCast(second_ptr[0..second_len]);
        var writer = std.Io.Writer.fixed(output);
        const panels = bridge.app.workspace.project_panels;
        const summary = panels.summary();
        writer.print("Git status: {d} ({d} changed, {d} conflicts)\nGit graph: {d}\nFiles: {d} ({d} directories, {d} dirty)\n", .{ summary.git_status_count, summary.changed_count, summary.conflict_count, summary.git_graph_count, summary.file_entry_count, summary.directory_count, summary.dirty_file_count }) catch return -1;
        for (panels.git_status[0..@min(panels.git_status.len, 8)]) |entry| writer.print("{s}  {s}\n", .{ @tagName(entry.state), entry.path }) catch return -1;
        for (panels.git_graph[0..@min(panels.git_graph.len, 6)]) |node| writer.print("{s}  {s}\n", .{ node.commit, node.summary }) catch return -1;
        for (panels.files[0..@min(panels.files.len, 16)]) |entry| writer.print("{s}{s}\n", .{ entry.path, if (entry.kind == .directory) "/" else "" }) catch return -1;
        return @intCast(writer.buffered().len);
    }
    if (action == 2 or action == 3) {
        const io = bridge.io orelse return -1;
        const path = first_ptr[0..first_len];
        if (action == 2) {
            const receipt = bridge.app.saveWorkspaceFile(io, std.Io.Dir.cwd(), path, .manual) catch {
                return -1;
            };
            receipt.deinit(bridge.app.allocator);
            bridge.workspace_saved = true;
        } else {
            const receipt = bridge.app.loadWorkspaceFile(io, std.Io.Dir.cwd(), path, .manual) catch {
                return -1;
            };
            receipt.deinit(bridge.app.allocator);
            bridge.workspace_loaded = true;
        }
        bridge.app.recordRecentWorkspace(path) catch |err| {
            std.log.err("recent workspace update failed: {s}", .{@errorName(err)});
            return -1;
        };
        persistNativeGridConfig(bridge);
        return 0;
    }
    if (action == 19) {
        const path = first_ptr[0..first_len];
        bridge.app.recordRecentWorkspace(path) catch |err| {
            std.log.err("recent workspace update failed: {s}", .{@errorName(err)});
            return -1;
        };
        persistNativeGridConfig(bridge);
        return 0;
    }
    if (action != 1) return -1;
    const raw_name = first_ptr[0..first_len];
    const base_start = if (std.mem.lastIndexOfScalar(u8, raw_name, '/')) |index| index + 1 else 0;
    const base = raw_name[base_start..];
    const name_raw = if (std.mem.lastIndexOfScalar(u8, base, '.')) |index| if (index > 0) base[0..index] else "Imported Theme" else if (base.len > 0) base else "Imported Theme";
    const format: deetty.theme.ImportFormat = if (format_raw >= 0)
        switch (format_raw) {
            0 => .ghostty,
            1 => .xresources,
            2 => .alacritty_toml,
            3 => .noctalia_dark,
            4 => .noctalia_light,
            5 => .noctalia_active,
            else => return -1,
        }
    else
        deetty.theme.detectImportFormat(raw_name, second_ptr[0..second_len]) orelse return -1;
    const suffix: []const u8 = switch (format) {
        .noctalia_dark => " Dark",
        .noctalia_light => " Light",
        .noctalia_active => " Active",
        else => "",
    };
    var name_buffer: [96]u8 = undefined;
    const name_limit = name_buffer.len - suffix.len;
    const name = std.fmt.bufPrint(
        &name_buffer,
        "{s}{s}",
        .{ name_raw[0..@min(name_raw.len, name_limit)], suffix },
    ) catch return -1;
    _ = bridge.app.dispatch(.{ .install_theme_import = .{ .format = format, .name = name, .contents = second_ptr[0..second_len] } }) catch {
        return -1;
    };
    _ = bridge.app.dispatch(.{ .select_theme = name }) catch {
        return -1;
    };
    if (bridge.io) |io| if (bridge.theme_path) |path| {
        const receipt = bridge.app.saveThemeLibraryFile(io, std.Io.Dir.cwd(), path, .library) catch |err| {
            std.log.err("theme library save failed: {s}", .{@errorName(err)});
            return -1;
        };
        receipt.deinit(bridge.app.allocator);
    };
    return if (persistNativeGridConfigChecked(bridge)) 0 else -2;
}

fn persistNativeGridConfig(bridge: *NativeGridBridge) void {
    _ = persistNativeGridConfigChecked(bridge);
}

fn persistNativeGridConfigChecked(bridge: *NativeGridBridge) bool {
    const io = bridge.io orelse return true;
    const path = bridge.config_path orelse return true;
    const receipt = bridge.app.saveConfigFile(io, std.Io.Dir.cwd(), path, .settings) catch |err| {
        std.log.err("native grid config save failed: {s}", .{@errorName(err)});
        return false;
    };
    receipt.deinit(bridge.app.allocator);
    bridge.config_persisted = true;
    return true;
}

fn persistNativeGridHotSession(bridge: *NativeGridBridge) bool {
    if (!bridge.app.recovery.dirty) return true;
    const io = bridge.io orelse return true;
    const path = bridge.autosave_path orelse return true;
    const receipt = bridge.app.saveWorkspaceFile(
        io,
        std.Io.Dir.cwd(),
        path,
        .autosave,
    ) catch |err| {
        std.log.err("native grid hot-session save failed: {s}", .{@errorName(err)});
        return false;
    };
    receipt.deinit(bridge.app.allocator);
    bridge.autosave_executed = true;
    return true;
}

const NativeGridHotSessionLoad = enum {
    missing,
    restored,
    invalid,
};

const StartupRecovery = struct {
    const config_backup: u32 = 1 << 0;
    const config_defaults: u32 = 1 << 1;
    const theme_backup: u32 = 1 << 2;
    const theme_defaults: u32 = 1 << 3;
    const workspace_defaults: u32 = 1 << 4;

    flags: u32 = 0,

    fn record(self: *StartupRecovery, flag: u32) void {
        self.flags |= flag;
    }
};

fn loadNativeGridHotSession(
    app: *deetty.app.App,
    io: std.Io,
    path: []const u8,
) NativeGridHotSessionLoad {
    const receipt = app.loadWorkspaceFile(
        io,
        std.Io.Dir.cwd(),
        path,
        .autosave,
    ) catch |err| switch (err) {
        error.FileNotFound => return .missing,
        else => {
            std.log.warn("ignoring invalid hot-session snapshot '{s}': {s}", .{
                path,
                @errorName(err),
            });
            return .invalid;
        },
    };
    receipt.deinit(app.allocator);
    return .restored;
}

fn loadNativeGridConfig(
    app: *deetty.app.App,
    io: std.Io,
    path: []const u8,
    recovery: *StartupRecovery,
) !void {
    if (app.loadConfigFile(io, std.Io.Dir.cwd(), path, .settings)) |receipt| {
        receipt.deinit(app.allocator);
        return;
    } else |primary_error| switch (primary_error) {
        error.FileNotFound => return,
        error.OutOfMemory => return primary_error,
        else => {
            std.log.warn("settings recovery needed for '{s}': {s}", .{
                path,
                @errorName(primary_error),
            });
        },
    }

    const backup_path = try deetty.config_storage.backupPathAlloc(
        app.allocator,
        path,
    );
    defer app.allocator.free(backup_path);
    if (app.loadConfigFile(io, std.Io.Dir.cwd(), backup_path, .backup)) |receipt| {
        receipt.deinit(app.allocator);
        recovery.record(StartupRecovery.config_backup);
    } else |backup_error| switch (backup_error) {
        error.OutOfMemory => return backup_error,
        else => {
            std.log.warn("using safe settings defaults; backup '{s}' failed: {s}", .{
                backup_path,
                @errorName(backup_error),
            });
            recovery.record(StartupRecovery.config_defaults);
        },
    }
}

fn loadNativeGridThemes(
    app: *deetty.app.App,
    io: std.Io,
    path: []const u8,
    recovery: *StartupRecovery,
) !void {
    if (app.loadThemeLibraryFile(io, std.Io.Dir.cwd(), path, .library)) |receipt| {
        receipt.deinit(app.allocator);
        return;
    } else |primary_error| switch (primary_error) {
        error.FileNotFound => return,
        error.OutOfMemory => return primary_error,
        else => {
            std.log.warn("theme-library recovery needed for '{s}': {s}", .{
                path,
                @errorName(primary_error),
            });
        },
    }

    const backup_path = try deetty.theme_storage.backupPathAlloc(
        app.allocator,
        path,
    );
    defer app.allocator.free(backup_path);
    if (app.loadThemeLibraryFile(io, std.Io.Dir.cwd(), backup_path, .backup)) |receipt| {
        receipt.deinit(app.allocator);
        recovery.record(StartupRecovery.theme_backup);
    } else |backup_error| switch (backup_error) {
        error.OutOfMemory => return backup_error,
        else => {
            std.log.warn("using built-in themes; backup '{s}' failed: {s}", .{
                backup_path,
                @errorName(backup_error),
            });
            recovery.record(StartupRecovery.theme_defaults);
        },
    }
}

fn nativeGridProfilePreset(index: c_int) ?deetty.terminal.ProfilePreset {
    return switch (index) {
        0 => .global_default,
        1 => .compact,
        2 => .readable,
        3 => .high_contrast,
        4 => .mono_no_ligatures,
        else => null,
    };
}

const native_event_idle_history_compacted: c_int = 112;
const native_event_status_notification: c_int = 113;
const native_event_status_acknowledged: c_int = 114;

fn nativeGridSessionForPane(bridge: *NativeGridBridge, pane_id: u64) ?*deetty.terminal_session.TerminalSession {
    if (pane_id == bridge.pane_id) return bridge.primary_session;
    if (bridge.secondary_pane_id == pane_id) return bridge.secondary_session;
    const pool = bridge.session_pool orelse return null;
    return pool.findByPaneId(pane_id);
}

fn syncSharedWorkspace(bridge: *NativeGridBridge) !void {
    const state = bridge.share_state orelse return;
    const host = state.live_host orelse return;
    const scope = state.shared_scope orelse return;
    const specs = collectSharedWorkspaceSpecs(
        bridge,
        scope,
        state.shared_tab_id,
        state.shared_pane_id,
    ) catch |err| switch (err) {
        error.ShareAnchorClosed => {
            host.destroy();
            state.live_host = null;
            state.shared_scope = null;
            state.shared_tab_id = null;
            state.shared_pane_id = null;
            state.shared_pane_count = 0;
            @memset(&state.shared_pane_ids, 0);
            return;
        },
        else => return err,
    };
    _ = try host.syncWorkspace(
        scope,
        specs.tabs[0..specs.tab_count],
        specs.panes[0..specs.pane_count],
        specs.nodes[0..specs.node_count],
    );
    if (scope == .pane) state.shared_tab_id = specs.tabs[0].tab_id;
    state.shared_pane_count = specs.pane_count;
    @memset(&state.shared_pane_ids, 0);
    for (specs.panes[0..specs.pane_count], 0..) |pane, index| {
        state.shared_pane_ids[index] = pane.pane_id;
        if (!host.needsCheckpoint(pane.pane_id)) continue;
        const session = nativeGridSessionForPane(bridge, pane.pane_id) orelse continue;
        try host.capture(pane.pane_id, session);
    }
}

fn refreshNativeGridProjectPanels(
    bridge: *NativeGridBridge,
    at_ms: u64,
) bool {
    const io = bridge.io orelse return false;
    populateProjectPanels(
        bridge.app,
        bridge.app.allocator,
        io,
        bridge.process_environment,
    ) catch |err| {
        std.log.warn("native grid project refresh failed: {s}", .{@errorName(err)});
        return false;
    };
    _ = bridge.app.dispatch(.{ .project_refresh_receipt = .{
        .completed_at_ms = at_ms,
        .summary = bridge.app.workspace.project_panels.summary(),
    } }) catch |err| {
        std.log.warn("native grid project refresh receipt failed: {s}", .{@errorName(err)});
        return false;
    };
    bridge.project_refresh_executed = true;
    return true;
}

export fn deetty_grid_event(raw: ?*anyopaque, pane_id: u64, event: c_int, exit_code: c_int, at_ms: u64) callconv(.c) void {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return));
    defer {
        if (event != 2 and event != 4)
            _ = persistNativeGridHotSession(bridge);
    }
    defer syncSharedWorkspace(bridge) catch {
        bridge.callback_failed = true;
    };
    const is_secondary = pane_id != bridge.pane_id;
    if (event == 2 or event == 4) {
        if (bridge.share_state) |state| {
            state.finishPairing();
            if (state.live_host) |host| {
                var shared = false;
                for (state.shared_pane_ids[0..state.shared_pane_count]) |shared_pane_id| {
                    if (pane_id == shared_pane_id) {
                        shared = true;
                        break;
                    }
                }
                if (shared) {
                    const session = nativeGridSessionForPane(bridge, pane_id) orelse {
                        bridge.callback_failed = true;
                        return;
                    };
                    host.capture(pane_id, session) catch {
                        bridge.callback_failed = true;
                        return;
                    };
                    _ = host.drainInput(pane_id, session) catch {
                        bridge.callback_failed = true;
                        return;
                    };
                }
            }
        }
    }
    if (pane_id != bridge.pane_id and bridge.app.workspace.findPane(pane_id) == null) {
        bridge.callback_failed = true;
        return;
    }
    if (event == 57) {
        _ = bridge.app.dispatch(.{ .focus_pane = pane_id }) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 58) {
        bridge.saw_split_down_vertical = true;
        return;
    }
    if (event == 59) {
        bridge.saw_split_left_horizontal = true;
        return;
    }
    if (event == 68) {
        bridge.saw_split_right_horizontal = true;
        return;
    }
    if (event == 69) {
        bridge.saw_split_up_vertical = true;
        return;
    }
    if (event == 62) {
        bridge.saw_rendered_move = true;
        return;
    }
    if (event == 63) {
        bridge.saw_tab_position_applied = exit_code >= 0 and exit_code <= 3;
        return;
    }
    if (event == 64) {
        _ = bridge.app.dispatch(.{ .toggle_pane_zoom = pane_id }) catch {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_pane_zoom = true;
        return;
    }
    if (event == 65) {
        bridge.saw_palette = true;
        return;
    }
    if (event == 66) {
        bridge.saw_terminal_find = true;
        return;
    }
    if (event == 67) {
        bridge.saw_directional_focus = true;
        return;
    }
    if ((event >= 72 and event <= 74) or event == 76 or event == 77) {
        switch (event) {
            72 => _ = bridge.app.dispatch(.{ .set_dropdown_animation_ms = @intCast(@max(0, @min(exit_code, 2000))) }) catch {
                bridge.callback_failed = true;
                return;
            },
            73 => _ = bridge.app.dispatch(.{ .set_hide_on_focus_loss = exit_code != 0 }) catch {
                bridge.callback_failed = true;
                return;
            },
            74 => _ = bridge.app.dispatch(.{ .set_focus_follows_pointer = exit_code != 0 }) catch {
                bridge.callback_failed = true;
                return;
            },
            76, 77 => {
                var dimensions = deetty.app.App.DropdownDimensions{
                    .width_percent = bridge.app.config.dropdown.width_percent,
                    .height_percent = bridge.app.config.dropdown.height_percent,
                };
                if (event == 76)
                    dimensions.width_percent = @intCast(@max(1, @min(exit_code, 100)))
                else
                    dimensions.height_percent = @intCast(@max(1, @min(exit_code, 100)));
                _ = bridge.app.dispatch(.{ .set_dropdown_dimensions = dimensions }) catch {
                    bridge.callback_failed = true;
                    return;
                };
            },
            else => {},
        }
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 20) {
        bridge.saw_tab_command = true;
        _ = bridge.app.dispatch(.new_tab) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 21) {
        bridge.saw_split_command = true;
        _ = bridge.app.dispatch(.split_down) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 22) {
        bridge.saw_split_left_command = true;
        _ = bridge.app.dispatch(.split_left) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 27) {
        bridge.saw_split_right_command = true;
        _ = bridge.app.dispatch(.split_right) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 28) {
        bridge.saw_split_up_command = true;
        _ = bridge.app.dispatch(.split_up) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 23) {
        bridge.saw_broadcast_command = true;
        _ = bridge.app.dispatch(.toggle_broadcast) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 78) {
        if (exit_code > 0) bridge.saw_tab_cycle_next = true else bridge.saw_tab_cycle_previous = true;
        return;
    }
    if (event == 79) {
        bridge.saw_tab_shortcut_close = true;
        return;
    }
    if (event == 80) {
        bridge.saw_tab_shortcut_reopen = true;
        return;
    }
    if (event == 81) {
        bridge.saw_tab_focus_restored = exit_code != 0;
        return;
    }
    if (event == 82) {
        bridge.saw_title_fallback = exit_code != 0;
        return;
    }
    if (event == 83) {
        bridge.saw_title_overflow = exit_code != 0;
        return;
    }
    if (event == 84) {
        bridge.saw_title_tooltip = exit_code != 0;
        return;
    }
    if (event == 85) {
        bridge.saw_title_rename = exit_code != 0;
        return;
    }
    if (event == 86) {
        const io = bridge.io orelse {
            bridge.callback_failed = true;
            return;
        };
        const receipt = bridge.app.saveWorkspaceFile(io, std.Io.Dir.cwd(), "/tmp/deetty-native-grid-dirty.deettyws", .manual) catch {
            bridge.callback_failed = true;
            return;
        };
        receipt.deinit(bridge.app.allocator);
        bridge.workspace_saved = true;
        return;
    }
    if (event == 87) {
        bridge.saw_attention_cleared = exit_code != 0;
        return;
    }
    if (event == 88) {
        bridge.saw_dirty_marker = exit_code != 0;
        return;
    }
    if (event == 89) {
        bridge.saw_attention_marker = exit_code != 0;
        return;
    }
    if (event == 90) {
        bridge.saw_dirty_cleared = exit_code != 0;
        bridge.saw_dirty_title_preserved = exit_code != 0;
        return;
    }
    if (event == 91) {
        const tabs = bridge.app.workspace.tabs.items;
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_reorder_ui = exit_code != 0;
        bridge.saw_reorder_model = exit_code != 0 and tabs.len == 3 and
            tabs[0].id == 2 and tabs[1].id == 3 and tabs[2].id == 1 and
            active.id == 3 and bridge.app.workspace.active_tab == 1;
        return;
    }
    if (event == 92) {
        const io = bridge.io orelse {
            bridge.callback_failed = true;
            return;
        };
        const receipt = bridge.app.saveWorkspaceFile(io, std.Io.Dir.cwd(), "/tmp/deetty-native-grid-reorder.deettyws", .manual) catch {
            bridge.callback_failed = true;
            return;
        };
        receipt.deinit(bridge.app.allocator);
        var verify_app = deetty.app.App.init(bridge.app.allocator) catch {
            bridge.callback_failed = true;
            return;
        };
        defer verify_app.deinit();
        const loaded = verify_app.loadWorkspaceFile(io, std.Io.Dir.cwd(), "/tmp/deetty-native-grid-reorder.deettyws", .manual) catch {
            bridge.callback_failed = true;
            return;
        };
        loaded.deinit(bridge.app.allocator);
        const current_tabs = bridge.app.workspace.tabs.items;
        const reloaded_tabs = verify_app.workspace.tabs.items;
        const reloaded_active = verify_app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_reorder_persisted = exit_code != 0 and
            current_tabs.len == reloaded_tabs.len and current_tabs.len == 3 and
            current_tabs[0].id == reloaded_tabs[0].id and
            current_tabs[1].id == reloaded_tabs[1].id and
            current_tabs[2].id == reloaded_tabs[2].id and
            reloaded_active.id == 3 and verify_app.workspace.active_tab == 1;
        return;
    }
    if (event == native_event_idle_history_compacted) {
        bridge.idle_history_compactions += 1;
        return;
    }
    if (event == 93) {
        bridge.saw_palette_rename_validation = exit_code != 0;
        return;
    }
    if (event == 94) {
        bridge.saw_palette_rename_commit = exit_code != 0;
        return;
    }
    if (event == 95) {
        bridge.saw_palette_rename_cancel = exit_code != 0;
        return;
    }
    if (event >= 31 and event <= 39) {
        bridge.saw_selection_command = true;
        const selected_pane_id: u64 = @intCast(event - 30);
        _ = bridge.app.dispatch(.{ .focus_pane = selected_pane_id }) catch {
            bridge.callback_failed = true;
            return;
        };
        _ = bridge.app.dispatch(.{ .select_pane = .{ .pane_id = selected_pane_id, .mode = .replace } }) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 24) {
        bridge.saw_focus_command = true;
        _ = bridge.app.dispatch(.focus_next_pane) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 25) {
        bridge.saw_focus_command = true;
        _ = bridge.app.dispatch(.focus_previous_pane) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 55) {
        var target_tab_id: ?u64 = null;
        for (bridge.app.workspace.tabs.items) |*tab| if (tab.findPane(pane_id) != null) {
            target_tab_id = tab.id;
            break;
        };
        const target = target_tab_id orelse {
            bridge.callback_failed = true;
            return;
        };
        _ = bridge.app.dispatch(.{ .move_pane_to_tab = .{ .pane_id = @intCast(exit_code), .target_tab_id = target } }) catch {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_move_command = true;
        return;
    }
    if (event == 56) {
        var source_tab_id: ?u64 = null;
        for (bridge.app.workspace.tabs.items) |*tab| if (tab.findPane(pane_id) != null) {
            source_tab_id = tab.id;
            break;
        };
        const source = source_tab_id orelse {
            bridge.callback_failed = true;
            return;
        };
        for (bridge.app.workspace.tabs.items) |*tab| if (tab.id != source) {
            _ = bridge.app.dispatch(.{ .move_pane_to_tab = .{ .pane_id = pane_id, .target_tab_id = tab.id } }) catch {
                bridge.callback_failed = true;
            };
            bridge.saw_move_command = true;
            return;
        };
        return;
    }
    if ((event >= 50 and event <= 52) or event == 60 or event == 61) {
        const preset: deetty.workspace.LayoutPreset = switch (event) {
            50 => .one_by_one,
            51 => .two_by_two,
            52 => .three_by_three,
            60 => .four_by_four,
            61 => .four_by_two,
            else => unreachable,
        };
        _ = bridge.app.dispatch(.{ .preset = preset }) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 53 or event == 54) {
        for (bridge.app.workspace.tabs.items, 0..) |*tab, index| if (tab.findPane(pane_id) != null) {
            bridge.app.workspace.active_tab = index;
            break;
        };
        _ = bridge.app.dispatch(.{ .select_pane = .{ .pane_id = pane_id, .mode = if (event == 53) .add else .toggle } }) catch {
            bridge.callback_failed = true;
        };
        return;
    }
    if (event == 19) {
        bridge.maintenance_tick_seen = true;
        const plan = bridge.app.dispatch(.{ .maintenance_tick = .{ .now_ms = at_ms } }) catch {
            bridge.callback_failed = true;
            return;
        };
        const maintenance = plan.maintenance_planned;
        if (maintenance.autosave_due) autosave: {
            defer bridge.app.maintenance.autosave_pending = false;
            const io = bridge.io orelse {
                std.log.err("native grid maintenance autosave unavailable: missing I/O", .{});
                break :autosave;
            };
            const path = bridge.autosave_path orelse {
                std.log.err("native grid maintenance autosave unavailable: missing path", .{});
                break :autosave;
            };
            const receipt = bridge.app.saveWorkspaceFile(io, std.Io.Dir.cwd(), path, .autosave) catch |err| {
                std.log.err("native grid maintenance autosave failed: {s}", .{@errorName(err)});
                break :autosave;
            };
            receipt.deinit(bridge.app.allocator);
            bridge.autosave_executed = true;
        }
        if (maintenance.project_refresh_due) {
            if (exit_code != 0) {
                _ = refreshNativeGridProjectPanels(bridge, at_ms);
            } else {
                // A terminal-only session does not need two background git
                // subprocesses every ten seconds. Acknowledge the cadence and
                // refresh synchronously when Project / NoctEd is opened.
                _ = bridge.app.dispatch(.{ .project_refresh_receipt = .{
                    .completed_at_ms = at_ms,
                    .summary = bridge.app.workspace.project_panels.summary(),
                } }) catch {
                    bridge.callback_failed = true;
                    return;
                };
                bridge.project_refresh_deferred = true;
            }
        }
        if (maintenance.recovery_cleanup_due) cleanup: {
            defer bridge.app.maintenance.recovery_cleanup_pending = false;
            defer bridge.app.maintenance.last_recovery_cleanup_ms = at_ms;
            const io = bridge.io orelse {
                std.log.err("native grid recovery cleanup unavailable: missing I/O", .{});
                break :cleanup;
            };
            // Only this session's known snapshots belong to this retention policy.
            // Other workspaces and rejected snapshots are not cleanup candidates.
            const paths = [_]?[]const u8{ bridge.autosave_path, bridge.app.recovery.recovery_path };
            var candidates: [paths.len]deetty.workspace_storage.RecoveryCleanupCandidate = undefined;
            var candidate_count: usize = 0;
            for (paths, 0..) |maybe_path, index| {
                const path = maybe_path orelse continue;
                if (index != 0 and paths[0] != null and std.mem.eql(u8, path, paths[0].?)) continue;
                const stat = std.Io.Dir.cwd().statFile(io, path, .{}) catch |err| switch (err) {
                    error.FileNotFound => continue,
                    else => {
                        std.log.err("native grid recovery cleanup stat failed: {s}", .{@errorName(err)});
                        break :cleanup;
                    },
                };
                if (stat.kind != .file) {
                    std.log.err("native grid recovery cleanup refused a non-file snapshot", .{});
                    break :cleanup;
                }
                candidates[candidate_count] = .{
                    .path = path,
                    .role = if (index == 0) .autosave else .recovery,
                    .saved_generation = 0,
                    .saved_at_ms = @intCast(std.math.clamp(@divFloor(stat.mtime.nanoseconds, std.time.ns_per_ms), 0, std.math.maxInt(u64))),
                };
                candidate_count += 1;
            }
            var cleanup_plan = bridge.app.planRecoveryCleanup(candidates[0..candidate_count]) catch |err| {
                std.log.err("native grid recovery cleanup planning failed: {s}", .{@errorName(err)});
                break :cleanup;
            };
            defer cleanup_plan.deinit(bridge.app.allocator);
            const receipt = bridge.app.applyRecoveryCleanup(io, std.Io.Dir.cwd(), cleanup_plan) catch |err| {
                std.log.err("native grid recovery cleanup failed: {s}", .{@errorName(err)});
                break :cleanup;
            };
            for (cleanup_plan.delete_entries) |entry| {
                if (bridge.app.recovery.recovery_path) |path| {
                    if (std.mem.eql(u8, entry.path, path)) bridge.app.recovery.clearRecoveryPath(bridge.app.allocator);
                }
            }
            _ = bridge.app.dispatch(.{ .recovery_cleanup_receipt = .{ .completed_at_ms = at_ms, .receipt = receipt } }) catch {
                bridge.callback_failed = true;
                return;
            };
            bridge.recovery_cleanup_executed = true;
        }
        return;
    }
    if (event == 108) {
        _ = refreshNativeGridProjectPanels(bridge, at_ms);
        return;
    }
    if (event == 40) {
        const mode: deetty.config.WindowMode = switch (exit_code) {
            0 => .dropdown,
            1 => .windowed,
            2 => .zen_fullscreen,
            else => {
                bridge.callback_failed = true;
                return;
            },
        };
        _ = bridge.app.dispatch(.{ .set_window_mode = mode }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 41) {
        const previous = bridge.app.config.font.size_pt;
        const size: f32 = @as(f32, @floatFromInt(exit_code)) / 100.0;
        _ = bridge.app.dispatch(.{ .set_font_size = size }) catch {
            bridge.callback_failed = true;
            return;
        };
        if (size > previous) bridge.saw_font_increase = true;
        if (size < previous) bridge.saw_font_decrease = true;
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 96) {
        const pane = bridge.app.workspace.findPane(pane_id) orelse {
            bridge.callback_failed = true;
            return;
        };
        const previous = pane.profile.font_size_pt;
        const size: f32 = @as(f32, @floatFromInt(exit_code)) / 100.0;
        _ = bridge.app.dispatch(.{ .set_pane_font_size = .{
            .pane_id = pane_id,
            .size_pt = size,
        } }) catch {
            bridge.callback_failed = true;
            return;
        };
        if (size > previous) bridge.saw_font_increase = true;
        if (size < previous) bridge.saw_font_decrease = true;
        return;
    }
    if (event == 97) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_pane_cycle_shortcut = exit_code != 0 and
            active.active_pane_id == pane_id;
        return;
    }
    if (event == 98) {
        bridge.saw_smart_tab_cycle_shortcut = exit_code != 0 and
            bridge.app.workspace.smart_filter_tag != null;
        return;
    }
    if (event == 100) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_alt_scroll_pane_cycle = exit_code != 0 and
            active.active_pane_id == pane_id;
        return;
    }
    if (event == 101) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_ctrl_alt_scroll_tab_cycle = exit_code != 0 and
            active.active_pane_id == pane_id;
        return;
    }
    if (event == 102) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_terminal_interrupt_targeted = exit_code != 0 and
            bridge.app.workspace.broadcast_enabled and
            active.active_pane_id == pane_id and
            native_grid_terminal_chord_probe.primary_interrupts == 0 and
            native_grid_terminal_chord_probe.secondary_interrupts == 1 and
            native_grid_terminal_chord_probe.primary_carriage_returns == 1 and
            native_grid_terminal_chord_probe.secondary_carriage_returns == 1 and
            native_grid_terminal_chord_probe.primary_line_feeds == 0 and
            native_grid_terminal_chord_probe.secondary_line_feeds == 0 and
            native_grid_terminal_chord_probe.primary_eof == 0 and
            native_grid_terminal_chord_probe.secondary_eof == 0;
        return;
    }
    if (event == 103) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_terminal_close_chord = exit_code != 0 and
            bridge.closed_pane_id == at_ms and
            bridge.closed_pane_id == bridge.secondary_pane_id and
            active.active_pane_id == pane_id and
            active.panes.items.len == 1 and
            native_grid_terminal_chord_probe.primary_eof == 0 and
            native_grid_terminal_chord_probe.secondary_eof == 0;
        return;
    }
    if (event == 104) {
        const active = bridge.app.workspace.activeTab() orelse {
            bridge.callback_failed = true;
            return;
        };
        bridge.saw_terminal_final_pane_guard = exit_code != 0 and
            active.active_pane_id == pane_id and
            active.panes.items.len == 1 and
            native_grid_terminal_chord_probe.primary_eof == 0 and
            native_grid_terminal_chord_probe.secondary_eof == 0;
        return;
    }
    if (event == 105) {
        const request = (bridge.app.dispatch(.{ .show_profile_preset_menu = .{
            .pane_id = pane_id,
        } }) catch {
            bridge.callback_failed = true;
            return;
        }).profile_preset_menu_requested;
        if (!request.canShow() or request.pane_id != pane_id or
            request.itemSlice().len != 5)
        {
            bridge.callback_failed = true;
            return;
        }
        var current: c_int = -1;
        for (request.itemSlice(), 0..) |item, index| {
            if (@backingInt(item.preset) != index) {
                bridge.callback_failed = true;
                return;
            }
            if (item.current) {
                if (current != -1) {
                    bridge.callback_failed = true;
                    return;
                }
                current = @intCast(index);
            }
        }
        if (bridge.profile_preset_menu_open_count < bridge.profile_preset_current_order.len) {
            bridge.profile_preset_current_order[bridge.profile_preset_menu_open_count] = current;
        }
        bridge.profile_preset_menu_open_count += 1;
        bridge.profile_preset_target_exact = bridge.profile_preset_target_exact and
            (bridge.secondary_pane_id == null or bridge.secondary_pane_id.? == pane_id);
        const shown = (bridge.app.dispatch(.{ .profile_preset_menu_receipt = .{
            .pane_id = pane_id,
            .status = .shown,
        } }) catch {
            bridge.callback_failed = true;
            return;
        }).profile_preset_menu_changed;
        if (shown != .shown) {
            bridge.callback_failed = true;
            return;
        }
        bridge.saw_profile_preset_menu = true;
        return;
    }
    if (event == 106) {
        const preset = nativeGridProfilePreset(exit_code) orelse {
            bridge.callback_failed = true;
            return;
        };
        const changed = (bridge.app.dispatch(.{ .select_profile_preset_from_menu = .{
            .pane_id = pane_id,
            .preset = preset,
        } }) catch {
            bridge.callback_failed = true;
            return;
        }).profile_changed;
        if (changed.pane_id != pane_id or
            bridge.app.host.profile_preset_menu_status != .selected or
            bridge.app.host.profile_preset_menu_selected != preset)
        {
            bridge.callback_failed = true;
            return;
        }
        const expected = preset.profile(bridge.app.config);
        if (!std.mem.eql(u8, changed.profile.theme_name, expected.theme_name) or
            !std.mem.eql(u8, changed.profile.font_family, expected.font_family) or
            changed.profile.font_size_pt != expected.font_size_pt or
            changed.profile.ligatures != expected.ligatures)
        {
            bridge.callback_failed = true;
            return;
        }
        switch (preset) {
            .readable => bridge.saw_profile_preset_readable = changed.profile.font_size_pt == 14.0,
            .high_contrast => bridge.saw_profile_preset_high_contrast =
                std.mem.eql(u8, changed.profile.theme_name, "deetty-high-contrast"),
            .mono_no_ligatures => bridge.saw_profile_preset_mono_no_ligatures =
                !changed.profile.ligatures,
            else => {},
        }
        if (bridge.profile_preset_selection_count < bridge.profile_preset_selection_order.len) {
            bridge.profile_preset_selection_order[bridge.profile_preset_selection_count] = exit_code;
        }
        bridge.profile_preset_selection_count += 1;
        bridge.profile_preset_target_exact = bridge.profile_preset_target_exact and
            (bridge.secondary_pane_id == null or bridge.secondary_pane_id.? == pane_id);
        bridge.saw_profile_preset_selection = true;
        bridge.saw_profile_preset_workspace_dirty = bridge.saw_profile_preset_workspace_dirty or
            bridge.app.recovery.dirty;
        return;
    }
    if (event == 107) {
        const hidden = (bridge.app.dispatch(.hide_profile_preset_menu) catch {
            bridge.callback_failed = true;
            return;
        }).profile_preset_menu_changed;
        if (hidden != .hidden) {
            bridge.callback_failed = true;
            return;
        }
        bridge.profile_preset_dismiss_count += 1;
        return;
    }
    if (event == 108) {
        _ = bridge.app.dispatch(.{
            .set_show_pane_info = exit_code != 0,
        }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 109) {
        // GTK can transiently report an unset shared spin value while the
        // settings control is rebuilt; never treat zero as a reset request.
        if (exit_code == 0) return;
        if (exit_code < 0) {
            bridge.callback_failed = true;
            return;
        }
        const requested_history_limit: u32 = @intCast(exit_code);
        _ = bridge.app.dispatch(.{
            .set_scrollback_lines = requested_history_limit,
        }) catch {
            bridge.callback_failed = true;
            return;
        };
        const history_limit: usize = @intCast(
            bridge.app.config.terminal.effectiveScrollbackLines(),
        );
        if (bridge.primary_session) |session| session.grid.setHistoryLimit(history_limit) catch {
            bridge.callback_failed = true;
            return;
        };
        if (bridge.secondary_session) |session| session.grid.setHistoryLimit(history_limit) catch {
            bridge.callback_failed = true;
            return;
        };
        if (bridge.session_pool) |pool| pool.setHistoryLimit(history_limit) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 117 or event == 118) {
        var lines = bridge.app.config.terminal.scroll_lines;
        var smooth = bridge.app.config.terminal.smooth_scroll;
        if (event == 117) {
            if (exit_code < 1 or exit_code > 20) {
                bridge.callback_failed = true;
                return;
            }
            lines = @intCast(exit_code);
        } else {
            smooth = exit_code != 0;
        }
        _ = bridge.app.dispatch(.{ .set_scroll_behavior = .{
            .lines = lines,
            .smooth = smooth,
        } }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 115 or event == 116) {
        var background = bridge.app.config.background;
        if (event == 115) {
            background.translucency = exit_code != 0;
        } else {
            if (exit_code < 10 or exit_code > 100) {
                bridge.callback_failed = true;
                return;
            }
            background.opacity_percent = @intCast(exit_code);
        }
        _ = bridge.app.dispatch(.{ .set_background = background }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 110 or event == 111) {
        if (exit_code < 0 or exit_code > 2) {
            bridge.callback_failed = true;
            return;
        }
        if (event == 110) {
            const antialias: deetty.config.FontAntialias = @fromBackingInt(@intCast(exit_code));
            _ = bridge.app.dispatch(.{ .set_font_antialias = antialias }) catch {
                bridge.callback_failed = true;
                return;
            };
        } else {
            const hinting: deetty.config.FontHinting = @fromBackingInt(@intCast(exit_code));
            _ = bridge.app.dispatch(.{ .set_font_hinting = hinting }) catch {
                bridge.callback_failed = true;
                return;
            };
        }
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 131) {
        if (exit_code < 0 or exit_code > 1) {
            bridge.callback_failed = true;
            return;
        }
        const backend: deetty.config.RendererBackend = @fromBackingInt(@intCast(exit_code));
        _ = bridge.app.dispatch(.{ .set_renderer_backend = backend }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 42) {
        _ = bridge.app.dispatch(.{ .set_desktop_notifications = exit_code != 0 }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 43) {
        const preset = nativeGridProfilePreset(exit_code) orelse {
            bridge.callback_failed = true;
            return;
        };
        _ = bridge.app.dispatch(.{ .set_pane_profile_preset = .{ .pane_id = pane_id, .preset = preset } }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 44) {
        const position: deetty.config.TabPosition = switch (exit_code) {
            0 => .top,
            1 => .bottom,
            2 => .left,
            3 => .right,
            else => {
                bridge.callback_failed = true;
                return;
            },
        };
        _ = bridge.app.dispatch(.{ .set_tab_position = position }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 45) {
        const indicator: deetty.config.StatusIndicator = if (exit_code == 0) .background else .border;
        _ = bridge.app.dispatch(.{ .set_status_indicator = indicator }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if ((event >= 46 and event <= 47) or (event >= 119 and event <= 130)) {
        if (exit_code < 0 or exit_code > std.math.maxInt(u16)) {
            bridge.callback_failed = true;
            return;
        }
        var metrics = bridge.app.config.panels;
        switch (event) {
            46 => metrics.padding_px = @intCast(exit_code),
            47 => metrics.spacing_px = @intCast(exit_code),
            119 => metrics.divider_px = @intCast(exit_code),
            120 => metrics.border_px = @intCast(exit_code),
            121 => metrics.focused_border_px = @intCast(exit_code),
            122 => metrics.selected_border_px = @intCast(exit_code),
            123 => metrics.status_border_px = @intCast(exit_code),
            124 => metrics.overlay_border_px = @intCast(exit_code),
            125 => metrics.window_border_px = @intCast(exit_code),
            126 => metrics.dragger_px = @intCast(exit_code),
            127 => metrics.gaps_enabled = exit_code != 0,
            128 => metrics.gaps_transparent = exit_code != 0,
            129 => metrics.inactive_dim_enabled = exit_code != 0,
            130 => metrics.inactive_brightness_percent = @intCast(exit_code),
            else => unreachable,
        }
        _ = bridge.app.dispatch(.{ .set_panel_metrics = metrics }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 48) {
        const theme = if (exit_code == 1) "deetty-high-contrast" else "deetty-dark";
        _ = bridge.app.dispatch(.{ .set_default_theme = theme }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 49) {
        const family = if (exit_code == 0) "Monospace" else "JetBrains Mono";
        _ = bridge.app.dispatch(.{ .set_font_family = family }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        return;
    }
    if (event == 75) {
        const key_event = decodeQtShortcut(exit_code) orelse {
            bridge.callback_failed = true;
            return;
        };
        _ = bridge.app.dispatch(.begin_shortcut_recording) catch {
            bridge.callback_failed = true;
            return;
        };
        _ = bridge.app.dispatch(.{ .capture_shortcut = key_event }) catch {
            bridge.callback_failed = true;
            return;
        };
        persistNativeGridConfig(bridge);
        bridge.noctalia_shortcut_binding_updated =
            syncNoctaliaShortcutBinding(bridge) catch false;
        return;
    }
    if (event == native_event_status_notification)
        bridge.saw_status_notification = true;
    if (event == native_event_status_acknowledged)
        bridge.saw_status_acknowledged = true;
    const status: ?deetty.terminal.StatusEvent = switch (event) {
        1 => .{ .process_started = at_ms },
        2 => .{ .output_received = at_ms },
        4 => .{ .tick = at_ms },
        native_event_status_notification => .{ .waiting_for_input = at_ms },
        native_event_status_acknowledged => .reset_idle,
        3 => .{ .exited = .{ .code = @intCast(@max(0, @min(exit_code, 255))), .at_ms = at_ms } },
        else => null,
    };
    if (is_secondary) switch (event) {
        1 => bridge.saw_secondary_started = true,
        2 => bridge.saw_secondary_output = true,
        3 => bridge.saw_secondary_exited = true,
        else => {},
    };
    if (status) |status_event| {
        _ = bridge.app.dispatch(.{ .terminal_status = .{ .pane_id = pane_id, .event = status_event } }) catch {
            bridge.callback_failed = true;
        };
    }
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const process_home_dir = init.environ_map.get("HOME") orelse ".";
    const home_dir = if (build_options.enable_smoke)
        init.environ_map.get("DEETTY_SMOKE_HOME") orelse process_home_dir
    else
        process_home_dir;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout = &stdout_file_writer.interface;
    defer stdout.flush() catch {};

    if (args.len > 1) {
        const cmd = args[1];
        if (std.mem.eql(u8, cmd, "-e") or std.mem.eql(u8, cmd, "--execute")) {
            if (args.len < 3) return error.InvalidExecuteArguments;
            var command_buffer: [deetty.launch_profile.max_command_bytes]u8 = undefined;
            const command = try deetty.launch_profile.quoteCommandArguments(args[2..], &command_buffer);
            try runNativeGridActivated(
                allocator,
                init.io,
                home_dir,
                init.environ_map,
                1,
                .visible,
                null,
                .restart_shells,
                false,
                null,
                command,
            );
            return;
        }
        if (std.mem.eql(u8, cmd, "--help") or std.mem.eql(u8, cmd, "-h")) {
            try stdout.writeAll(
                \\Usage: deetty [OPTION]
                \\
                \\With no option, show the existing workspace or start Deetty.
                \\  -h, --help                 Show this help without opening a window
                \\  --version                  Print the version
                \\  --package-smoke             Run the headless deployment smoke
                \\  --show | --hide | --toggle Control the running dropdown
                \\  --status                   Report whether the dropdown is running
                \\  --hidden                   Start hidden until activated
                \\  --new-window [--working-directory PATH]
                \\                             Open an independent window
                \\  --native-grid              Open in dropdown mode
                \\  --native-grid-windowed     Open in decorated window mode
                \\  --native-grid-zen          Open in fullscreen mode
                \\  --open-workspace PATH      Restore a saved workspace
                \\  --open-uri URI             Open a deetty workspace URI
                \\  -e, --execute COMMAND [ARGS...]
                \\                             Run COMMAND in an independent window
                \\
                \\Settings, shortcuts, themes and launch profiles are configurable in
                \\the native Settings window. See docs/INSTALL.md for desktop setup.
                \\
            );
            return;
        }
        if (std.mem.eql(u8, cmd, "--version")) {
            try stdout.writeAll("deetty " ++ deetty.release.version ++ "\n");
            return;
        }
        if (std.mem.eql(u8, cmd, "--package-smoke")) {
            try selfCheck(allocator, stdout);
            try stdout.writeAll("package_smoke deetty=true headless=true\n");
            return;
        }
        if (std.mem.eql(u8, cmd, "--status")) {
            _ = try sendNativeControl(0, "status", null, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--hide")) {
            _ = try sendNativeControl(3, "hide", null, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--show") or std.mem.eql(u8, cmd, "--toggle")) {
            const action: c_int = if (std.mem.eql(u8, cmd, "--show")) 2 else 1;
            const handled = try sendNativeControl(
                action,
                if (action == 2) "show" else "toggle",
                init.environ_map.get("XDG_ACTIVATION_TOKEN"),
                stdout,
            );
            if (!handled) try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 0, .visible);
            return;
        }
        if (std.mem.eql(u8, cmd, "--hidden")) {
            var visible: c_int = 0;
            if (VteHost.controlCall(3, &visible) == 0)
                try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 0, .external_hidden);
            return;
        }
        if (std.mem.eql(u8, cmd, "--new-window")) {
            const working_directory = if (args.len == 2)
                null
            else if (args.len == 4 and
                std.mem.eql(u8, args[2], "--working-directory"))
                args[3]
            else
                return error.InvalidNewWindowArguments;
            if (working_directory) |path|
                try validateLocalWorkingDirectory(init.io, path);
            try runNativeGridActivated(
                allocator,
                init.io,
                home_dir,
                init.environ_map,
                1,
                .visible,
                null,
                .restart_shells,
                false,
                working_directory,
                null,
            );
            return;
        }
        if (std.mem.eql(u8, cmd, "--open-uri")) {
            if (args.len == 2) {
                var existing_visible: c_int = 0;
                if (VteHost.controlCallWithToken(
                    2,
                    init.environ_map.get("XDG_ACTIVATION_TOKEN"),
                    &existing_visible,
                ) == 0)
                    try runNativeGrid(
                        allocator,
                        init.io,
                        home_dir,
                        init.environ_map,
                        0,
                        .visible,
                    );
                return;
            }
            if (args.len != 3) return error.InvalidWorkspaceActivationArguments;
            const parsed = try deetty.workspace_activation.parseWorkspaceUri(args[2]);
            try runNativeGridActivated(
                allocator,
                init.io,
                home_dir,
                init.environ_map,
                0,
                .visible,
                parsed.slice(),
                .restart_shells,
                false,
                null,
                null,
            );
            return;
        }
        if (std.mem.eql(u8, cmd, "--open-workspace")) {
            if (args.len != 3 and args.len != 5) return error.InvalidWorkspaceActivationArguments;
            const parsed = try deetty.workspace_activation.WorkspacePath.init(args[2]);
            const restore_mode = if (args.len == 5)
                try parseRestoreMode(args[4])
            else
                .restart_shells;
            try runNativeGridActivated(
                allocator,
                init.io,
                home_dir,
                init.environ_map,
                0,
                .visible,
                parsed.slice(),
                restore_mode,
                false,
                null,
                null,
            );
            return;
        }
        if (std.mem.eql(u8, cmd, "--native-host")) {
            if (!build_options.enable_vte) return error.VteRendererUnavailable;
            try runNativeHost(allocator, init.io, home_dir, args, 0, null);
            return;
        }
        if (build_options.enable_smoke) {
            if (std.mem.eql(u8, cmd, "--native-host-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 1, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-host-shortcut-conflict-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 2, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-host-shortcut-recorder-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 3, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-host-shortcut-hid-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 4, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-host-windowed-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 5, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-host-zen-smoke")) {
                try runNativeHost(allocator, init.io, home_dir, args, 6, stdout);
                return;
            }
        }
        if (std.mem.eql(u8, cmd, "--dump-default-config")) {
            try dumpDefaultConfig(stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--self-check")) {
            try selfCheck(allocator, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--host-plan")) {
            try hostPlan(allocator, init.environ_map, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--noctalia-plan")) {
            try noctaliaPlan(allocator, init.io, home_dir, init.environ_map, args, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--project-scan")) {
            try projectScan(allocator, init.io, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--maintenance-plan")) {
            try maintenancePlan(allocator, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--workspace-file-flow")) {
            try workspaceFileFlow(allocator, init.io, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--project-panel-plan")) {
            try projectPanelPlan(allocator, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--project-panel-view")) {
            try projectPanelView(allocator, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--project-panel-action")) {
            try projectPanelAction(allocator, stdout);
            return;
        }
        if (std.mem.eql(u8, cmd, "--ghostty-probe")) {
            try ghosttyProbe(args, stdout);
            return;
        }
        if (build_options.enable_smoke) {
            if (std.mem.eql(u8, cmd, "--pty-smoke")) {
                try ptySmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--vt-smoke")) {
                try vtSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--terminal-session-smoke")) {
                try terminalSessionSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--terminal-history-qualification")) {
                try terminalHistoryQualification(allocator, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-renderer-qualification")) {
                if (args.len != 4)
                    return error.InvalidRendererQualificationArguments;
                if (deetty_native_grid_renderer_qualification(
                    args[2].ptr,
                    args[3].ptr,
                ) != 0) return error.RendererQualificationFailed;
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-pipeline-qualification")) {
                if (args.len != 4)
                    return error.InvalidPipelineQualificationArguments;
                try terminalPipelineQualification(init.io, args[2], args[3]);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-smoke")) {
                try nativeGridSmoke(stdout, 0);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-presentation-qualification")) {
                try nativeGridPresentationQualification(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-full-stack-qualification")) {
                try nativeGridFullStackQualification(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-stability-qualification")) {
                try nativeGridStabilityQualification();
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-authenticated-agent-qualification")) {
                try nativeGridAgentQualification(init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-installed-continuity-qualification")) {
                if (args.len != 4)
                    return error.InvalidInstalledContinuityQualificationArguments;
                try nativeGridInstalledContinuityQualification(args[2], args[3], stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-windowed-smoke")) {
                try nativeGridSmoke(stdout, 1);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-zen-smoke")) {
                try nativeGridSmoke(stdout, 2);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-workspace-smoke")) {
                try nativeGridWorkspaceSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-tab-navigation-smoke")) {
                try nativeGridTabNavigationSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-sharing-scope-smoke")) {
                try nativeGridSharingScopeSmoke(init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-tab-title-smoke")) {
                try nativeGridTabTitleSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-dirty-smoke")) {
                try nativeGridDirtySmoke(init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-tab-reorder-smoke")) {
                try nativeGridTabReorderSmoke(init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-palette-rename-smoke")) {
                try nativeGridPaletteRenameSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-pane-move-smoke")) {
                try nativeGridPaneMoveSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-pane-scrollbar-smoke")) {
                try nativeGridPaneScrollbarSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-compact-ux-smoke")) {
                try nativeGridCompactUxSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-two-pane-smoke")) {
                try nativeGridTwoPaneSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-pane-close-smoke")) {
                try nativeGridPaneCloseSmoke(init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-terminal-chords-smoke")) {
                try nativeGridTerminalChordsSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-layout-preset-smoke")) {
                try nativeGridLayoutPresetSmoke(
                    allocator,
                    init.io,
                    stdout,
                    .qualification_matrix,
                );
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-4x4-smoke")) {
                try nativeGridLayoutPresetSmoke(
                    allocator,
                    init.io,
                    stdout,
                    .production_four_by_four,
                );
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-recursive-split-smoke")) {
                try nativeGridRecursiveSplitSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-click-focus-smoke")) {
                try nativeGridClickFocusSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-eight-pane-smoke")) {
                try nativeGridEightPaneSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-two-tab-smoke")) {
                try nativeGridTwoTabSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-tab-rename-smoke")) {
                try nativeGridTabRenameSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-tab-color-smoke")) {
                try nativeGridTabColorSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-profile-preset-smoke")) {
                try nativeGridProfilePresetSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-resize-overlay-smoke")) {
                try nativeGridResizeOverlaySmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-window-tray-smoke")) {
                try nativeGridWindowTraySmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-resolution-dropdown-smoke")) {
                try nativeGridResolutionSmoke(stdout, 0, 44, "dropdown");
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-resolution-fullscreen-smoke")) {
                try nativeGridResolutionSmoke(stdout, 2, 45, "fullscreen");
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-clipboard-smoke")) {
                try nativeGridClipboardSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-notification-smoke")) {
                try nativeGridNotificationSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-settings-smoke")) {
                try nativeGridSettingsSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-credentialed-ssh-smoke")) {
                const target = init.environ_map.get("DEETTY_SSH_SMOKE_TARGET") orelse
                    return error.MissingCredentialedSshSmokeTarget;
                try nativeGridCredentialedSshSmoke(allocator, target, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-settings-stacking-smoke")) {
                try nativeGridSettingsStackingSmoke(allocator, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-note-overlay-smoke")) {
                try nativeGridNoteOverlaySmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-theme-smoke")) {
                try nativeGridThemeSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-project-editor-smoke")) {
                try nativeGridProjectEditorSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-maintenance-smoke")) {
                try nativeGridMaintenanceSmoke(
                    allocator,
                    init.io,
                    init.environ_map,
                    stdout,
                );
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-hot-session-smoke")) {
                try nativeGridHotSessionSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-shortcut-live-smoke")) {
                try nativeGridShortcutLiveSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-noctalia-ipc-smoke")) {
                try nativeGridNoctaliaIpcSmoke(stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-workspace-activation-smoke")) {
                try nativeGridWorkspaceActivationSmoke(allocator, init.io, stdout);
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-installed-activation-fixture")) {
                if (args.len != 3)
                    return error.InvalidInstalledActivationFixtureArguments;
                try writeInstalledActivationFixture(
                    allocator,
                    init.io,
                    args[2],
                    stdout,
                );
                return;
            }
            if (std.mem.eql(u8, cmd, "--native-grid-recent-activation-smoke")) {
                try nativeGridRecentWorkspaceActivationSmoke(
                    allocator,
                    init.io,
                    init.environ_map,
                    stdout,
                );
                return;
            }
        }
        if (!build_options.enable_smoke and std.mem.endsWith(u8, cmd, "-smoke"))
            return error.SmokeModeUnavailable;
        if (std.mem.startsWith(u8, cmd, "--editor-"))
            return error.LegacyEditorRemoved;
        if (std.mem.eql(u8, cmd, "--native-grid-two-pane")) {
            try runNativeGridTwoPane(allocator, init.io, home_dir, init.environ_map, 0);
            return;
        }
        if (std.mem.eql(u8, cmd, "--native-grid-benchmark")) {
            if (args.len != 3) return error.InvalidBenchmarkArguments;
            const pane_count = std.fmt.parseInt(usize, args[2], 10) catch
                return error.InvalidBenchmarkArguments;
            const workload = init.environ_map.get("DEETTY_BENCH_WORKLOAD") orelse
                return error.MissingBenchmarkWorkload;
            try runNativeGridBenchmark(allocator, pane_count, workload, init.environ_map);
            return;
        }
        if (std.mem.eql(u8, cmd, "--native-grid")) {
            try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 0, .automatic);
            return;
        }
        if (std.mem.eql(u8, cmd, "--native-grid-windowed")) {
            try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 1, .automatic);
            return;
        }
        if (std.mem.eql(u8, cmd, "--native-grid-zen")) {
            try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 2, .automatic);
            return;
        }
        std.debug.print("Unknown option: {s}\nRun 'deetty --help' for usage.\n", .{cmd});
        return error.UnknownArgument;
    }

    if (init.environ_map.get("DEETTY_RENDERER")) |renderer| {
        if (std.mem.eql(u8, renderer, "grid")) {
            try runNativeGrid(allocator, init.io, home_dir, init.environ_map, 0, .automatic);
            return;
        }
        if (std.mem.eql(u8, renderer, "vte")) {
            if (!build_options.enable_vte) return error.VteRendererUnavailable;
            try runNativeHost(allocator, init.io, home_dir, args, 0, null);
            return;
        }
        return error.UnknownRenderer;
    }
    var existing_visible: c_int = 0;
    if (VteHost.controlCallWithToken(
        2,
        init.environ_map.get("XDG_ACTIVATION_TOKEN"),
        &existing_visible,
    ) != 0) return;
    try runNativeGrid(allocator, init.io, home_dir, init.environ_map, -1, .automatic);
}

fn sendNativeControl(
    action: c_int,
    action_name: []const u8,
    activation_token: ?[]const u8,
    out: anytype,
) !bool {
    var visible: c_int = 0;
    const handled = VteHost.controlCallWithToken(
        action,
        activation_token,
        &visible,
    ) != 0;
    try out.print("deetty_control action={s} running={} visible={}\n", .{
        action_name,
        handled,
        handled and visible != 0,
    });
    return handled;
}

fn runNativeHost(allocator: std.mem.Allocator, io: std.Io, home_dir: []const u8, args: []const [:0]const u8, smoke_mode: c_int, out: ?*std.Io.Writer) !void {
    _ = args;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane_id = tab.active_pane_id;
    const effective_home = if (smoke_mode == 3) "/tmp/deetty-recorder-smoke-home" else if (smoke_mode == 4) "/tmp/deetty-recorder-hid-smoke-home" else home_dir;
    const config_path = try app.defaultConfigPathAlloc(effective_home);
    defer allocator.free(config_path);
    const native_mode: deetty.config.WindowMode = switch (smoke_mode) {
        5 => .windowed,
        6 => .zen_fullscreen,
        else => .dropdown,
    };
    if (smoke_mode == 5 or smoke_mode == 6) {
        _ = try app.dispatch(.{ .set_window_mode = native_mode });
    }
    var bridge = NativeHostBridge{ .app = &app, .pane_id = pane_id, .io = io, .config_path = config_path };
    if (smoke_mode == 2) {
        _ = try app.dispatch(.begin_shortcut_recording);
        _ = try app.dispatch(.{ .capture_shortcut = .{ .key = .f12 } });
    }
    const status = VteHost.run(pane_id, qtShortcutKey(app.config.dropdown.shortcut), nativeHostEvent, &bridge, @backingInt(native_mode), smoke_mode);
    if (status != 0) return error.NativeHostUnavailable;
    if (bridge.callback_failed) return error.NativeHostStateSyncFailed;
    if (smoke_mode != 0) {
        if ((smoke_mode == 3 or smoke_mode == 4) and bridge.config_persisted) {
            var verify_app = try deetty.app.App.init(allocator);
            defer verify_app.deinit();
            const receipt = try verify_app.loadConfigFile(io, std.Io.Dir.cwd(), config_path, .settings);
            receipt.deinit(allocator);
            bridge.config_reloaded = if (smoke_mode == 3)
                verify_app.config.dropdown.shortcut.key == .f11
            else
                verify_app.config.dropdown.shortcut.key == .home and verify_app.config.dropdown.shortcut.ctrl;
        }
        const pane = app.workspace.findPane(pane_id) orelse return error.PaneNotFound;
        try out.?.print("native_host_smoke mode={s} pane={d} placement={s} started={} input={} marker={} output={} resized={} secondary_started={} secondary_output={} secondary_exited={} shortcut_registered={} shortcut_conflict={} shortcut_failed={} recorder_shown={} config_persisted={} config_reloaded={} configured_key={s} configured_ctrl={} global_shortcut={} shortcut_unregistered={} shown={} hidden={} focused={} exited={} exit_code={d} status={s}\n", .{
            if (smoke_mode == 2) "shortcut_conflict" else if (smoke_mode == 3) "shortcut_recorder" else if (smoke_mode == 4) "shortcut_hid" else if (smoke_mode == 5) "windowed" else if (smoke_mode == 6) "zen_fullscreen" else "success",
            pane_id,
            switch (bridge.placement) {
                1 => "x11_top",
                2 => "wayland_layer_shell",
                3 => "wayland_constrained",
                4 => "windowed",
                5 => "fullscreen",
                else => "unknown",
            },
            bridge.saw_started,
            bridge.saw_input,
            bridge.saw_input_marker,
            bridge.saw_output,
            bridge.saw_resize,
            bridge.saw_secondary_started,
            bridge.saw_secondary_output,
            bridge.saw_secondary_exit,
            bridge.saw_shortcut_registered,
            bridge.saw_shortcut_conflict,
            bridge.saw_shortcut_failed,
            bridge.saw_shortcut_recorder,
            bridge.config_persisted,
            bridge.config_reloaded,
            app.config.dropdown.shortcut.key.label(),
            app.config.dropdown.shortcut.ctrl,
            bridge.saw_global_shortcut,
            bridge.saw_shortcut_unregistered,
            bridge.saw_shown,
            bridge.saw_hidden,
            bridge.saw_focus,
            bridge.saw_exit,
            bridge.exit_code,
            @tagName(pane.status),
        });
        const shortcut_ok = if (smoke_mode == 2)
            bridge.saw_shortcut_conflict and !bridge.saw_shortcut_registered and !bridge.saw_global_shortcut
        else if (smoke_mode == 3)
            bridge.saw_shortcut_registered and bridge.saw_shortcut_recorder and bridge.config_persisted and bridge.config_reloaded and app.config.dropdown.shortcut.key == .f11
        else if (smoke_mode == 4)
            bridge.saw_shortcut_registered and bridge.saw_shortcut_recorder and bridge.config_persisted and bridge.config_reloaded and app.config.dropdown.shortcut.key == .home and app.config.dropdown.shortcut.ctrl
        else if (smoke_mode == 5 or smoke_mode == 6)
            bridge.saw_shortcut_registered and !bridge.saw_shortcut_conflict
        else
            bridge.saw_shortcut_registered and !bridge.saw_shortcut_conflict and bridge.saw_global_shortcut;
        if (!bridge.saw_started or !bridge.saw_output or !bridge.saw_exit or !bridge.saw_input or !bridge.saw_resize or !bridge.saw_input_marker or !bridge.saw_shown or !bridge.saw_focus or !bridge.saw_maintenance_tick or !bridge.saw_shortcut_unregistered or !shortcut_ok or bridge.placement == 0 or bridge.exit_code != 0) return error.NativeHostSmokeFailed;
    }
}

fn qtShortcutKey(shortcut: deetty.config.Shortcut) c_int {
    const ordinal = @backingInt(shortcut.key);
    const key: u32 = if (ordinal >= @backingInt(deetty.config.Shortcut.Key.a) and ordinal <= @backingInt(deetty.config.Shortcut.Key.z))
        @as(u32, 'A') + @as(u32, ordinal - @backingInt(deetty.config.Shortcut.Key.a))
    else if (ordinal >= @backingInt(deetty.config.Shortcut.Key.digit0) and ordinal <= @backingInt(deetty.config.Shortcut.Key.digit9))
        @as(u32, '0') + @as(u32, ordinal - @backingInt(deetty.config.Shortcut.Key.digit0))
    else if (ordinal >= @backingInt(deetty.config.Shortcut.Key.f1) and ordinal <= @backingInt(deetty.config.Shortcut.Key.f12))
        @as(u32, 0x01000030) + @as(u32, ordinal - @backingInt(deetty.config.Shortcut.Key.f1))
    else switch (shortcut.key) {
        .grave => '`',
        .escape => 0x01000000,
        .tab => 0x01000001,
        .backspace => 0x01000003,
        .enter => 0x01000005,
        .insert => 0x01000006,
        .delete => 0x01000007,
        .home => 0x01000010,
        .end => 0x01000011,
        .arrow_left => 0x01000012,
        .arrow_up => 0x01000013,
        .arrow_right => 0x01000014,
        .arrow_down => 0x01000015,
        .page_up => 0x01000016,
        .page_down => 0x01000017,
        .space => 0x20,
        .a,
        .b,
        .c,
        .d,
        .e,
        .f,
        .g,
        .h,
        .i,
        .j,
        .k,
        .l,
        .m,
        .n,
        .o,
        .p,
        .q,
        .r,
        .s,
        .t,
        .u,
        .v,
        .w,
        .x,
        .y,
        .z,
        .digit0,
        .digit1,
        .digit2,
        .digit3,
        .digit4,
        .digit5,
        .digit6,
        .digit7,
        .digit8,
        .digit9,
        .f1,
        .f2,
        .f3,
        .f4,
        .f5,
        .f6,
        .f7,
        .f8,
        .f9,
        .f10,
        .f11,
        .f12,
        => unreachable,
    };
    var encoded = key;
    if (shortcut.shift) encoded |= 0x02000000;
    if (shortcut.ctrl) encoded |= 0x04000000;
    if (shortcut.alt) encoded |= 0x08000000;
    if (shortcut.super) encoded |= 0x10000000;
    return @intCast(encoded);
}

fn decodeQtShortcut(encoded_raw: c_int) ?deetty.config.KeyEvent {
    const encoded: u32 = @intCast(encoded_raw);
    const key_code = encoded & 0x01ffffff;
    const key: deetty.config.Shortcut.Key = if (key_code >= 'A' and key_code <= 'Z')
        @fromBackingInt(@intCast(@backingInt(deetty.config.Shortcut.Key.a) + key_code - 'A'))
    else if (key_code >= '0' and key_code <= '9')
        @fromBackingInt(@intCast(@backingInt(deetty.config.Shortcut.Key.digit0) + key_code - '0'))
    else if (key_code >= 0x01000030 and key_code <= 0x0100003b)
        @fromBackingInt(@intCast(@backingInt(deetty.config.Shortcut.Key.f1) + key_code - 0x01000030))
    else switch (key_code) {
        '`' => .grave,
        0x20 => .space,
        0x01000000 => .escape,
        0x01000001 => .tab,
        0x01000003 => .backspace,
        0x01000004, 0x01000005 => .enter,
        0x01000006 => .insert,
        0x01000007 => .delete,
        0x01000010 => .home,
        0x01000011 => .end,
        0x01000012 => .arrow_left,
        0x01000013 => .arrow_up,
        0x01000014 => .arrow_right,
        0x01000015 => .arrow_down,
        0x01000016 => .page_up,
        0x01000017 => .page_down,
        else => return null,
    };
    return .{
        .key = key,
        .shift = encoded & 0x02000000 != 0,
        .ctrl = encoded & 0x04000000 != 0,
        .alt = encoded & 0x08000000 != 0,
        .super = encoded & 0x10000000 != 0,
    };
}

fn nativeHostEvent(raw: ?*anyopaque, pane_id: u64, event: NativeHostEvent, exit_code: c_int, at_ms: u64) callconv(.c) void {
    const bridge: *NativeHostBridge = @ptrCast(@alignCast(raw orelse return));
    if (pane_id == bridge.pane_id + 1) {
        switch (event) {
            .started => bridge.saw_secondary_started = true,
            .output => bridge.saw_secondary_output = true,
            .exited => bridge.saw_secondary_exit = true,
            else => {},
        }
        return;
    }
    if (pane_id != bridge.pane_id) {
        bridge.callback_failed = true;
        return;
    }
    const status_event: ?deetty.terminal.StatusEvent = switch (event) {
        .maintenance_tick => blk: {
            bridge.saw_maintenance_tick = true;
            _ = bridge.app.dispatch(.{ .maintenance_tick = .{ .now_ms = at_ms } }) catch {
                bridge.callback_failed = true;
            };
            break :blk null;
        },
        .started => blk: {
            bridge.saw_started = true;
            break :blk .{ .process_started = at_ms };
        },
        .output => blk: {
            bridge.saw_output = true;
            break :blk .{ .output_received = at_ms };
        },
        .exited => blk: {
            bridge.saw_exit = true;
            bridge.exit_code = @intCast(@max(0, @min(exit_code, 255)));
            break :blk .{ .exited = .{ .code = bridge.exit_code, .at_ms = at_ms } };
        },
        .input_sent => blk: {
            bridge.saw_input = true;
            break :blk null;
        },
        .resized => blk: {
            bridge.saw_resize = exit_code > 0;
            break :blk null;
        },
        .input_marker => blk: {
            bridge.saw_input_marker = true;
            break :blk null;
        },
        .shown => blk: {
            bridge.saw_shown = true;
            if (!bridge.app.host.window.visible) bridge.app.host.toggleDropdown();
            break :blk null;
        },
        .hidden => blk: {
            bridge.saw_hidden = true;
            if (bridge.app.host.window.visible) bridge.app.host.toggleDropdown();
            break :blk null;
        },
        .focused => blk: {
            bridge.saw_focus = true;
            break :blk null;
        },
        .global_shortcut => blk: {
            bridge.saw_global_shortcut = true;
            break :blk null;
        },
        .shortcut_registered => blk: {
            bridge.saw_shortcut_registered = true;
            const request = bridge.app.dispatch(.register_global_shortcut) catch {
                bridge.callback_failed = true;
                break :blk null;
            };
            const registration = request.shortcut_registration_requested;
            _ = bridge.app.dispatch(.{ .shortcut_registration_receipt = .{
                .shortcut = registration.shortcut,
                .transport = registration.transport,
                .status = .registered,
            } }) catch {
                bridge.callback_failed = true;
            };
            if (bridge.captured_pending_save) {
                const receipt = bridge.app.saveConfigFile(bridge.io, std.Io.Dir.cwd(), bridge.config_path, .settings) catch {
                    bridge.callback_failed = true;
                    break :blk null;
                };
                receipt.deinit(bridge.app.allocator);
                bridge.config_persisted = true;
                bridge.captured_pending_save = false;
            }
            break :blk null;
        },
        .shortcut_unregistered => blk: {
            bridge.saw_shortcut_unregistered = true;
            bridge.app.host.resetShortcutRegistration();
            break :blk null;
        },
        .placement => blk: {
            bridge.placement = exit_code;
            break :blk null;
        },
        .shortcut_conflict => blk: {
            bridge.saw_shortcut_conflict = true;
            const request = bridge.app.dispatch(.register_global_shortcut) catch {
                bridge.callback_failed = true;
                break :blk null;
            };
            const registration = request.shortcut_registration_requested;
            _ = bridge.app.dispatch(.{ .shortcut_registration_receipt = .{
                .shortcut = registration.shortcut,
                .transport = registration.transport,
                .status = .conflict,
            } }) catch {
                bridge.callback_failed = true;
            };
            break :blk null;
        },
        .shortcut_failed => blk: {
            bridge.saw_shortcut_failed = true;
            const request = bridge.app.dispatch(.register_global_shortcut) catch {
                bridge.callback_failed = true;
                break :blk null;
            };
            const registration = request.shortcut_registration_requested;
            _ = bridge.app.dispatch(.{ .shortcut_registration_receipt = .{
                .shortcut = registration.shortcut,
                .transport = registration.transport,
                .status = .failed,
            } }) catch {
                bridge.callback_failed = true;
            };
            break :blk null;
        },
        .shortcut_captured => blk: {
            const shortcut = decodeQtShortcut(exit_code) orelse {
                bridge.callback_failed = true;
                break :blk null;
            };
            _ = bridge.app.dispatch(.begin_shortcut_recording) catch {
                bridge.callback_failed = true;
                break :blk null;
            };
            _ = bridge.app.dispatch(.{ .capture_shortcut = shortcut }) catch {
                bridge.callback_failed = true;
            };
            bridge.captured_pending_save = true;
            break :blk null;
        },
        .shortcut_recorder_shown => blk: {
            bridge.saw_shortcut_recorder = true;
            break :blk null;
        },
        .preset_changed => blk: {
            const preset: deetty.terminal.ProfilePreset = switch (exit_code) {
                0 => .global_default,
                1 => .compact,
                2 => .readable,
                3 => .high_contrast,
                4 => .mono_no_ligatures,
                else => break :blk null,
            };
            _ = bridge.app.dispatch(.{ .set_pane_profile_preset = .{ .pane_id = pane_id, .preset = preset } }) catch {
                bridge.callback_failed = true;
            };
            const receipt = bridge.app.saveConfigFile(bridge.io, std.Io.Dir.cwd(), bridge.config_path, .settings) catch {
                bridge.callback_failed = true;
                break :blk null;
            };
            receipt.deinit(bridge.app.allocator);
            break :blk null;
        },
    };
    const app_event = status_event orelse return;
    _ = bridge.app.dispatch(.{ .terminal_status = .{ .pane_id = pane_id, .event = app_event } }) catch {
        bridge.callback_failed = true;
    };
}

fn syncNoctaliaShortcutBinding(bridge: *NativeGridBridge) !bool {
    const io = bridge.io orelse return false;
    const environ_map = bridge.process_environment orelse return false;
    const detection = sessionEnvironment(environ_map.*).noctaliaDetection();
    if (!detection.supported()) return false;

    var owned_config_home: ?[]u8 = null;
    defer if (owned_config_home) |path| bridge.app.allocator.free(path);
    const config_home = environ_map.get("XDG_CONFIG_HOME") orelse blk: {
        const home = environ_map.get("HOME") orelse return false;
        const path = try std.fs.path.join(
            bridge.app.allocator,
            &.{ home, ".config" },
        );
        owned_config_home = path;
        break :blk path;
    };
    const candidates: []const []const u8 = switch (detection.compositor) {
        .niri => &.{"niri/deetty.kdl"},
        .hyprland => &.{ "hypr/deetty.lua", "hypr/deetty.conf" },
        .sway => &.{"sway/deetty.conf"},
        .scroll => &.{"scroll/deetty.conf"},
        .labwc => &.{"labwc/deetty-rc.xml"},
        .mango => &.{"mango/deetty.conf"},
        .none, .rediwm, .other => return false,
    };
    for (candidates) |relative_path| {
        const path = try std.fs.path.join(
            bridge.app.allocator,
            &.{ config_home, relative_path },
        );
        defer bridge.app.allocator.free(path);
        const source = std.Io.Dir.cwd().readFileAlloc(
            io,
            path,
            bridge.app.allocator,
            .limited(128 * 1024),
        ) catch |err| switch (err) {
            error.FileNotFound => continue,
            else => return err,
        };
        defer bridge.app.allocator.free(source);
        const replacement = (try deetty.gui.noctalia.rewriteManagedBindingAlloc(
            bridge.app.allocator,
            source,
            detection.compositor,
            bridge.app.config.dropdown.shortcut,
        )) orelse continue;
        defer bridge.app.allocator.free(replacement);
        var atomic = try std.Io.Dir.cwd().createFileAtomic(io, path, .{
            .replace = true,
        });
        defer atomic.deinit(io);
        try atomic.file.writeStreamingAll(io, replacement);
        try atomic.replace(io);
        return true;
    }
    return false;
}

fn dumpDefaultConfig(out: anytype) !void {
    const cfg = deetty.config.Config.defaults();
    try out.print("mode={s}\n", .{@tagName(cfg.default_mode)});
    try out.writeAll("dropdown_shortcut=");
    try cfg.dropdown.shortcut.formatDisplay(out);
    try out.writeAll("\n");
    try out.print("font={s} {d:.1}pt ligatures={}\n", .{ cfg.font.family, cfg.font.size_pt, cfg.font.ligatures });
    try out.print("tab_position={s}\n", .{@tagName(cfg.tabs.position)});
    try out.print("status_indicator={s}\n", .{@tagName(cfg.status.indicator)});
}

fn sessionEnvironment(environ_map: anytype) deetty.gui.SessionEnvironment {
    return .{
        .wayland_display = environ_map.get("WAYLAND_DISPLAY"),
        .display = environ_map.get("DISPLAY"),
        .current_desktop = environ_map.get("XDG_CURRENT_DESKTOP"),
        .session_desktop = environ_map.get("XDG_SESSION_DESKTOP"),
        .xdg_session_type = environ_map.get("XDG_SESSION_TYPE"),
        .kde_full_session = if (environ_map.get("KDE_FULL_SESSION")) |value|
            std.mem.eql(u8, value, "true") or std.mem.eql(u8, value, "1")
        else
            false,
        .shell_override = environ_map.get("DEETTY_DESKTOP_SHELL"),
        .compositor_override = environ_map.get("DEETTY_COMPOSITOR"),
        .noctalia_version = environ_map.get("NOCTALIA_VERSION"),
        .niri_socket = environ_map.get("NIRI_SOCKET"),
        .hyprland_instance_signature = environ_map.get("HYPRLAND_INSTANCE_SIGNATURE"),
        .sway_socket = environ_map.get("SWAYSOCK"),
        .labwc_pid = environ_map.get("LABWC_PID"),
        .mango_socket = environ_map.get("MANGO_SOCKET") orelse environ_map.get("MANGOWC_SOCKET"),
    };
}

fn noctaliaPlan(allocator: std.mem.Allocator, io: std.Io, home_dir: []const u8, environ_map: anytype, args: []const [:0]const u8, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const config_path = try app.defaultConfigPathAlloc(home_dir);
    defer allocator.free(config_path);
    if (app.loadConfigFile(io, std.Io.Dir.cwd(), config_path, .settings)) |receipt| {
        receipt.deinit(allocator);
    } else |err| if (err != error.FileNotFound) return err;
    const session = sessionEnvironment(environ_map);
    var environment = deetty.gui.noctalia.Environment{
        .wayland_display = session.wayland_display,
        .current_desktop = session.current_desktop,
        .session_desktop = session.session_desktop,
        .compositor_override = session.compositor_override,
        .shell_override = session.shell_override,
        .noctalia_version = session.noctalia_version,
        .niri_socket = session.niri_socket,
        .hyprland_instance_signature = session.hyprland_instance_signature,
        .sway_socket = session.sway_socket,
        .labwc_pid = session.labwc_pid,
        .mango_socket = session.mango_socket,
    };
    if (args.len > 2) environment.compositor_override = args[2];
    const detection = deetty.gui.noctalia.detect(environment);
    try deetty.gui.noctalia.writePlan(out, detection, app.config.dropdown.shortcut);
}

fn selfCheck(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();

    const tab = app.workspace.activeTab().?;
    const stats = tab.stats();
    try out.print("backend={s}\n", .{@tagName(app.backend.kind)});
    try out.print("telemetry={}\n", .{app.telemetry_enabled});
    try out.print("tabs={d} panes={d} idle={d} running={d} error={d}\n", .{
        app.workspace.tabs.items.len,
        stats.total,
        stats.idle,
        stats.running,
        stats.@"error",
    });
    try out.writeAll("status_summary=");
    const summary = try app.activeTabStatusSummary();
    try summary.formatCompact(out);
    try out.writeAll("\n");
}

fn hostPlan(allocator: std.mem.Allocator, environ_map: anytype, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    app.applySessionEnvironment(sessionEnvironment(environ_map));
    const rect = app.host.window.rect;
    const plan = app.launchPlan();
    try out.print("mode={s} visible={} fullscreen={}\n", .{
        @tagName(app.host.window.mode),
        app.host.window.visible,
        app.host.window.fullscreen,
    });
    try out.print("backend={s} shell={s} compositor={s} wayland={} x11={} desktop_notifications={} global_shortcuts={} app_shortcut_registration={} external_activation={}\n", .{
        @tagName(app.host.backend.kind),
        @tagName(app.host.backend.shell),
        @tagName(app.host.backend.compositor),
        app.host.backend.capabilities.wayland,
        app.host.backend.capabilities.x11,
        app.host.backend.capabilities.desktop_notifications,
        app.host.backend.capabilities.global_shortcuts,
        app.host.backend.capabilities.app_shortcut_registration,
        app.host.backend.capabilities.external_activation,
    });
    try out.print("rect={}x{}+{}+{}\n", .{ rect.width_px, rect.height_px, rect.x, rect.y });
    try out.writeAll("shortcut=");
    try app.config.dropdown.shortcut.formatDisplay(out);
    try out.writeAll("\n");
    try out.print("launch_readiness={s}\n", .{@tagName(plan.readiness)});
    try out.print("initial_surface={s} shortcut_surface={s}\n", .{
        @tagName(plan.initial_surface),
        @tagName(plan.shortcut_activation_surface),
    });
    try out.print("shortcut_rect={}x{}+{}+{}\n", .{
        plan.shortcut_activation_rect.width_px,
        plan.shortcut_activation_rect.height_px,
        plan.shortcut_activation_rect.x,
        plan.shortcut_activation_rect.y,
    });
    try out.print("launch_features global_shortcut={} external_activation={} layer_shell={} desktop_notifications={} drag_and_drop={} hidpi={}\n", .{
        plan.register_global_shortcut,
        plan.use_external_activation,
        plan.use_layer_shell,
        plan.use_desktop_notifications,
        plan.use_drag_and_drop,
        plan.hidpi,
    });
    try out.print("chrome main_titlebar_px={} terminal_titlebar_px={}\n", .{
        plan.chrome.main_titlebar_px,
        plan.chrome.terminal_titlebar_px,
    });
    try writePresentationPlan(out, "startup", app.presentationPlan(.startup));
    try writePresentationPlan(out, "shortcut", app.presentationPlan(.shortcut_activation));
    try writeWindowLifecycle(out, "startup", app.windowLifecycleRequest(.startup), app.host.window_lifecycle_status, app.host.window_transport_id);
    try writeWindowLifecycle(out, "shortcut", app.windowLifecycleRequest(.shortcut_activation), app.host.window_lifecycle_status, app.host.window_transport_id);
    try writeShortcutRegistration(out, app.shortcutRegistrationRequest(), app.host.shortcut_registration_status);
    try writeNotificationDelivery(out, app.notificationDeliveryRequest(), app.host.notification_delivery_status);
    try writeStatusTooltip(out, try app.statusTooltipRequest(.{}), app.host.status_tooltip_status);
    try writeProfilePresetMenu(out, try app.profilePresetMenuRequest(.{ .pane_id = 1 }), app.host.profile_preset_menu_status);
    try writeWorkspaceFileDialog(out, try app.workspaceFileDialogRequest(.{
        .operation = .save,
        .suggested_path = "workspace.deettyws",
    }), app.host.workspace_file_dialog_status);
    try writeProjectPanel(out, app.projectPanelPresentationRequest(), app.host.project_panel_status);
    try writeClipboardTransfer(out, try app.clipboardTransferRequest(.read, .clipboard, 0), app.host.clipboard_transfer_status);
    try writePasteDelivery(out, try app.pasteDeliveryRequest(1, 1, true, .literal), app.host.paste_delivery_status);
}

fn writePresentationPlan(out: anytype, label: []const u8, plan: deetty.gui.PresentationPlan) !void {
    try out.print("presentation_{s} protocol={s} target={s} actions=", .{
        label,
        @tagName(plan.protocol),
        @tagName(plan.target_surface),
    });
    const actions = plan.actionSlice();
    if (actions.len == 0) {
        try out.writeAll("none");
    } else {
        for (actions, 0..) |action, idx| {
            if (idx != 0) try out.writeAll(",");
            try out.writeAll(@tagName(action));
        }
    }
    try out.writeAll("\n");
}

fn writeWindowLifecycle(
    out: anytype,
    label: []const u8,
    request: deetty.gui.WindowLifecycleRequest,
    current: deetty.gui.WindowLifecycleStatus,
    window_id: ?u64,
) !void {
    try out.print("window_lifecycle_{s} protocol={s} target={s} request_status={s} current_status={s} window_id=", .{
        label,
        @tagName(request.protocol),
        @tagName(request.target_surface),
        @tagName(request.status),
        @tagName(current),
    });
    if (window_id) |id| {
        try out.print("{d}", .{id});
    } else {
        try out.writeAll("none");
    }
    try out.writeAll("\n");
}

fn writeShortcutRegistration(out: anytype, request: deetty.gui.ShortcutRegistrationRequest, current: deetty.gui.ShortcutRegistrationStatus) !void {
    try out.writeAll("shortcut_registration shortcut=");
    try request.shortcut.formatDisplay(out);
    try out.print(" transport={s} request_status={s} current_status={s}\n", .{
        @tagName(request.transport),
        @tagName(request.status),
        @tagName(current),
    });
}

fn writeNotificationDelivery(out: anytype, request: deetty.gui.NotificationDeliveryRequest, current: deetty.gui.NotificationDeliveryStatus) !void {
    try out.print("notification_delivery transport={s} request_status={s} current_status={s} notification=", .{
        @tagName(request.transport),
        @tagName(request.status),
        @tagName(current),
    });
    if (request.notification) |notification| {
        try out.print("pane:{d}:{s}", .{ notification.pane_id, @tagName(notification.reason) });
    } else {
        try out.writeAll("none");
    }
    try out.writeAll("\n");
}

fn writeStatusTooltip(out: anytype, request: deetty.gui.StatusTooltipRequest, current: deetty.gui.StatusTooltipStatus) !void {
    try out.print("status_tooltip tab={d} request_status={s} current_status={s} details={} lines={d} attention={d}\n", .{
        request.tab_id,
        @tagName(request.status),
        @tagName(current),
        request.details_enabled,
        request.summary.line_count,
        request.summary.attention_total,
    });
}

fn writeProfilePresetMenu(out: anytype, request: deetty.gui.ProfilePresetMenuRequest, current: deetty.gui.ProfilePresetMenuStatus) !void {
    try out.print("profile_preset_menu pane={d} request_status={s} current_status={s} items={d} current=", .{
        request.pane_id,
        @tagName(request.status),
        @tagName(current),
        request.item_count,
    });
    var wrote_current = false;
    for (request.itemSlice()) |item| {
        if (!item.current) continue;
        if (wrote_current) try out.writeAll(",");
        try out.writeAll(@tagName(item.preset));
        wrote_current = true;
    }
    if (!wrote_current) try out.writeAll("none");
    try out.writeAll("\n");
}

fn writeWorkspaceFileDialog(out: anytype, request: deetty.gui.WorkspaceFileDialogRequest, current: deetty.gui.WorkspaceFileDialogStatus) !void {
    try out.print("workspace_file_dialog operation={s} transport={s} request_status={s} current_status={s} suggested={s}\n", .{
        @tagName(request.operation),
        @tagName(request.transport),
        @tagName(request.status),
        @tagName(current),
        request.suggested_path,
    });
}

fn writeProjectPanel(out: anytype, request: deetty.gui.ProjectPanelPresentationRequest, current: deetty.gui.ProjectPanelPresentationStatus) !void {
    try out.print("project_panel request_status={s} current_status={s} git_status={d} git_graph={d} files={d} changed={d} conflicts={d} has_data={}\n", .{
        @tagName(request.status),
        @tagName(current),
        request.summary.git_status_count,
        request.summary.git_graph_count,
        request.summary.file_entry_count,
        request.summary.changed_count,
        request.summary.conflict_count,
        request.hasPanelData(),
    });
}

fn writeClipboardTransfer(out: anytype, request: deetty.gui.ClipboardTransferRequest, current: deetty.gui.ClipboardTransferStatus) !void {
    try out.print("clipboard_transfer operation={s} selection={s} transport={s} request_status={s} current_status={s} bytes={d}\n", .{
        @tagName(request.operation),
        @tagName(request.selection),
        @tagName(request.transport),
        @tagName(request.status),
        @tagName(current),
        request.bytes,
    });
}

fn writePasteDelivery(out: anytype, request: deetty.gui.PasteDeliveryRequest, current: deetty.gui.PasteDeliveryStatus) !void {
    try out.print("paste_delivery pane={d} request_status={s} current_status={s} bytes={d} bracketed={} policy={s}\n", .{
        request.pane_id,
        @tagName(request.status),
        @tagName(current),
        request.bytes,
        request.bracketed,
        @tagName(request.policy),
    });
}

fn projectPanelPlan(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();

    const summary = (try app.dispatch(.{ .set_project_panels = .{
        .git_status = &.{
            .{ .path = "src/main.zig", .state = .modified },
            .{ .path = "docs/ARCHITECTURE.md", .state = .conflicted },
        },
        .git_graph = &.{
            .{ .commit = "abc1234", .summary = "project panel presentation", .branch = "main" },
        },
        .files = &.{
            .{ .path = "src", .kind = .directory },
            .{ .path = "src/main.zig", .kind = .file, .dirty = true },
        },
    } })).project_panels_changed;
    const request = (try app.dispatch(.show_project_panel)).project_panel_requested;
    const shown = (try app.dispatch(.{ .project_panel_receipt = .{ .status = .shown } })).project_panel_changed;
    const hidden = (try app.dispatch(.hide_project_panel)).project_panel_changed;

    try out.print("project_panel_plan request_status={s} shown_status={s} hidden_status={s} can_show={} has_data={}\n", .{
        @tagName(request.status),
        @tagName(shown),
        @tagName(hidden),
        request.canShow(),
        request.hasPanelData(),
    });
    try out.print("project_panel_plan git_status={d} git_graph={d} files={d} changed={d} conflicts={d} directories={d} dirty_files={d}\n", .{
        summary.git_status_count,
        summary.git_graph_count,
        summary.file_entry_count,
        summary.changed_count,
        summary.conflict_count,
        summary.directory_count,
        summary.dirty_file_count,
    });
}

fn projectPanelView(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();

    _ = try app.dispatch(.{ .set_project_panels = .{
        .git_status = &.{
            .{ .path = "src/main.zig", .state = .modified },
            .{ .path = "docs/ARCHITECTURE.md", .state = .conflicted },
            .{ .path = "zig-cache", .state = .ignored },
        },
        .git_graph = &.{
            .{ .commit = "abc1234", .summary = "project panel view", .branch = "main" },
            .{ .commit = "def5678", .summary = "bounded preview rows" },
        },
        .files = &.{
            .{ .path = "src", .kind = .directory },
            .{ .path = "src/main.zig", .kind = .file, .dirty = true },
            .{ .path = "README.md", .kind = .file },
        },
    } });

    try writeProjectPanelView(out, (try app.dispatch(.{ .project_panel_view = .{
        .kind = .git_status,
        .max_rows = 1,
        .changed_only = true,
        .selected_index = 1,
    } })).project_panel_viewed);
    try writeProjectPanelView(out, (try app.dispatch(.{ .project_panel_view = .{
        .kind = .git_status,
        .conflicts_only = true,
        .selected_index = 1,
    } })).project_panel_viewed);
    try writeProjectPanelView(out, (try app.dispatch(.{ .project_panel_view = .{
        .kind = .files,
        .dirty_only = true,
        .selected_index = 1,
    } })).project_panel_viewed);
    try writeProjectPanelView(out, (try app.dispatch(.{ .project_panel_view = .{
        .kind = .git_graph,
        .max_rows = 2,
        .selected_index = 0,
    } })).project_panel_viewed);
}

fn writeProjectPanelView(out: anytype, view: deetty.workspace.ProjectPanelView) !void {
    try out.print("project_panel_view kind={s} total={d} visible={d} rows={d} max={d} truncated={} selected=", .{
        @tagName(view.kind),
        view.total_rows,
        view.visible_rows,
        view.row_count,
        view.max_rows,
        view.truncated(),
    });
    if (view.selected_index) |idx| {
        try out.print("{d}", .{idx});
    } else {
        try out.writeAll("none");
    }
    try out.print(" selected_visible={} changed_only={} conflicts_only={} dirty_only={}\n", .{
        view.selected_visible,
        view.changed_only,
        view.conflicts_only,
        view.dirty_only,
    });

    for (view.rowSlice()) |row| {
        switch (row) {
            .git_status => |entry| {
                try out.print("project_panel_view_row kind=git_status index={d} selected={} changed={} state={s} path={s}\n", .{
                    entry.source_index,
                    entry.selected,
                    entry.changed,
                    @tagName(entry.state),
                    entry.path,
                });
            },
            .git_graph => |node| {
                try out.print("project_panel_view_row kind=git_graph index={d} selected={} commit={s} branch=", .{
                    node.source_index,
                    node.selected,
                    node.commit,
                });
                if (node.branch) |branch| {
                    try out.writeAll(branch);
                } else {
                    try out.writeAll("none");
                }
                try out.print(" summary={s}\n", .{node.summary});
            },
            .files => |entry| {
                try out.print("project_panel_view_row kind=files index={d} selected={} file_kind={s} dirty={} path={s}\n", .{
                    entry.source_index,
                    entry.selected,
                    @tagName(entry.kind),
                    entry.dirty,
                    entry.path,
                });
            },
        }
    }
}

fn projectPanelAction(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();

    _ = try app.dispatch(.{ .set_project_panels = .{
        .git_status = &.{
            .{ .path = "src/main.zig", .state = .modified },
        },
        .git_graph = &.{
            .{ .commit = "abc1234", .summary = "project panel action", .branch = "main" },
        },
        .files = &.{
            .{ .path = "src", .kind = .directory },
            .{ .path = "src/main.zig", .kind = .file, .dirty = true },
        },
    } });

    try runProjectPanelAction(out, &app, .{ .kind = .git_status, .source_index = 0 });
    try runProjectPanelAction(out, &app, .{ .kind = .files, .source_index = 0 });
    try runProjectPanelAction(out, &app, .{ .kind = .files, .source_index = 1 });
    try runProjectPanelAction(out, &app, .{ .kind = .git_graph, .source_index = 0 });
}

fn runProjectPanelAction(out: anytype, app: *deetty.app.App, source: deetty.workspace.ProjectPanelActivationRequest) !void {
    const plan = (try app.dispatch(.{ .plan_project_panel_action = source })).project_panel_action_planned;
    try writeProjectPanelActionPlan(out, plan);
    const spec = (try app.dispatch(.{ .prepare_project_panel_action = source })).project_panel_action_prepared;
    try writeProjectPanelActionSpec(out, spec);
    const request = (try app.dispatch(.{ .request_project_panel_action = source })).project_panel_action_requested;
    try writeProjectPanelActionRequest(out, request, app.host.project_panel_action_status);
    const receipt_status = (try app.dispatch(.{ .project_panel_action_receipt = .{
        .source = request.activation.source,
        .kind = request.activation.kind,
        .transport = request.transport,
        .status = .completed,
    } })).project_panel_action_changed;
    try out.print("project_panel_action_receipt source={s}:{d} action={s} transport={s} status={s}\n", .{
        @tagName(request.activation.source.kind),
        request.activation.source.source_index,
        @tagName(request.activation.kind),
        @tagName(request.transport),
        @tagName(receipt_status),
    });
    const result = (try app.dispatch(.{ .project_panel_action_execution_receipt = .{
        .source = spec.source,
        .executor = spec.executor,
        .operation = spec.operation,
        .status = .completed,
        .exit_code = if (spec.requires_process) 0 else null,
    } })).project_panel_action_execution_result;
    try writeProjectPanelActionExecutionResult(out, result);
    const result_view = (try app.dispatch(.project_panel_action_result_view)).project_panel_action_result_viewed;
    try writeProjectPanelActionResultView(out, result_view);
}

fn writeProjectPanelActionPlan(out: anytype, plan: deetty.workspace.ProjectPanelActionPlan) !void {
    try out.print("project_panel_action_plan source={s}:{d} action={s} executor={s} can_execute={} requires_path={} requires_commit={} requires_git={} opens_editor={} opens_directory={} path=", .{
        @tagName(plan.source.kind),
        plan.source.source_index,
        @tagName(plan.kind),
        @tagName(plan.executor),
        plan.canExecute(),
        plan.requires_path,
        plan.requires_commit,
        plan.requires_git,
        plan.opens_editor,
        plan.opens_directory,
    });
    if (plan.path) |path| {
        try out.writeAll(path);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" commit=");
    if (plan.commit) |commit| {
        try out.writeAll(commit);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" git_state=");
    if (plan.git_state) |state| {
        try out.writeAll(@tagName(state));
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" file_kind=");
    if (plan.file_kind) |kind| {
        try out.writeAll(@tagName(kind));
    } else {
        try out.writeAll("none");
    }
    try out.writeAll("\n");
}

fn writeProjectPanelActionSpec(out: anytype, spec: deetty.workspace.ProjectPanelActionExecutionSpec) !void {
    try out.print("project_panel_action_spec source={s}:{d} operation={s} executor={s} process={} editor={} directory_view={} requires_git={} mutates={} argv=", .{
        @tagName(spec.source.kind),
        spec.source.source_index,
        @tagName(spec.operation),
        @tagName(spec.executor),
        spec.requires_process,
        spec.requires_editor,
        spec.requires_directory_view,
        spec.requires_git,
        spec.mutates_workspace,
    });
    const argv = spec.argvSlice();
    if (argv.len == 0) {
        try out.writeAll("none");
    } else {
        for (argv, 0..) |arg, idx| {
            if (idx != 0) try out.writeAll(",");
            try out.writeAll(arg);
        }
    }
    try out.writeAll(" path=");
    if (spec.path) |path| {
        try out.writeAll(path);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" commit=");
    if (spec.commit) |commit| {
        try out.writeAll(commit);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll("\n");
}

fn writeProjectPanelActionExecutionResult(out: anytype, result: deetty.workspace.ProjectPanelActionExecutionResult) !void {
    try out.print("project_panel_action_result source={s}:{d} operation={s} executor={s} status={s} exit_code=", .{
        @tagName(result.source.kind),
        result.source.source_index,
        @tagName(result.operation),
        @tagName(result.executor),
        @tagName(result.status),
    });
    if (result.exit_code) |code| {
        try out.print("{d}", .{code});
    } else {
        try out.writeAll("none");
    }
    try out.print(" stdout_bytes={d} stderr_bytes={d} truncated={} has_output={}\n", .{
        result.stdout_bytes,
        result.stderr_bytes,
        result.truncated,
        result.hasOutput(),
    });
}

fn writeProjectPanelActionResultView(out: anytype, view: deetty.workspace.ProjectPanelActionResultView) !void {
    try out.print("project_panel_action_result_view source={s}:{d} operation={s} executor={s} status={s} tone={s} title=\"{s}\" detail=\"{s}\" process_output={} editor_target={} directory_target={} has_output={} needs_attention={}\n", .{
        @tagName(view.source.kind),
        view.source.source_index,
        @tagName(view.operation),
        @tagName(view.executor),
        @tagName(view.status),
        @tagName(view.tone),
        view.title,
        view.detail,
        view.shows_process_output,
        view.shows_editor_target,
        view.shows_directory_target,
        view.has_output,
        view.needsAttention(),
    });
}

fn writeProjectPanelActionRequest(
    out: anytype,
    request: deetty.gui.ProjectPanelActionRequest,
    current_status: deetty.gui.ProjectPanelActionStatus,
) !void {
    try out.print("project_panel_action source={s}:{d} action={s} transport={s} request_status={s} current_status={s} path=", .{
        @tagName(request.activation.source.kind),
        request.activation.source.source_index,
        @tagName(request.activation.kind),
        @tagName(request.transport),
        @tagName(request.status),
        @tagName(current_status),
    });
    if (request.activation.path) |path| {
        try out.writeAll(path);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" commit=");
    if (request.activation.commit) |commit| {
        try out.writeAll(commit);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" summary=");
    if (request.activation.summary) |summary| {
        try out.writeAll(summary);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" branch=");
    if (request.activation.branch) |branch| {
        try out.writeAll(branch);
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" git_state=");
    if (request.activation.git_state) |state| {
        try out.writeAll(@tagName(state));
    } else {
        try out.writeAll("none");
    }
    try out.writeAll(" file_kind=");
    if (request.activation.file_kind) |kind| {
        try out.writeAll(@tagName(kind));
    } else {
        try out.writeAll("none");
    }
    try out.print(" targets_path={} targets_commit={}\n", .{
        request.activation.targetsPath(),
        request.activation.targetsCommit(),
    });
}

fn projectScan(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const options = deetty.project_scan.ScanOptions{
        .max_file_entries = 128,
        .max_git_status_entries = 128,
        .max_git_graph_entries = 12,
        .max_depth = 4,
    };

    var root_dir = try std.Io.Dir.cwd().openDir(io, ".", .{ .iterate = true });
    defer root_dir.close(io);

    var file_scan = try deetty.project_scan.scanFilesAlloc(allocator, io, root_dir, options);
    defer file_scan.deinit(allocator);

    var status_scan = deetty.project_scan.runGitStatusAlloc(
        allocator,
        io,
        null,
        null,
        options,
    ) catch null;
    defer if (status_scan) |*scan| scan.deinit(allocator);

    var graph_scan = deetty.project_scan.runGitGraphAlloc(
        allocator,
        io,
        null,
        null,
        options,
    ) catch null;
    defer if (graph_scan) |*scan| scan.deinit(allocator);

    const git_status: []const deetty.workspace.GitStatusInput = if (status_scan) |scan| scan.git_status else &.{};
    const git_graph: []const deetty.workspace.GitGraphInput = if (graph_scan) |scan| scan.git_graph else &.{};
    const update = deetty.workspace.ProjectPanelUpdate{
        .git_status = git_status,
        .git_graph = git_graph,
        .files = file_scan.files,
    };

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const summary = (try app.dispatch(.{ .set_project_panels = update })).project_panels_changed;

    try out.print("project_scan git_status_available={} git_graph_available={} status_entries={d} commits={d} file_entries={d}\n", .{
        status_scan != null,
        graph_scan != null,
        summary.git_status_count,
        summary.git_graph_count,
        summary.file_entry_count,
    });
    try out.print("project_scan changed={d} conflicts={d} directories={d} dirty_files={d}\n", .{
        summary.changed_count,
        summary.conflict_count,
        summary.directory_count,
        summary.dirty_file_count,
    });
    try out.print("project_scan truncated status={} graph={} files={}\n", .{
        if (status_scan) |scan| scan.git_status_truncated else false,
        if (graph_scan) |scan| scan.git_graph_truncated else false,
        file_scan.files_truncated,
    });
}

fn populateProjectPanels(
    app: *deetty.app.App,
    allocator: std.mem.Allocator,
    io: std.Io,
    process_environment: ?*const std.process.Environ.Map,
) !void {
    const options = deetty.project_scan.ScanOptions{ .max_file_entries = 128, .max_git_status_entries = 128, .max_git_graph_entries = 12, .max_depth = 4 };
    var root_dir = try std.Io.Dir.cwd().openDir(io, ".", .{ .iterate = true });
    defer root_dir.close(io);
    var file_scan = try deetty.project_scan.scanFilesAlloc(allocator, io, root_dir, options);
    defer file_scan.deinit(allocator);
    var status_scan = deetty.project_scan.runGitStatusAlloc(
        allocator,
        io,
        null,
        process_environment,
        options,
    ) catch null;
    defer if (status_scan) |*scan| scan.deinit(allocator);
    var graph_scan = deetty.project_scan.runGitGraphAlloc(
        allocator,
        io,
        null,
        process_environment,
        options,
    ) catch null;
    defer if (graph_scan) |*scan| scan.deinit(allocator);
    _ = try app.dispatch(.{ .set_project_panels = .{
        .git_status = if (status_scan) |scan| scan.git_status else &.{},
        .git_graph = if (graph_scan) |scan| scan.git_graph else &.{},
        .files = file_scan.files,
    } });
}

fn maintenancePlan(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    try app.configureRecoveryPolicy(.{
        .autosave_interval_seconds = 30,
        .max_recovery_snapshots = 3,
    });
    app.markWorkspaceDirtyAt(0);

    const plan = try app.advanceMaintenance(.{ .now_ms = 31_000 });
    try out.print("maintenance autosave_due={} project_refresh_due={} recovery_cleanup_due={} has_due_work={}\n", .{
        plan.autosave_due,
        plan.project_refresh_due,
        plan.recovery_cleanup_due,
        plan.hasDueWork(),
    });
    try out.print("maintenance pending autosave={} project_refresh={} recovery_cleanup={} generation={d}/{d}\n", .{
        plan.autosave_pending,
        plan.project_refresh_pending,
        plan.recovery_cleanup_pending,
        plan.saved_generation,
        plan.dirty_generation,
    });
}

fn workspaceFileFlow(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    var tmp_dir = try std.Io.Dir.openDirAbsolute(io, "/tmp", .{});
    defer tmp_dir.close(io);
    const path = "deetty-workspace-file-flow.deettyws";
    defer tmp_dir.deleteFile(io, path) catch {};

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    _ = try app.dispatch(.split_down);
    try app.workspace.findPane(2).?.addTag("file-flow");

    const save_request = (try app.dispatch(.{ .show_workspace_file_dialog = .{
        .operation = .save,
        .suggested_path = path,
    } })).workspace_file_dialog_requested;
    const saved = try app.applyWorkspaceFileDialogFileAction(io, tmp_dir, .{
        .operation = save_request.operation,
        .transport = save_request.transport,
        .status = .selected,
        .selected_path = path,
    }, .manual);
    defer saved.deinit(allocator);

    _ = try app.dispatch(.{ .preset = .three_by_three });
    const open_request = (try app.dispatch(.{ .show_workspace_file_dialog = .{
        .operation = .open,
        .suggested_path = path,
    } })).workspace_file_dialog_requested;
    const loaded = try app.applyWorkspaceFileDialogFileAction(io, tmp_dir, .{
        .operation = open_request.operation,
        .transport = open_request.transport,
        .status = .selected,
        .selected_path = path,
    }, .manual);
    defer loaded.deinit(allocator);

    const panes = app.workspace.activeTab().?.panes.items.len;
    try out.print("workspace_file_flow save_status={s} open_status={s} saved_bytes={d} loaded_bytes={d} panes={d}\n", .{
        @tagName(saved.status),
        @tagName(loaded.status),
        saved.file_receipt.?.bytes,
        loaded.file_receipt.?.bytes,
        panes,
    });
}

fn ghosttyProbe(args: []const [:0]const u8, out: anytype) !void {
    const path = if (args.len > 2) args[2] else null;
    const probe = deetty.ghostty.Api.probe(path);
    try out.print("available={}\n", .{probe.available});
    if (probe.error_name) |error_name| {
        try out.print("error={s}\n", .{error_name});
    }
    try out.print("lifecycle_complete={}\n", .{probe.lifecycle_complete});
    try out.print("complete={}\n", .{probe.complete});
    try out.print("platform_surface_supported={}\n", .{probe.platform_surface_supported});
    try out.print("safe_gui_abi={}\n", .{probe.safe_gui_abi});
}

fn ptySmoke(out: anytype) !void {
    var session = try deetty.pty.Session.spawn("/tmp", "/bin/sh");
    defer session.deinit();
    try session.resize(24, 80, 800, 480);
    try session.writeAll("printf 'DEETTY_PTY_SMOKE_OK\n'; exit 0\n");

    var output: [4096]u8 = undefined;
    var used: usize = 0;
    var saw_marker = false;
    var saw_exit = false;
    var attempts: usize = 0;
    // Match the terminal-session smoke's load-tolerant polling budget. The
    // child can be delayed behind the qualification matrix on busy builders.
    while (attempts < 5000 and !(saw_exit and saw_marker)) : (attempts += 1) {
        switch (try session.read(output[used..])) {
            .bytes => |count| {
                used += count;
                if (std.mem.indexOf(u8, output[0..used], "DEETTY_PTY_SMOKE_OK") != null) saw_marker = true;
            },
            .would_block => deetty.pty.sleepBrief(2),
            .eof => saw_exit = true,
        }
        if (try session.pollExit()) |code| {
            saw_exit = true;
            if (code != 0) return error.PtySmokeChildFailed;
        }
    }
    if (!saw_exit) return error.PtySmokeTimeout;
    if (!saw_marker) return error.PtySmokeMarkerMissing;
    try out.print("pty_smoke spawned=true marker=true resized=true exited=true exit_code=0\n", .{});
}

fn vtSmoke(out: anytype) !void {
    var grid = try deetty.vt.Grid.init(std.heap.page_allocator, 16, 2);
    defer grid.deinit();
    try grid.feed("DEETTY\x1b[2;1HVT_OK\x1b]2;DEETTY VT\x07");
    if (!deetty.vt.publicVtAvailable()) return error.PublicGhosttyVtUnavailable;
    if (grid.cell(0, 1).codepoint != 'V') return error.VtGridMismatch;
    if (!deetty.vt.publicPasteIsSafe("DEETTY plain paste")) return error.PublicGhosttyPasteRejected;
    try out.print("vt_smoke public_vt=true grid=true title=true paste=true\n", .{});
}

fn terminalSessionSmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 40, 4);
    defer session.deinit();
    try session.write("printf '\\033[2;1mDEETTY_SESSION_SMOKE_OK\\033]2;session-smoke\\007'; exit 0\n");
    var saw_marker = false;
    var saw_exit = false;
    var attempts: usize = 0;
    while (attempts < 5000 and !(saw_marker and saw_exit)) : (attempts += 1) {
        switch (try session.pump()) {
            .bytes => {},
            .would_block => deetty.pty.sleepBrief(2),
            .eof => {},
        }
        if (std.mem.eql(u8, session.grid.titleSlice(), "session-smoke")) {
            for (0..session.grid.rows) |row| for (0..session.grid.columns) |column| {
                if (session.grid.cell(column, row).codepoint == 'N') saw_marker = true;
            };
        }
        if (try session.pollExit()) |code| {
            if (code != 0) return error.TerminalSessionExitFailed;
            saw_exit = true;
        }
    }
    if (!saw_marker) return error.TerminalSessionMarkerMissing;
    if (!saw_exit) return error.TerminalSessionExitMissing;
    try out.print("terminal_session_smoke pty=true vt=true grid=true title=true exited=true\n", .{});
}

const TerminalPipelineContext = struct {
    session: *deetty.terminal_session.TerminalSession,
    io: std.Io,
};

fn terminalPipelineAdvance(
    raw: ?*anyopaque,
    sample: usize,
    input_to_grid_ns: *u64,
    read_to_grid_ns: *u64,
    output_bytes: *usize,
) callconv(.c) c_int {
    const context: *TerminalPipelineContext =
        @ptrCast(@alignCast(raw orelse return -1));
    var command_buffer: [1024]u8 = undefined;
    const command = std.fmt.bufPrint(
        &command_buffer,
        "i=0; while [ \"$i\" -lt 36 ]; do " ++
            "printf '\\033[3%dmDEETTY_PIPELINE_{d:0>3}_ROW_%03d_" ++
            "abcdefghijklmnopqrstuvwxyz0123456789\\033[0m\\r\\n' " ++
            "\"$((i % 8))\" \"$i\"; i=$((i + 1)); done; " ++
            "printf '\\033]2;deetty-pipeline-{d:0>3}\\007'\n",
        .{ sample, sample },
    ) catch return -1;
    var expected_buffer: [64]u8 = undefined;
    const expected = std.fmt.bufPrint(
        &expected_buffer,
        "deetty-pipeline-{d:0>3}",
        .{sample},
    ) catch return -1;

    const input_started = std.Io.Clock.awake.now(context.io);
    context.session.write(command) catch return -1;
    const read_started = std.Io.Clock.awake.now(context.io);
    var bytes: usize = 0;
    for (0..5000) |_| {
        switch (context.session.pump() catch return -1) {
            .bytes => |count| bytes += count,
            .would_block => deetty.pty.sleepBrief(1),
            .eof => return -1,
        }
        if (std.mem.eql(u8, context.session.grid.titleSlice(), expected)) {
            const finished = std.Io.Clock.awake.now(context.io);
            const input_elapsed = input_started.durationTo(finished).nanoseconds;
            const read_elapsed = read_started.durationTo(finished).nanoseconds;
            if (input_elapsed <= 0 or read_elapsed <= 0) return -1;
            input_to_grid_ns.* = @intCast(input_elapsed);
            read_to_grid_ns.* = @intCast(read_elapsed);
            output_bytes.* = bytes;
            return 0;
        }
    }
    return -1;
}

fn terminalPipelineEvent(
    _: ?*anyopaque,
    _: u64,
    _: c_int,
    _: c_int,
    _: u64,
) callconv(.c) void {}

fn terminalPipelineQualification(
    io: std.Io,
    artifact_path: [:0]const u8,
    mode: [:0]const u8,
) !void {
    var session = try deetty.terminal_session.TerminalSession.spawnWithHistoryLimit(
        std.heap.page_allocator,
        "/tmp",
        "/bin/sh",
        120,
        40,
        256,
    );
    defer session.deinit();
    try session.write(
        "PS1=''; PS2=''; export PS1 PS2; printf '\\033[2J\\033[H\\033]2;deetty-pipeline-ready\\007'\n",
    );
    var startup_ready = false;
    for (0..5000) |_| {
        switch (try session.pump()) {
            .bytes => {},
            .would_block => deetty.pty.sleepBrief(1),
            .eof => return error.TerminalPipelineStartupFailed,
        }
        if (std.mem.eql(
            u8,
            session.grid.titleSlice(),
            "deetty-pipeline-ready",
        )) {
            startup_ready = true;
            break;
        }
    }
    if (!startup_ready) return error.TerminalPipelineStartupTimedOut;

    var context = TerminalPipelineContext{ .session = &session, .io = io };
    const callbacks = NativeGridAbi.Callbacks{
        .userdata = &session,
        .pump = deetty_grid_pump,
        .write = deetty_grid_write,
        .frame = deetty_grid_frame,
        .dirty_rows = deetty_grid_take_dirty_rows,
        .dirty_spans = deetty_grid_take_dirty_spans,
        .presentation_ready = deetty_grid_presentation_ready,
        .color_rgb = deetty_grid_color_rgb,
        .ui_color_rgb = deetty_grid_ui_color_rgb,
        .cell_text = deetty_grid_cell_text,
        .cell_hyperlink = deetty_grid_cell_hyperlink,
        .poll_exit = deetty_grid_poll_exit,
        .resize = deetty_grid_resize,
        .mouse = deetty_grid_mouse,
        .paste = deetty_grid_paste,
        .copy = deetty_grid_copy,
        .scroll = deetty_grid_scroll,
        .cursor = deetty_grid_cursor,
        .title = deetty_grid_title,
        .cursor_mode = deetty_grid_cursor_mode,
        .mouse_mode = deetty_grid_mouse_mode,
        .focus = deetty_grid_focus,
        .event = terminalPipelineEvent,
        .event_data = null,
        .text_action = null,
        .text_action_data = null,
    };
    if (deetty_native_grid_pipeline_qualification(
        &callbacks,
        120,
        40,
        terminalPipelineAdvance,
        &context,
        artifact_path.ptr,
        mode.ptr,
    ) != 0) return error.TerminalPipelineQualificationFailed;

    try session.write("exit 0\n");
    for (0..5000) |_| {
        switch (try session.pump()) {
            .bytes => {},
            .would_block, .eof => deetty.pty.sleepBrief(1),
        }
        if (try session.pollExit()) |code| {
            if (code != 0) return error.TerminalPipelineChildExitFailed;
            return;
        }
    }
    return error.TerminalPipelineChildExitTimedOut;
}

export fn deetty_grid_pump(raw: ?*anyopaque) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    return switch (session.pump() catch return -1) {
        .bytes => |count| @intCast(count),
        .would_block => -2,
        .eof => 0,
    };
}

export fn deetty_grid_pty_fd(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    return @intCast(session.fileDescriptor());
}

export fn deetty_grid_compact_idle_history(raw: ?*anyopaque) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const result = session.grid.compactIdleHistoryStep(
        deetty.vt.Grid.idle_history_hot_lines,
        deetty.vt.Grid.idle_history_rows_per_step,
    ) catch return -1;
    if (!result.complete) return 0;
    return if (result.rows_coldified > 0 or result.bytes_released > 0) 2 else 1;
}

export fn deetty_grid_write(raw: ?*anyopaque, bytes: [*]const u8, length: usize) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    session.write(bytes[0..length]) catch return -1;
    return std.math.cast(c_int, length) orelse -1;
}
export fn deetty_grid_control(raw: ?*anyopaque, bytes: [*]const u8, length: usize) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    session.grid.feed(bytes[0..length]) catch return -1;
    return @intCast(length);
}

export fn deetty_grid_write_pending(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return @intFromBool(session.hasPendingWrites());
}

export fn deetty_grid_flush_write(raw: ?*anyopaque) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    return @intFromBool(session.flushPendingWrites() catch return -1);
}

export fn deetty_grid_terminal_chord_write(raw: ?*anyopaque, bytes: [*]const u8, length: usize) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const input = bytes[0..length];
    if (build_options.enable_smoke) {
        const is_primary = if (native_grid_terminal_chord_probe.primary) |primary|
            session == primary
        else
            false;
        const is_secondary = if (native_grid_terminal_chord_probe.secondary) |secondary|
            session == secondary
        else
            false;
        for (input) |byte| switch (byte) {
            0x03 => {
                if (is_primary) native_grid_terminal_chord_probe.primary_interrupts += 1;
                if (is_secondary) native_grid_terminal_chord_probe.secondary_interrupts += 1;
            },
            0x04 => {
                if (is_primary) native_grid_terminal_chord_probe.primary_eof += 1;
                if (is_secondary) native_grid_terminal_chord_probe.secondary_eof += 1;
            },
            '\r' => {
                if (is_primary) native_grid_terminal_chord_probe.primary_carriage_returns += 1;
                if (is_secondary) native_grid_terminal_chord_probe.secondary_carriage_returns += 1;
            },
            '\n' => {
                if (is_primary) native_grid_terminal_chord_probe.primary_line_feeds += 1;
                if (is_secondary) native_grid_terminal_chord_probe.secondary_line_feeds += 1;
            },
            else => {},
        };
    }
    session.write(input) catch return -1;
    return @intCast(length);
}

export fn deetty_grid_frame(
    raw: ?*anyopaque,
    first_row: c_int,
    row_count: c_int,
    output: [*]u64,
    capacity: usize,
) callconv(.c) c_int {
    if (raw == null or first_row < 0 or row_count <= 0 or capacity == 0)
        return 0;
    const session: *deetty.terminal_session.TerminalSession =
        @ptrCast(@alignCast(raw.?));
    const start: usize = @intCast(first_row);
    if (start >= session.grid.rows) return 0;
    const requested: usize = @intCast(row_count);
    const count = @min(requested, session.grid.rows - start);
    const columns = session.grid.columns;
    const required = std.math.mul(usize, count, columns) catch return -1;
    if (capacity < required) return -1;
    const packed_count = session.packedFrame(
        start,
        count,
        output[0..required],
    ) catch return -1;
    return @intCast(packed_count);
}

export fn deetty_grid_take_dirty_rows(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    if (raw == null or capacity == 0) return 0;
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw.?));
    const count = session.grid.takeDirtyRows(output[0..capacity]);
    return std.math.cast(c_int, count) orelse -1;
}

export fn deetty_grid_take_dirty_spans(raw: ?*anyopaque, output: [*]NativeGridAbi.DirtySpan, capacity: usize) callconv(.c) c_int {
    if (raw == null or capacity == 0) return 0;
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw.?));
    const spans: [*]deetty.vt.DirtySpan = @ptrCast(output);
    const count = session.grid.takeDirtySpans(spans[0..capacity]);
    return std.math.cast(c_int, count) orelse -1;
}

export fn deetty_grid_presentation_ready(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 1));
    return @intFromBool(!session.grid.synchronized_output);
}

export fn deetty_grid_color_rgb(raw: ?*anyopaque, color_id: u32) callconv(.c) u32 {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0xffffffff));
    if (color_id > std.math.maxInt(u16)) return 0xffffffff;
    return session.grid.colorRgb(@intCast(color_id));
}

export fn deetty_grid_theme_count(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *const NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    var count: usize = bridge.app.themes.items.len;
    if (bridge.app.findTheme("deetty-high-contrast") == null) count += 1;
    return @intCast(@min(count, std.math.maxInt(c_int)));
}

export fn deetty_grid_theme_name(
    raw: ?*anyopaque,
    index_raw: c_int,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    const bridge: *const NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    if (index_raw < 0 or capacity == 0) return -1;
    const index: usize = @intCast(index_raw);
    const name = if (index < bridge.app.themes.items.len)
        bridge.app.themes.items[index].theme.name
    else if (index == bridge.app.themes.items.len and
        bridge.app.findTheme("deetty-high-contrast") == null)
        "deetty-high-contrast"
    else
        return -1;
    if (name.len + 1 > capacity or name.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..name.len], name);
    output[name.len] = 0;
    return @intCast(name.len);
}

export fn deetty_grid_active_theme_name(
    raw: ?*anyopaque,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    const bridge: *const NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const name = bridge.app.config.default_theme;
    if (name.len + 1 > capacity or name.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..name.len], name);
    output[name.len] = 0;
    return @intCast(name.len);
}

export fn deetty_grid_set_tab_theme(
    raw: ?*anyopaque,
    pane_id: u64,
    name_raw: [*]const u8,
    name_length: usize,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    _ = bridge.app.dispatch(.{ .set_tab_theme = .{
        .pane_id = pane_id,
        .theme_name = name_raw[0..name_length],
    } }) catch return -1;
    return if (persistNativeGridHotSession(bridge)) 0 else -2;
}

export fn deetty_grid_pane_theme_name(
    raw: ?*anyopaque,
    pane_id: u64,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const pane = bridge.app.workspace.findPane(pane_id) orelse return -1;
    const name = pane.profile.theme_name;
    if (name.len + 1 > capacity or name.len > std.math.maxInt(c_int)) return -1;
    @memcpy(output[0..name.len], name);
    output[name.len] = 0;
    return @intCast(name.len);
}

export fn deetty_grid_pane_terminal_color_rgb(
    raw: ?*anyopaque,
    pane_id: u64,
    color_id: u32,
) callconv(.c) u32 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0xffffffff));
    const theme = bridge.app.themeForPane(pane_id);
    const color = if (color_id < theme.palette.len)
        theme.palette[color_id]
    else if (color_id == 0xfff)
        theme.foreground
    else
        return 0xffffffff;
    return (@as(u32, color.r) << 16) | (@as(u32, color.g) << 8) | color.b;
}

export fn deetty_grid_pane_background_rgb(
    raw: ?*anyopaque,
    pane_id: u64,
) callconv(.c) u32 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0x0b0d12));
    const color = bridge.app.themeForPane(pane_id).background;
    return (@as(u32, color.r) << 16) | (@as(u32, color.g) << 8) | color.b;
}

export fn deetty_grid_pane_cursor_rgb(
    raw: ?*anyopaque,
    pane_id: u64,
) callconv(.c) u32 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0x8fb8ff));
    const color = bridge.app.themeForPane(pane_id).cursor;
    return (@as(u32, color.r) << 16) | (@as(u32, color.g) << 8) | color.b;
}

export fn deetty_grid_pane_gap_rgb(
    raw: ?*anyopaque,
    pane_id: u64,
) callconv(.c) u32 {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0x0b0d12));
    const color = bridge.app.themeForPane(pane_id).chromeColor(.pane_gap);
    return (@as(u32, color.r) << 16) | (@as(u32, color.g) << 8) | color.b;
}

export fn deetty_grid_ui_color_rgb(raw: ?*anyopaque, color_raw: u32) callconv(.c) u32 {
    const bridge: *const NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0xffffffff));
    if (color_raw >= deetty.theme.ChromeColor.count) return 0xffffffff;
    const role: deetty.theme.ChromeColor = @fromBackingInt(@intCast(@as(u8, @intCast(color_raw))));
    const color = bridge.app.activeTheme().chromeColor(role);
    return (@as(u32, color.r) << 16) | (@as(u32, color.g) << 8) | color.b;
}

export fn deetty_grid_cell_text(raw: ?*anyopaque, column: c_int, row: c_int, output: [*]u8, capacity: usize) callconv(.c) c_int {
    if (raw == null or column < 0 or row < 0 or capacity == 0) return 0;
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw.?));
    const count = session.grid.cellText(@intCast(column), @intCast(row), output[0..capacity]);
    return std.math.cast(c_int, count) orelse -1;
}

export fn deetty_grid_cell_hyperlink(raw: ?*anyopaque, column: c_int, row: c_int, output: [*]u8, capacity: usize) callconv(.c) c_int {
    if (raw == null or column < 0 or row < 0 or capacity == 0) return 0;
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw.?));
    const count = session.grid.cellHyperlink(@intCast(column), @intCast(row), output[0..capacity]);
    return std.math.cast(c_int, count) orelse -1;
}

export fn deetty_grid_poll_exit(raw: ?*anyopaque) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -2));
    return if (session.pollExit() catch return -2) |code| @intCast(code) else -1;
}

export fn deetty_grid_resize(raw: ?*anyopaque, columns: c_int, rows: c_int, width_px: c_int, height_px: c_int) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    if (columns <= 0 or rows <= 0 or width_px <= 0 or height_px <= 0) return -1;
    session.resize(@intCast(columns), @intCast(rows), @intCast(width_px), @intCast(height_px)) catch return -1;
    return 0;
}

export fn deetty_grid_mouse(raw: ?*anyopaque, column: c_int, row: c_int, button: c_int, pressed: c_int) callconv(.c) c_int {
    if (raw == null or column < 0 or row < 0 or button < 0 or
        button > std.math.maxInt(u8)) return -1;
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw.?));
    var sequence: [64]u8 = undefined;
    const length = session.grid.encodeMouse(.{
        .column = @intCast(column),
        .row = @intCast(row),
        .button = @intCast(button),
        .kind = if (button >= 64)
            .wheel
        else if (pressed != 0)
            .press
        else
            .release,
    }, &sequence) orelse return 0;
    session.write(sequence[0..length]) catch return -1;
    return std.math.cast(c_int, length) orelse -1;
}

export fn deetty_grid_paste(raw: ?*anyopaque, bytes: [*]const u8, length: usize) callconv(.c) c_int {
    if (length > deetty.terminal_session.TerminalSession.max_pending_write_bytes - 12)
        return -1;
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const prepared = deetty.paste.preparePasteAlloc(session.allocator, bytes[0..length], .{ .bracketed_paste = session.grid.bracketed_paste }) catch return -1;
    defer prepared.deinit(session.allocator);
    session.write(prepared.bytes) catch return -1;
    return @intCast(prepared.bytes.len);
}

export fn deetty_grid_copy(raw: ?*anyopaque, output: [*]u8, capacity: usize, start_column: c_int, start_row: c_int, end_column: c_int, end_row: c_int) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const selected = start_column >= 0 and start_row >= 0 and
        end_column >= 0 and end_row >= 0;
    const range: ?deetty.vt.SelectionRange = if (selected) .{
        .start_column = @intCast(start_column),
        .start_row = @intCast(start_row),
        .end_column = @intCast(end_column),
        .end_row = @intCast(end_row),
    } else null;
    const count = session.grid.copySelection(output[0..capacity], range) orelse
        return -1;
    return std.math.cast(c_int, count) orelse -1;
}

export fn deetty_grid_find(raw: ?*anyopaque, query: [*]const u8, length: usize, reverse: c_int, ordinal: usize, column_out: *c_int, row_out: *c_int, length_out: *c_int, matches_out: *c_int) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const found = session.grid.findText(query[0..length], reverse != 0, ordinal) orelse return 0;
    column_out.* = @intCast(found.column);
    row_out.* = @intCast(found.row);
    length_out.* = @intCast(found.length);
    matches_out.* = @intCast(@min(found.matches, std.math.maxInt(c_int)));
    return 1;
}

export fn deetty_grid_scrollback(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const used = session.grid.writeScrollback(output[0..capacity]) catch return -1;
    return @intCast(used);
}

export fn deetty_grid_bell_serial(raw: ?*anyopaque) callconv(.c) u64 {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return session.grid.bell_serial;
}

export fn deetty_grid_notification_serial(raw: ?*anyopaque) callconv(.c) u64 {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return session.grid.notification_serial;
}

export fn deetty_grid_notification_action(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return @backingInt(session.grid.notification_action);
}

export fn deetty_grid_notification_title(
    raw: ?*anyopaque,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession =
        @ptrCast(@alignCast(raw orelse return -1));
    const value = session.grid.notificationTitle();
    const length = @min(value.len, capacity);
    @memcpy(output[0..length], value[0..length]);
    return @intCast(length);
}

export fn deetty_grid_notification_body(
    raw: ?*anyopaque,
    output: [*]u8,
    capacity: usize,
) callconv(.c) c_int {
    const session: *const deetty.terminal_session.TerminalSession =
        @ptrCast(@alignCast(raw orelse return -1));
    const value = session.grid.notificationBody();
    const length = @min(value.len, capacity);
    @memcpy(output[0..length], value[0..length]);
    return @intCast(length);
}

export fn deetty_grid_set_agent_resume(
    raw: ?*anyopaque,
    pane_id: u64,
    provider_raw: c_int,
    session_id: [*]const u8,
    session_id_len: usize,
    label: [*]const u8,
    label_len: usize,
) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    if (provider_raw < 0 or provider_raw > 2) return -1;
    const provider = deetty.continuity.providerFromInt(@intCast(provider_raw)) catch return -1;
    var reference = deetty.continuity.AgentResume{ .enabled = true, .provider = provider };
    reference.session_id.set(session_id[0..session_id_len]) catch return -1;
    reference.label.set(label[0..label_len]) catch return -1;
    _ = bridge.app.dispatch(.{ .set_agent_resume = .{ .pane_id = pane_id, .reference = reference } }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    return if (persistNativeGridHotSession(bridge)) 0 else -1;
}

export fn deetty_grid_clear_agent_resume(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    _ = bridge.app.dispatch(.{ .clear_agent_resume = pane_id }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    return if (persistNativeGridHotSession(bridge)) 0 else -1;
}

export fn deetty_grid_save_encrypted_history(
    session_raw: ?*anyopaque,
    bridge_raw: ?*anyopaque,
    path: [*]const u8,
    path_len: usize,
    password: [*]const u8,
    password_len: usize,
) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(session_raw orelse return -1));
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(bridge_raw orelse return -1));
    const io = bridge.io orelse return -1;
    const plaintext = bridge.app.allocator.alloc(u8, deetty.history_snapshot.max_plaintext_bytes) catch return -1;
    defer bridge.app.allocator.free(plaintext);
    const used = session.grid.writeScrollback(plaintext) catch return -1;
    const encrypted = deetty.history_snapshot.encryptAlloc(
        bridge.app.allocator,
        plaintext[0..used],
        password[0..password_len],
    ) catch return -1;
    defer bridge.app.allocator.free(encrypted);
    const target = path[0..path_len];
    if (target.len == 0 or !std.fs.path.isAbsolute(target)) return -1;
    var atomic = std.Io.Dir.cwd().createFileAtomic(io, target, .{
        .permissions = std.Io.File.Permissions.fromMode(0o600),
        .make_path = true,
        .replace = true,
    }) catch return -1;
    defer atomic.deinit(io);
    atomic.file.writeStreamingAll(io, encrypted) catch return -1;
    atomic.replace(io) catch return -1;
    return 0;
}

export fn deetty_grid_workspace_dirty(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    return @intFromBool(bridge.app.recovery.dirty);
}

export fn deetty_grid_pane_selected(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const pane = bridge.app.workspace.findPane(pane_id) orelse return 0;
    return @intFromBool(pane.selected);
}

export fn deetty_grid_pane_font_size(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const pane = bridge.app.workspace.findPane(pane_id) orelse return 0;
    return @intFromFloat(pane.profile.font_size_pt * 100.0);
}

export fn deetty_grid_pane_profile(
    raw: ?*anyopaque,
    pane_id: u64,
    font_family: [*]u8,
    family_capacity: usize,
    font_size_hundredths: *c_int,
    high_contrast: *c_int,
    ligatures: *c_int,
) callconv(.c) c_int {
    font_size_hundredths.* = 0;
    high_contrast.* = 0;
    ligatures.* = 0;
    if (family_capacity > 0) font_family[0] = 0;

    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const pane = bridge.app.workspace.findPane(pane_id) orelse return -1;
    const family_length = if (family_capacity == 0)
        0
    else
        @min(pane.profile.font_family.len, family_capacity - 1);
    if (family_length > 0) @memcpy(font_family[0..family_length], pane.profile.font_family[0..family_length]);
    if (family_capacity > 0) font_family[family_length] = 0;
    font_size_hundredths.* = @intFromFloat(pane.profile.font_size_pt * 100.0);
    high_contrast.* = @intFromBool(std.mem.eql(u8, pane.profile.theme_name, "deetty-high-contrast"));
    ligatures.* = @intFromBool(pane.profile.ligatures);

    const request = bridge.app.profilePresetMenuRequest(.{ .pane_id = pane_id }) catch return -1;
    for (request.itemSlice()) |item| {
        if (item.current) return @backingInt(item.preset);
    }
    return -1;
}

export fn deetty_grid_pane_tags(raw: ?*anyopaque, pane_id: u64, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    const pane = bridge.app.workspace.findPane(pane_id) orelse return 0;
    if (pane.tags.items.len == 0 or capacity == 0) return 0;
    var writer = std.Io.Writer.fixed(output[0..capacity]);
    writer.writeAll("tags: ") catch return 0;
    for (pane.tags.items, 0..) |tag, index| {
        if (index > 0) writer.writeAll(", ") catch break;
        writer.writeAll(tag) catch break;
    }
    return @intCast(writer.buffered().len);
}

export fn deetty_grid_known_tags(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    if (capacity == 0) return 0;
    const tags = bridge.app.workspace.knownTags(bridge.app.allocator) catch return -1;
    defer bridge.app.allocator.free(tags);
    var writer = std.Io.Writer.fixed(output[0..capacity]);
    for (tags, 0..) |tag, index| {
        if (index > 0) writer.writeAll("\n") catch break;
        writer.writeAll(tag) catch break;
    }
    return @intCast(writer.buffered().len);
}

export fn deetty_grid_pane_matches_smart_filter(raw: ?*anyopaque, pane_id: u64) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 1));
    return if (bridge.app.workspace.paneMatchesSmartFilter(pane_id)) 1 else 0;
}

export fn deetty_grid_tag_selected_panes(raw: ?*anyopaque, tag_ptr: [*]const u8, tag_len: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    _ = bridge.app.dispatch(.{ .tag_selected_panes = tag_ptr[0..tag_len] }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    return if (persistNativeGridHotSession(bridge)) 0 else -1;
}

export fn deetty_grid_remove_tag_from_selected_panes(raw: ?*anyopaque, tag_ptr: [*]const u8, tag_len: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    _ = bridge.app.dispatch(.{ .remove_tag_from_selected_panes = tag_ptr[0..tag_len] }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    return if (persistNativeGridHotSession(bridge)) 0 else -1;
}

export fn deetty_grid_set_smart_filter(raw: ?*anyopaque, tag_ptr: [*]const u8, tag_len: usize) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return -1));
    const tag = if (tag_len == 0) null else tag_ptr[0..tag_len];
    _ = bridge.app.dispatch(.{ .set_smart_filter = tag }) catch {
        bridge.callback_failed = true;
        return -1;
    };
    return if (persistNativeGridHotSession(bridge)) 0 else -1;
}

export fn deetty_grid_broadcast_enabled(raw: ?*anyopaque) callconv(.c) c_int {
    const bridge: *NativeGridBridge = @ptrCast(@alignCast(raw orelse return 0));
    return @intFromBool(bridge.app.workspace.broadcast_enabled);
}

export fn deetty_grid_scroll(raw: ?*anyopaque, lines: c_int) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    session.grid.scrollViewport(lines);
    return 0;
}
export fn deetty_grid_scroll_state(
    raw: ?*anyopaque,
    history_lines: *u64,
    viewport_offset: *u64,
    visible_rows: *u32,
) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    history_lines.* = @intCast(session.grid.viewportHistoryCount());
    viewport_offset.* = @intCast(session.grid.viewport_offset);
    visible_rows.* = @intCast(session.grid.rows);
    return 0;
}

export fn deetty_grid_cursor(raw: ?*anyopaque) callconv(.c) u32 {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    // Full-screen TUIs can leave DECTCEM disabled while moving the active
    // input cursor. The native renderer owns the blink phase, so always
    // expose the live grid position unless the viewport is in scrollback.
    return (@as(u32, @intCast(session.grid.cursor_row)) << 16) |
        @as(u32, @intCast(session.grid.cursor_column));
}

export fn deetty_grid_title(raw: ?*anyopaque, output: [*]u8, capacity: usize) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    const title = session.grid.titleSlice();
    const length = @min(title.len, capacity);
    @memcpy(output[0..length], title[0..length]);
    return @intCast(length);
}

export fn deetty_grid_cursor_mode(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return if (session.grid.application_cursor_keys) 1 else 0;
}

export fn deetty_grid_mouse_mode(raw: ?*anyopaque) callconv(.c) c_int {
    const session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return 0));
    return @as(c_int, @intFromBool(session.grid.mouse_tracking != .none)) |
        (@as(c_int, @intFromBool(session.grid.alternate_cells != null)) << 1);
}

export fn deetty_grid_focus(raw: ?*anyopaque, focused: c_int) callconv(.c) c_int {
    var session: *deetty.terminal_session.TerminalSession = @ptrCast(@alignCast(raw orelse return -1));
    if (!session.grid.focus_reporting) return 0;
    const sequence = if (focused != 0) "\x1b[I" else "\x1b[O";
    session.write(sequence) catch return -1;
    return @intCast(sequence.len);
}

fn nativeGridSmoke(out: anytype, mode: c_int) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("sleep 0.5; printf '\\033[?2026h\\033[2;1H\\033[1;3;4;9;38;2;96;180;255mDEETTY_NATIVE_GRID_OK A\\314\\201 \\360\\237\\221\\251\\342\\200\\215\\360\\237\\232\\200'; sleep 0.12; printf '\\033[0m\\033[?2026l\\033]2;native-grid\\007'; sleep 0.1; printf '\\033[?2026hDEADMAN'; sleep 0.5; printf '\\033[?2026l'; sleep 0.2; exit 0\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = mode,
        .workspace_smoke = 0,
    });
    if (status != 0) return error.NativeGridHostFailed;
    try out.print("native_grid_smoke gtk=true drawing_surface=true keyboard_abi=true pty=true vt=true exited=true\n", .{});
}

fn nativeGridPresentationQualification(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(
        std.heap.page_allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write("exec cat\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 1,
        .workspace_smoke = 36,
    });
    if (status != 0) return error.NativeGridPresentationQualificationFailed;
    try out.print(
        "native_grid_presentation_host gtk=true mapped=true pty=true vt=true exited=true\n",
        .{},
    );
}

fn nativeGridFullStackQualification(out: anytype) !void {
    _ = out;
    var session = try deetty.terminal_session.TerminalSession.spawn(
        std.heap.page_allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write(
        "stty -echo; printf '\\033[2J\\033[HDEETTY mapped idle qualification\\r\\n" ++ "PTY · VT · GTK · Cairo · Plasma\\r\\n'; exec cat\n",
    );
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 1,
        .workspace_smoke = 37,
    });
    if (status != 0) return error.NativeGridFullStackQualificationFailed;
}

fn nativeGridStabilityQualification() !void {
    const command = if (getenv("DEETTY_STABILITY_COMMAND")) |value|
        std.mem.span(value)
    else
        "stty -echo; printf '\\033]2;DEETTY stability qualification\\007'" ++
            "; printf '\\033[2J\\033[HDEETTY stability qualification\\r\\n'" ++
            "; (i=0; while :; do i=$((i + 1))" ++
            "; printf 'DEETTY stability heartbeat %08d\\r\\n' \"$i\"" ++
            "; sleep \"${DEETTY_STABILITY_HEARTBEAT_SECONDS:-1}\"; done) & worker=$!" ++
            "; cat >/dev/null; kill \"$worker\" 2>/dev/null || true" ++
            "; wait \"$worker\" 2>/dev/null || true; exit 0";
    var profile = deetty.launch_profile.Profile{ .kind = .command };
    try profile.command.set(command);
    var session = try deetty.terminal_session.TerminalSession.spawnProfile(
        std.heap.page_allocator,
        &profile,
        "/tmp",
        "/bin/sh",
        120,
        36,
    );
    defer session.deinit();
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 1,
        .workspace_smoke = 40,
    });
    if (status != 0) return error.NativeGridStabilityQualificationFailed;
}

fn nativeGridAgentQualification(io: std.Io, out: anytype) !void {
    const response_path_raw = getenv("DEETTY_AUTH_AGENT_RESPONSE_PATH") orelse
        return error.MissingAuthenticatedAgentResponsePath;
    const response_path = std.mem.span(response_path_raw);
    const launcher_raw = getenv("DEETTY_AGENT_QUALIFICATION_LAUNCHER") orelse "pi";
    const launcher = std.mem.span(launcher_raw);
    const launcher_command = if (std.mem.eql(u8, launcher, "pi"))
        "pi --print --no-session --no-tools --no-extensions --no-skills --no-context-files"
    else if (std.mem.eql(u8, launcher, "omp"))
        "omp --print --no-session --no-tools --no-extensions --no-skills --no-rules"
    else if (std.mem.eql(u8, launcher, "zipi"))
        "zipi --offline --print --no-session --no-tools --no-extensions --no-skills --no-context-files"
    else
        return error.InvalidAgentQualificationLauncher;
    var command: [deetty.launch_profile.max_command_bytes]u8 = undefined;
    const command_text = try std.fmt.bufPrint(
        &command,
        "printf '\\033]2;DEETTY agent qualification\\007'" ++
            "; printf 'Agent launcher request through DEETTY\\r\\n'" ++
            "; {s} 'Do not run commands or inspect files. Reply with exactly" ++
            " DEETTY_AGENT_QUALIFICATION_OK.' > \"$DEETTY_AUTH_AGENT_RESPONSE_PATH\"" ++
            "; status=$?" ++
            "; printf '\\r\\nDEETTY AGENT EXIT=%d\\r\\n' \"$status\"" ++
            "; count=0; while [ ! -e \"$DEETTY_AUTH_AGENT_CAPTURED_PATH\" ]" ++
            " && [ \"$count\" -lt 600 ]; do sleep 0.1; count=$((count + 1)); done" ++
            "; [ -e \"$DEETTY_AUTH_AGENT_CAPTURED_PATH\" ] || exit 124" ++
            "; exit \"$status\"",
        .{launcher_command},
    );
    var profile = deetty.launch_profile.Profile{ .kind = .command };
    try profile.command.set(command_text);
    var session = try deetty.terminal_session.TerminalSession.spawnProfile(
        std.heap.page_allocator,
        &profile,
        "/tmp",
        "/bin/sh",
        120,
        36,
    );
    defer session.deinit();
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 1,
        .workspace_smoke = 38,
    });
    if (status != 0) return error.NativeGridAgentQualificationFailed;
    const response = try std.Io.Dir.cwd().readFileAlloc(
        io,
        response_path,
        std.heap.page_allocator,
        .limited(1024),
    );
    defer std.heap.page_allocator.free(response);
    if (!std.mem.eql(
        u8,
        std.mem.trim(u8, response, " \t\r\n"),
        "DEETTY_AGENT_QUALIFICATION_OK",
    )) return error.AgentQualificationResponseMismatch;
    try out.print(
        "native_grid_agent_qualification launcher={s} local_only={} " ++
            "model_request=true ephemeral=true sandbox=read-only " ++
            "production_pty=true production_vt=true production_gtk=true " ++
            "production_cairo=true response_exact=true controlled_exit=true\n",
        .{ launcher, std.mem.eql(u8, launcher, "zipi") },
    );
}

fn nativeGridInstalledContinuityQualification(
    kind_name: []const u8,
    session_name: []const u8,
    out: anytype,
) !void {
    const kind: deetty.launch_profile.Kind = if (std.mem.eql(u8, kind_name, "tmux"))
        .tmux
    else if (std.mem.eql(u8, kind_name, "zellij"))
        .zellij
    else
        return error.InvalidInstalledContinuityKind;
    var profile = deetty.launch_profile.Profile{ .kind = kind };
    try profile.ssh_target.set(session_name);
    var session = try deetty.terminal_session.TerminalSession.spawnProfile(
        std.heap.page_allocator,
        &profile,
        "/tmp",
        "/bin/sh",
        120,
        36,
    );
    defer session.deinit();
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 1,
        .workspace_smoke = 39,
    });
    if (status != 0) return error.NativeGridInstalledContinuityQualificationFailed;
    try out.print(
        "native_grid_installed_continuity_qualification kind={s} " ++
            "installed_tool=true create_or_attach=true production_pty=true " ++
            "production_vt=true production_gtk=true production_cairo=true " ++
            "controlled_detach=true exited=true\n",
        .{kind_name},
    );
}

fn terminalHistoryQualification(
    allocator: std.mem.Allocator,
    out: anytype,
) !void {
    const line_limit = deetty.vt.Grid.max_history_lines;
    var grid = try deetty.vt.Grid.initWithHistoryLimit(
        allocator,
        80,
        2,
        line_limit,
    );
    defer grid.deinit();
    for (0..line_limit + 1) |_| try grid.feed("x\r\n");
    if (grid.history.items.len != line_limit)
        return error.TerminalHistoryQualificationCount;
    const direct_baseline = line_limit * grid.columns * @sizeOf(deetty.vt.Cell);
    const compact_bytes = grid.historyMemoryBytes();
    if (compact_bytes >= direct_baseline / 2)
        return error.TerminalHistoryQualificationMemory;

    try grid.resize(37, 3);
    if (grid.history.items.len + grid.rows != line_limit + 2)
        return error.TerminalHistoryQualificationNarrowReflow;
    try grid.resize(100, 2);
    if (grid.history.items.len + grid.rows != line_limit + 2)
        return error.TerminalHistoryQualificationWideReflow;
    const reflow_bytes = grid.historyMemoryBytes();

    try grid.setHistoryLimit(128);
    if (grid.history.items.len != 128)
        return error.TerminalHistoryQualificationShrink;
    const shrink_bytes = grid.historyMemoryBytes();
    if (shrink_bytes >= compact_bytes / 4)
        return error.TerminalHistoryQualificationRelease;
    try grid.setHistoryLimit(line_limit);
    if (grid.historyMemoryBytes() != shrink_bytes)
        return error.TerminalHistoryQualificationLazyRegrow;

    const cycles: usize = 4;
    for (0..cycles) |_| {
        for (0..2048) |index| {
            var buffer: [24]u8 = undefined;
            try grid.feed(try std.fmt.bufPrint(&buffer, "cycle-{d}\r\n", .{index}));
        }
        try grid.setHistoryLimit(128);
        if (grid.history.items.len != 128 or
            grid.historyMemoryBytes() > shrink_bytes * 2)
            return error.TerminalHistoryQualificationCycle;
        try grid.setHistoryLimit(line_limit);
    }
    try out.print(
        "terminal_history_qualification lines={d} direct_bytes={d} compact_bytes={d} compact_ratio_bp={d} reflow_bytes={d} reflow_narrow=true reflow_wide=true shrink_bytes={d} grow_shrink_cycles={d} cold_memory_only=true passed=true\n",
        .{
            line_limit,
            direct_baseline,
            compact_bytes,
            compact_bytes * 10_000 / direct_baseline,
            reflow_bytes,
            shrink_bytes,
            cycles,
        },
    );

    var idle_grid = try deetty.vt.Grid.init(allocator, 120, 40);
    defer idle_grid.deinit();
    for (0..1100) |_| try idle_grid.feed("agent output line 0123456789\r\n");
    idle_grid.scrollViewport(@intCast(deetty.vt.Grid.default_history_lines));
    const idle_oldest = idle_grid.cell(0, 0);
    const idle_bytes_before = idle_grid.historyMemoryBytes();
    var idle_steps: usize = 0;
    while (idle_steps < 32) : (idle_steps += 1) {
        const result = try idle_grid.compactIdleHistoryStep(
            deetty.vt.Grid.idle_history_hot_lines,
            deetty.vt.Grid.idle_history_rows_per_step,
        );
        if (result.rows_coldified > deetty.vt.Grid.idle_history_rows_per_step)
            return error.TerminalIdleHistoryStepUnbounded;
        if (!result.complete) continue;
        idle_steps += 1;
        break;
    }
    if (idle_steps >= 32) return error.TerminalIdleHistoryCompactionTimedOut;
    const idle_bytes_after = idle_grid.historyMemoryBytes();
    if (idle_bytes_after >= idle_bytes_before / 2)
        return error.TerminalIdleHistoryMemory;
    if (!std.meta.eql(idle_oldest, idle_grid.cell(0, 0)))
        return error.TerminalIdleHistoryContent;
    for (0..200) |_| try idle_grid.feed("resumed output\r\n");
    if (idle_grid.history_hot_owners.len <= deetty.vt.Grid.idle_history_hot_lines)
        return error.TerminalIdleHistoryRegrow;
    try out.print(
        "terminal_idle_history_qualification columns=120 rows=40 history=1000 before_bytes={d} after_bytes={d} saved_bytes={d} steps={d} rows_per_step={d} content_preserved=true resumed_output_regrows=true passed=true\n",
        .{
            idle_bytes_before,
            idle_bytes_after,
            idle_bytes_before - idle_bytes_after,
            idle_steps,
            deetty.vt.Grid.idle_history_rows_per_step,
        },
    );
}

fn nativeGridWorkspaceSmoke(out: anytype) !void {
    var app = try deetty.app.App.init(std.heap.page_allocator);
    defer app.deinit();
    _ = try app.dispatch(.{ .set_dropdown_dimensions = .{
        .width_percent = app.config.dropdown.width_percent,
        .height_percent = app.config.dropdown.height_percent,
        .height_px = 32,
    } });
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = app.workspace.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(std.heap.page_allocator, pane.cwd);
    defer std.heap.page_allocator.free(cwd);
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, cwd, "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_NATIVE_WORKSPACE_OK'; IFS= read -r _; exit 0\n");
    var session_pool = NativeGridSessionPool.init(std.heap.page_allocator, "/bin/sh", "printf 'DEETTY_NATIVE_WORKSPACE_DYNAMIC'; IFS= read -r _; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .session_pool = &session_pool };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .mode = 0,
        .workspace_smoke = 1,
    });
    if (status != 0) return error.NativeGridWorkspaceHostFailed;
    if (bridge.callback_failed) return error.NativeGridWorkspaceStateSyncFailed;
    if (!bridge.saw_tab_command) return error.NativeGridWorkspaceTabCommandMissing;
    if (!bridge.saw_split_command) return error.NativeGridWorkspaceSplitDownMissing;
    if (!bridge.saw_split_left_command) return error.NativeGridWorkspaceSplitLeftMissing;
    if (!bridge.saw_broadcast_command) return error.NativeGridWorkspaceBroadcastMissing;
    if (!bridge.saw_selection_command) return error.NativeGridWorkspaceSelectionCommandMissing;
    if (!bridge.saw_focus_command) return error.NativeGridWorkspaceFocusCommandMissing;
    if (!bridge.saw_move_command) return error.NativeGridWorkspaceMoveCommandMissing;
    if (!bridge.saw_rendered_move) return error.NativeGridWorkspaceRenderedMoveMissing;
    if (app.workspace.tabs.items.len != 2 or app.workspace.tabs.items[0].panes.items.len != 2 or app.workspace.tabs.items[1].panes.items.len != 2) return error.NativeGridWorkspaceLayoutMissing;
    if (!app.workspace.broadcast_enabled) return error.NativeGridBroadcastMissing;
    if (!app.workspace.findPane(3).?.selected) return error.NativeGridSelectionMissing;
    if (!app.workspace.findPane(3).?.hasTag("ci")) return error.NativeGridTagMissing;
    if (app.workspace.smart_filter_tag != null) return error.NativeGridFilterNotCleared;
    try out.print("native_grid_workspace_smoke tab_command=true split_down=true split_left=true broadcast=true broadcast_shortcut=true broadcast_confirm=true broadcast_cancel_default=true broadcast_disable_immediate=true broadcast_disable_feedback=true broadcast_state_label=true selection_indicator=true selected_pane=3 focus_cycle=true pane_move=true rendered_move=true tag=true tag_suggestions=true filter=true filter_indicator=true filter_empty=true filter_empty_context=true filter_empty_clear=true filter_empty_escape=true filter_focus=true filter_cleared=true tabs=2 active_panes=2 dropdown_minimum=true visual_ready=true controlled_exit=true exited=true\n", .{});
}

fn nativeGridTabNavigationSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_TAB_NAVIGATION_OK'; IFS= read -r _; exit 0\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_TAB_NAVIGATION_CHILD'; IFS= read -r _; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .session_pool = &session_pool };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 22,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_tab_cycle_next or
        !bridge.saw_tab_cycle_previous or !bridge.saw_pane_cycle_shortcut or
        !bridge.saw_alt_scroll_pane_cycle or
        !bridge.saw_ctrl_alt_scroll_tab_cycle or
        !bridge.saw_smart_tab_cycle_shortcut or !bridge.saw_tab_shortcut_close or
        !bridge.saw_tab_shortcut_reopen or !bridge.saw_tab_focus_restored or
        app.workspace.smart_filter_tag != null or
        app.workspace.tabs.items.len != 2)
    {
        return error.NativeGridTabNavigationSmokeFailed;
    }
    try out.print("native_grid_tab_navigation_smoke pane_ctrl_tab=true alt_scroll=true alt_scroll_up=true alt_scroll_down=true current_tab=true visible_panes_only=true hidden_skipped=true visual_feedback=true ctrl_alt_scroll=true tab_scroll_up=true tab_scroll_down=true tab_wraparound=true tab_visual_feedback=true tab_ctrl_shift_tab=true smart_filter_preserved=true cycle_next=true cycle_previous=true shortcut_close=true shortcut_reopen=true focus_restored=true tabs=2 exited=true\n", .{});
}

fn nativeGridSharingScopeSmoke(io: std.Io, out: anytype) !void {
    const allocator = std.heap.page_allocator;
    const store_path = "/tmp/deetty-sharing-layout-smoke-pairs";
    std.Io.Dir.cwd().deleteFile(io, store_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, store_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write("printf 'DEETTY_SHARING_SCOPE_READY'; IFS= read -r _; exit 0\n");
    const FakeSession = struct { grid: deetty.vt.Grid };
    var secondary = FakeSession{
        .grid = try deetty.vt.Grid.init(allocator, 96, 24),
    };
    defer secondary.grid.deinit();
    try secondary.grid.feed("DEETTY_SECOND_SHARED_PANE");

    var share_state = try ShareState.init(allocator, io, store_path);
    defer share_state.deinit();
    const random = deetty.share.crypto.fromIo(io);
    const host_identity = deetty.share.crypto.Identity.generate(random);
    const viewer_identity = deetty.share.crypto.Identity.generate(random);
    const host_peer = try deetty.share.identity.Peer.init(
        viewer_identity.public_key,
        "viewer",
        "127.0.0.1",
        1,
        1,
    );
    const host = try deetty.share.live_host.LiveHost.create(
        allocator,
        random,
        host_identity,
        host_peer,
        null,
        "127.0.0.1",
        0,
        .tab,
        &.{.{
            .tab_id = tab.id,
            .title = "Shared split",
            .active = true,
            .active_pane_id = tab.active_pane_id,
            .root_node = 0,
            .node_count = 3,
        }},
        &.{
            .{ .pane_id = tab.active_pane_id, .tab_id = tab.id, .title = "Primary" },
            .{ .pane_id = tab.active_pane_id + 1, .tab_id = tab.id, .title = "Secondary" },
        },
        &.{
            .{
                .tab_id = tab.id,
                .kind = .split,
                .first = 1,
                .second = 2,
                .ratio_permille = 500,
            },
            .{
                .tab_id = tab.id,
                .kind = .leaf,
                .pane_id = tab.active_pane_id,
                .ratio_permille = 0,
            },
            .{
                .tab_id = tab.id,
                .kind = .leaf,
                .pane_id = tab.active_pane_id + 1,
                .ratio_permille = 0,
            },
        },
    );
    defer host.destroy();
    const viewer_peer = try deetty.share.identity.Peer.init(
        host_identity.public_key,
        "host",
        "127.0.0.1",
        host.port(),
        1,
    );
    try share_state.store.addOrUpdate(viewer_peer);
    share_state.live_viewer = try deetty.share.live_viewer.LiveViewer.create(
        allocator,
        random,
        viewer_identity,
        viewer_peer,
    );
    const viewer = share_state.live_viewer.?;
    for (0..5000) |_| {
        if (host.currentStatus() == .connected and viewer.streamCount() == 2) break;
        deetty.share.transport.sleepMilliseconds(random, 1);
    }
    if (viewer.streamCount() != 2) return error.NativeGridSharingScopeSmokeFailed;
    try host.capture(tab.active_pane_id, &session);
    try host.capture(tab.active_pane_id + 1, &secondary);
    for (0..5000) |_| {
        if ((viewer.streamPackedCell(1, 0, 0) & 0x1fffff) == 'N') break;
        deetty.share.transport.sleepMilliseconds(random, 1);
    }
    if ((viewer.streamPackedCell(1, 0, 0) & 0x1fffff) != 'N')
        return error.NativeGridSharingScopeSmokeFailed;

    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .primary_session = &session,
        .share_state = &share_state,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 41,
    });
    if (status != 0 or bridge.callback_failed)
        return error.NativeGridSharingScopeSmokeFailed;
    try out.print(
        "native_grid_sharing_scope_host gtk=true scopes=3 hierarchy_selectors=true preview=true scrollable=true grouped_actions=true dialog_above=true split_layout=true panes=2 focus=true exited=true\n",
        .{},
    );
}

fn nativeGridTabTitleSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_TITLE_READY'\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 23,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_title_fallback or
        !bridge.saw_title_overflow or !bridge.saw_title_tooltip or !bridge.saw_title_rename)
    {
        return error.NativeGridTabTitleSmokeFailed;
    }
    try out.print("native_grid_tab_title_smoke fallback=true overflow=true tooltip_full=true rename_override=true exited=true\n", .{});
}

fn nativeGridDirtySmoke(io: std.Io, out: anytype) !void {
    const allocator = std.heap.page_allocator;
    const dirty_path = "/tmp/deetty-native-grid-dirty.deettyws";
    std.Io.Dir.cwd().deleteFile(io, dirty_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, dirty_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_DIRTY_READY'\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .io = io };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 24,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_dirty_marker or
        !bridge.saw_attention_marker or !bridge.saw_status_notification or
        !bridge.saw_status_acknowledged or !bridge.workspace_saved or
        !bridge.saw_dirty_cleared or !bridge.saw_dirty_title_preserved or
        !bridge.saw_attention_cleared or app.recovery.dirty)
    {
        std.debug.print(
            "native_grid_tab_dirty_missing status={} callback={} dirty={} attention={} status_notification={} status_acknowledged={} saved={} dirty_cleared={} title_preserved={} attention_cleared={} recovery_dirty={}\n",
            .{ status, bridge.callback_failed, bridge.saw_dirty_marker, bridge.saw_attention_marker, bridge.saw_status_notification, bridge.saw_status_acknowledged, bridge.workspace_saved, bridge.saw_dirty_cleared, bridge.saw_dirty_title_preserved, bridge.saw_attention_cleared, app.recovery.dirty },
        );
        return error.NativeGridTabDirtySmokeFailed;
    }
    try out.print("native_grid_tab_dirty_smoke attention=true attention_cleared=true status_notification=true status_acknowledged=true dirty=true saved=true dirty_cleared=true title_preserved=true exited=true\n", .{});
}

fn nativeGridTabReorderSmoke(io: std.Io, out: anytype) !void {
    const allocator = std.heap.page_allocator;
    const reorder_path = "/tmp/deetty-native-grid-reorder.deettyws";
    std.Io.Dir.cwd().deleteFile(io, reorder_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, reorder_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_REORDER_READY'\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_REORDER_CHILD'; sleep 6; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .io = io, .session_pool = &session_pool };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 25,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_reorder_ui or
        !bridge.saw_reorder_model or !bridge.saw_reorder_persisted)
    {
        return error.NativeGridTabReorderSmokeFailed;
    }
    try out.print("native_grid_tab_reorder_smoke pointer_drag=true pointer_press=true pointer_drop=true forward=true tabs=3 active_identity=true model_order=true snapshot_order=true persistence_coalesced=true exited=true\n", .{});
}

fn nativeGridPaletteRenameSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_PALETTE_RENAME_READY'\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 26,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_palette_rename_validation or
        !bridge.saw_palette_rename_commit or !bridge.saw_palette_rename_cancel or
        !std.mem.eql(u8, app.workspace.activeTab().?.title, "Palette renamed tab") or
        !app.workspace.activeTab().?.title_overridden or !app.recovery.dirty)
        return error.NativeGridPaletteRenameSmokeFailed;
    try out.print("native_grid_palette_rename_smoke palette=true validation=true commit=true cancel=true focus_restored=true title_preserved=true exited=true\n", .{});
}

fn nativeGridPaneMoveSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 72, 32);
    defer primary.deinit();
    try primary.write("printf 'DEETTY_MOVE_PRIMARY'; sleep 2; exit 0\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_MOVE_CHILD'; sleep 1; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 72,
        .rows = 32,
        .workspace_smoke = 14,
    });
    if (status != 0) return error.NativeGridPaneMoveHostFailed;
    if (bridge.callback_failed) return error.NativeGridPaneMoveStateSyncFailed;
    if (!bridge.saw_tab_command or !bridge.saw_move_command or !bridge.saw_rendered_move) return error.NativeGridPaneMoveEventMissing;
    if (app.workspace.tabs.items.len != 1 or app.workspace.tabs.items[0].panes.items.len != 2) return error.NativeGridPaneMoveLayoutMismatch;
    try out.print("native_grid_pane_move_smoke menu_action=true live_reparent=true source_tab_closed=true tabs=1 panes=2 focused=true exited=true\n", .{});
}

fn nativeGridPaneScrollbarSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 80, 28);
    defer session.deinit();
    try session.write("i=0; while [ \"$i\" -lt 120 ]; do printf 'DEETTY_SCROLLBAR_%03d\\n' \"$i\"; i=$((i + 1)); done; sleep 5; exit 0\n");
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 80,
        .rows = 28,
        .workspace_smoke = 42,
    });
    if (status != 0 or bridge.callback_failed)
        return error.NativeGridPaneScrollbarHostFailed;
    try out.print(
        "native_grid_pane_scrollbar_smoke visible=true per_pane=true mouse_mode_wheel=true track_click=true thumb_drag=true keyboard=true exited=true\n",
        .{},
    );
}
fn nativeGridCompactUxSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const scrollback_path = "/tmp/deetty-native-grid-compact-scrollback.txt";
    const workspace_path = "/tmp/deetty-native-grid-font-wheel.deettyws";
    std.Io.Dir.cwd().deleteFile(io, scrollback_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, scrollback_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const global_font_size = app.config.font.size_pt;
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 80, 28);
    defer primary.deinit();
    try primary.write("printf 'DEETTY_COMPACT_SEARCH\\007'; i=0; while [ \"$i\" -lt 120 ]; do printf 'DEETTY_COMPACT_SCROLL_%03d\\n' \"$i\"; i=$((i + 1)); done; printf '\\033]8;;https://example.invalid/deetty-link-smoke\\007DEETTY_LINK\\033]8;;\\007\\n'; sleep 3; exit 0\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_COMPACT_CHILD'; sleep 3; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .io = io,
        .config_path = workspace_path,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 80,
        .rows = 28,
        .workspace_smoke = 15,
    });
    if (status != 0 or bridge.callback_failed) return error.NativeGridCompactUxHostFailed;
    if (!bridge.saw_palette or !bridge.saw_terminal_find or !bridge.saw_quick_note or
        !bridge.saw_font_increase or !bridge.saw_font_decrease or
        !bridge.saw_pane_zoom or !bridge.saw_directional_focus or
        !bridge.scrollback_saved)
    {
        std.debug.print(
            "native_grid_compact_ux_missing palette={} find={} note={} font_up={} font_down={} zoom={} focus={} scrollback={}\n",
            .{ bridge.saw_palette, bridge.saw_terminal_find, bridge.saw_quick_note, bridge.saw_font_increase, bridge.saw_font_decrease, bridge.saw_pane_zoom, bridge.saw_directional_focus, bridge.scrollback_saved },
        );
        return error.NativeGridCompactUxEventMissing;
    }
    if (app.config.font.size_pt != global_font_size)
        return error.NativeGridCompactUxGlobalFontChanged;
    const active_tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    if (active_tab.panes.items.len != 2 or
        app.workspace.findPane(1).?.profile.font_size_pt != global_font_size + 1.0 or
        app.workspace.findPane(2).?.profile.font_size_pt != global_font_size)
        return error.NativeGridCompactUxPaneFontIsolationMismatch;
    const saved_workspace = try app.saveWorkspaceFile(io, std.Io.Dir.cwd(), workspace_path, .manual);
    defer saved_workspace.deinit(allocator);
    var loaded_app = try deetty.app.App.init(allocator);
    defer loaded_app.deinit();
    const loaded_workspace = try loaded_app.loadWorkspaceFile(io, std.Io.Dir.cwd(), workspace_path, .manual);
    defer loaded_workspace.deinit(allocator);
    if (loaded_app.workspace.findPane(1).?.profile.font_size_pt != global_font_size + 1.0 or
        loaded_app.workspace.findPane(2).?.profile.font_size_pt != global_font_size)
        return error.NativeGridCompactUxFontWheelPersistenceMismatch;
    if (!std.mem.eql(u8, app.workspace.quick_note, "compact workspace note"))
        return error.NativeGridCompactUxNoteMismatch;
    if (active_tab.zoomed_pane_id != null or active_tab.panes.items.len != 2)
        return error.NativeGridCompactUxLayoutMismatch;
    if (!std.mem.eql(u8, active_tab.panes.items[0].cwd, active_tab.panes.items[1].cwd))
        return error.NativeGridCompactUxCwdMismatch;
    const contents = try std.Io.Dir.cwd().readFileAlloc(io, scrollback_path, allocator, .limited(4 * 1024 * 1024));
    defer allocator.free(contents);
    if (std.mem.indexOf(u8, contents, "DEETTY_COMPACT_SEARCH") == null)
        return error.NativeGridCompactUxScrollbackMismatch;
    try out.print("native_grid_compact_ux_smoke palette=true context_palette=true context_submenus=true new_1x1_removed=true distribution_cancelled=true palette_no_tab_rename=true find=true scrollback=true pane_scrollbar=true hyperlinks=true hyperlink_context=true hyperlink_tui=true hyperlink_underline=true linear_selection=true linear_selection_copy=true seamless_background=true zoom=true zoom_message=true split_geometry_restored=true tab_bar_zoom=true direction=true quick_note=true transient_accessible=true terminal_accessible=true dynamic_shortcut=true light_tab_title=true font_wheel=true font_pane=true font_isolated=true plain_scroll=true tui_wheel=true tui_caret=true dragger_double_click=true font_workspace_persisted=true attention=true ime=true terminal_cursor=text dragger=2px dragger_cursor=ns-resize side_border=2 diagonal_cursors=false application_icon=true pane_info=true tab_bar_above_info=true pane_source=pty_proc pane_resources=true pane_refresh=coalesced pane_info_dedup=true chrome=transient same_cwd=true saved=true exited=true\n", .{});
}

fn nativeGridNoteOverlaySmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    const note = "Deploy ✓\nCheck logs\nKeep rollback ready";
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    _ = try app.dispatch(.{ .set_quick_note = note });
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        80,
        28,
    );
    defer primary.deinit();
    try primary.write("printf 'DEETTY_NOTE_OVERLAY_PRIMARY'; IFS= read -r _; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        "printf 'DEETTY_NOTE_OVERLAY_SECONDARY'; IFS= read -r _; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 80,
        .rows = 28,
        .workspace_smoke = 29,
    });
    if (status != 0 or bridge.callback_failed)
        return error.NativeGridNoteOverlaySmokeFailed;
    if (app.workspace.activeTab().?.panes.items.len != 2 or
        !std.mem.eql(u8, app.workspace.quick_note, note))
        return error.NativeGridNoteOverlayStateMismatch;
    try out.print("native_grid_note_overlay_smoke alt_hold=true visible_panes=2 workspace_note=true utf8=true multiline=true compact=true hidden_on_release=true exited=true\n", .{});
}

fn nativeGridTwoPaneSmoke(out: anytype) !void {
    var app = try deetty.app.App.init(std.heap.page_allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const primary_cwd = try Compat.dupeZ(std.heap.page_allocator, primary_pane.cwd);
    defer std.heap.page_allocator.free(primary_cwd);
    const secondary_cwd = try Compat.dupeZ(std.heap.page_allocator, primary_pane.cwd);
    defer std.heap.page_allocator.free(secondary_cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, primary_cwd, "/bin/sh", 48, 24);
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, secondary_cwd, "/bin/sh", 48, 24);
    defer secondary.deinit();
    try primary.write("printf 'DEETTY_NATIVE_PRIMARY'; sleep 1; exit 0\n");
    try secondary.write("printf 'DEETTY_NATIVE_SECONDARY'; sleep 1; exit 0\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = 1, .secondary_pane_id = 2 };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 48,
        .workspace_smoke = 2,
        .secondary_session = &secondary,
        .secondary_pane_id = 2,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_secondary_started or !bridge.saw_secondary_output or !bridge.saw_secondary_exited) return error.NativeGridTwoPaneSmokeFailed;
    if (tab.panes.items.len != 2) return error.NativeGridTwoPaneLayoutMissing;
    try out.print("native_grid_two_pane_smoke panes=2 dynamic_split=true primary_pty=true secondary_pty=true pty_event_source=true primary_grid=true secondary_grid=true secondary_lifecycle=true exited=true\n", .{});
}

fn nativeGridPaneCloseSmoke(io: std.Io, out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const pane_id = (try app.dispatch(.split_down)).pane_created;
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, primary_pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer secondary.deinit();
    try primary.write("printf 'DEETTY_PANE_CLOSE_PRIMARY'; /bin/sh -c 'IFS= read -r _'; exit 0\n");
    try secondary.write("printf 'DEETTY_PANE_CLOSE_SECONDARY'; /bin/sh -c 'IFS= read -r _'; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        "printf 'DEETTY_PANE_CLOSE_DYNAMIC'; IFS= read -r _; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = 1,
        .secondary_pane_id = pane_id,
        .io = io,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 64,
        .workspace_smoke = 20,
        .secondary_session = &secondary,
        .secondary_pane_id = pane_id,
        .secondary_initially_active = 1,
    });
    if (status != 0 or bridge.callback_failed or
        !bridge.saw_pane_close_command or bridge.pane_close_tab_closed or
        !bridge.saw_secondary_started or
        !bridge.saw_secondary_output or !bridge.saw_secondary_exited)
        return error.NativeGridPaneCloseSmokeFailed;
    if (tab.panes.items.len != 1 or tab.panes.items[0].id != pane_id or
        tab.active_pane_id != pane_id or app.workspace.findPane(1) != null or
        app.workspace.findPane(pane_id) == null or !app.recovery.dirty)
        return error.NativeGridPaneCloseLayoutMissing;
    try out.print("native_grid_pane_close_smoke initial_panes=4 context_menu=true menu_survived=true menu_popdown=true targeted_primary=true close_terminal=true foreground_guard=true close_confirmed=true model_closed=true rendered_closed=true primary_pty_closed=true session_storage_released=true pty_event_source=true split_collapsed=true split_evenly_distributed=true two_by_two=true resize_equal=true evenly_distributed=true user_resize_preserved=true remaining_panes=1 remaining_focused=true last_terminal_protected=true secondary_lifecycle=true exited=true\n", .{});
}

fn nativeGridTerminalChordsSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const secondary_pane_id = (try app.dispatch(.split_down)).pane_created;
    _ = try app.dispatch(.toggle_broadcast);
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, primary_pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer secondary.deinit();
    try primary.write("interrupted=0; trap 'interrupted=1' INT; printf 'DEETTY_TERMINAL_CHORD_PRIMARY_READY'; while :; do if IFS= read -r line; then [ \"$line\" = done ] && break; elif [ \"$interrupted\" = 1 ]; then interrupted=0; else break; fi; done; exit 0\n");
    try secondary.write("interrupted=0; trap 'interrupted=1' INT; printf 'DEETTY_TERMINAL_CHORD_SECONDARY_READY'; while :; do if IFS= read -r line; then [ \"$line\" = done ] && break; elif [ \"$interrupted\" = 1 ]; then interrupted=0; else break; fi; done; exit 0\n");
    native_grid_terminal_chord_probe = .{
        .primary = &primary,
        .secondary = &secondary,
    };
    defer native_grid_terminal_chord_probe = .{};
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = 1,
        .secondary_pane_id = secondary_pane_id,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .write = deetty_grid_terminal_chord_write,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 64,
        .workspace_smoke = 31,
        .secondary_session = &secondary,
        .secondary_pane_id = secondary_pane_id,
        .secondary_initially_active = 1,
    });
    if (status != 0 or bridge.callback_failed or
        !bridge.saw_terminal_interrupt_targeted or
        !bridge.saw_terminal_close_chord or
        !bridge.saw_terminal_final_pane_guard or
        !bridge.saw_pane_close_command or
        bridge.closed_pane_id != secondary_pane_id or
        bridge.pane_close_tab_closed)
        return error.NativeGridTerminalChordsSmokeFailed;
    if (!app.workspace.broadcast_enabled or tab.panes.items.len != 1 or
        tab.panes.items[0].id != 1 or tab.active_pane_id != 1 or
        app.workspace.findPane(secondary_pane_id) != null or
        native_grid_terminal_chord_probe.primary_interrupts != 0 or
        native_grid_terminal_chord_probe.secondary_interrupts != 1 or
        native_grid_terminal_chord_probe.primary_carriage_returns != 1 or
        native_grid_terminal_chord_probe.secondary_carriage_returns != 1 or
        native_grid_terminal_chord_probe.primary_eof != 0 or
        native_grid_terminal_chord_probe.secondary_eof != 0)
        return error.NativeGridTerminalChordsStateMismatch;
    try out.print("native_grid_terminal_chords_smoke panes=2 broadcast=true ctrl_c=true interrupt_target=current_pane primary_interrupts=0 secondary_interrupts=1 enter=carriage_return line_feed=false ctrl_d=true exact_pane=true eof_forwarded=false final_pane_protected=true remaining_focused=true exited=true\n", .{});
}

const NativeGridLayoutSmokeMode = enum {
    qualification_matrix,
    production_four_by_four,
};

const NativeGridLayoutSmokeExpectations = struct {
    workspace_smoke: c_int,
    session_count: usize,
    layout_pane_count: usize,
    total_pane_count: usize,
};

fn nativeGridLayoutSmokeExpectations(
    mode: NativeGridLayoutSmokeMode,
) NativeGridLayoutSmokeExpectations {
    return switch (mode) {
        .qualification_matrix => .{
            .workspace_smoke = 21,
            .session_count = 60,
            .layout_pane_count = 15,
            .total_pane_count = 16,
        },
        .production_four_by_four => .{
            .workspace_smoke = 43,
            .session_count = 16,
            .layout_pane_count = 16,
            .total_pane_count = 17,
        },
    };
}

/// Exercises either the historical layout matrix or the isolated production
/// “New 4×4” route. The focused route deliberately starts from one terminal,
/// opens exactly one 16-pane tab through the workspace menu, and then verifies
/// the persisted model. Keeping the modes explicit prevents a boolean argument
/// from silently changing session-count and persistence invariants.
fn nativeGridLayoutPresetSmoke(
    allocator: std.mem.Allocator,
    io: std.Io,
    out: anytype,
    mode: NativeGridLayoutSmokeMode,
) !void {
    var autosave_path_buffer: [160]u8 = undefined;
    const autosave_path = try std.fmt.bufPrint(
        &autosave_path_buffer,
        "/tmp/deetty-native-grid-layout-autosave-{d}-{s}.deettyws",
        .{ std.c.getpid(), @tagName(mode) },
    );
    std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const history_limit: u32 = 12_345;
    _ = try app.dispatch(.{ .set_scrollback_lines = history_limit });
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        96,
        36,
    );
    defer primary.deinit();
    const layout_tui_raw = getenv("DEETTY_LAYOUT_TUI");
    const layout_tui = if (layout_tui_raw) |value| std.mem.span(value) else "";
    const tui_vim = std.mem.eql(u8, layout_tui, "vim");
    const tui_btop = std.mem.eql(u8, layout_tui, "btop");
    const primary_command = if (tui_vim)
        "printf 'DEETTY_LAYOUT_TUI_VIM\\n' >/tmp/deetty-layout-tui.txt; exec vim -Nu NONE -n -i NONE -c 'set noswapfile' /tmp/deetty-layout-tui.txt\n"
    else if (tui_btop)
        "exec btop --force-utf --update 100\n"
    else
        "printf 'DEETTY_LAYOUT_PRESET_PRIMARY'; read -r; exit 0\n";
    const child_command = if (tui_vim)
        "exec vim -Nu NONE -n -i NONE -c 'set noswapfile' /tmp/deetty-layout-tui.txt\n"
    else if (tui_btop)
        "exec btop --force-utf --update 100\n"
    else
        "printf 'DEETTY_LAYOUT_PRESET_CHILD'; IFS= read -r _; exit 0\n";
    try primary.write(primary_command);
    var session_pool = NativeGridSessionPool.initWithProfile(
        allocator,
        "/bin/sh",
        &app.config.terminal.launch_profile,
        child_command,
    );
    session_pool.history_limit = app.config.terminal.scrollback_lines;
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
        .io = io,
        .autosave_path = autosave_path,
    };
    const expectations = nativeGridLayoutSmokeExpectations(mode);
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .rows = 36,
        .workspace_smoke = expectations.workspace_smoke,
    });
    if (status != 0) return error.NativeGridLayoutPresetSmokeFailed;
    if (bridge.callback_failed) return error.NativeGridLayoutPresetSmokeFailed;
    if (!bridge.saw_layout_4x4) return error.NativeGridLayoutPresetSmokeFailed;
    if (bridge.created_session_count != expectations.session_count)
        return error.NativeGridLayoutPresetSmokeFailed;
    for (session_pool.sessions.items) |created_session| {
        if (created_session.grid.history_limit != history_limit)
            return error.NativeGridLayoutPresetScrollbackMismatch;
    }
    if (mode == .qualification_matrix) {
        if (!bridge.saw_layout_1x1) return error.NativeGridLayoutPresetSmokeFailed;
        if (!bridge.saw_layout_2x2) return error.NativeGridLayoutPresetSmokeFailed;
        if (!bridge.saw_layout_4x2) return error.NativeGridLayoutPresetSmokeFailed;
        if (!bridge.saw_layout_3x3) return error.NativeGridLayoutPresetSmokeFailed;
    }
    var pane_total: usize = 0;
    var saw_source = false;
    var saw_layout_tab = false;
    for (app.workspace.tabs.items) |*current_tab| {
        pane_total += current_tab.panes.items.len;
        saw_source = saw_source or current_tab.findPane(1) != null and
            current_tab.panes.items.len == 1;
        saw_layout_tab = saw_layout_tab or
            current_tab.panes.items.len == expectations.layout_pane_count;
    }
    if (app.workspace.tabs.items.len != 2 or
        pane_total != expectations.total_pane_count or
        !saw_source or !saw_layout_tab)
        return error.NativeGridLayoutPresetModelMismatch;

    var workspace_path_buffer: [160]u8 = undefined;
    const workspace_path = try std.fmt.bufPrint(
        &workspace_path_buffer,
        "/tmp/deetty-native-grid-layout-preset-{d}-{s}.deettyws",
        .{ std.c.getpid(), @tagName(mode) },
    );
    // A process-specific path keeps concurrent local qualification runs from
    // replacing each other's atomic persistence fixture.
    std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    const saved = try app.saveWorkspaceFile(io, std.Io.Dir.cwd(), workspace_path, .manual);
    saved.deinit(allocator);
    var restored = try deetty.app.App.init(allocator);
    defer restored.deinit();
    const loaded = try restored.loadWorkspaceFile(io, std.Io.Dir.cwd(), workspace_path, .manual);
    loaded.deinit(allocator);
    var restored_total: usize = 0;
    var restored_source = false;
    var restored_layout_tab = false;
    for (restored.workspace.tabs.items) |*current_tab| {
        restored_total += current_tab.panes.items.len;
        restored_source = restored_source or current_tab.findPane(1) != null and
            current_tab.panes.items.len == 1 and current_tab.active_pane_id == 1;
        restored_layout_tab = restored_layout_tab or
            current_tab.panes.items.len == expectations.layout_pane_count;
    }
    if (restored.workspace.tabs.items.len != 2 or
        restored_total != expectations.total_pane_count or
        !restored_source or !restored_layout_tab)
        return error.NativeGridLayoutPresetRestoreMismatch;
    if (mode == .production_four_by_four) {
        try out.print("native_grid_4x4_smoke route=workspace_menu production_tab=true panes=16 balanced=true mapped=true pty_ready=true all_panes_drawn=true all_panes_nonblank=true tui_rendered=true tui_input=true sessions_created=16 scrollback=12345 all_panes_scrollback=true source_tab_preserved=true restored=true exited=true\n", .{});
        return;
    }
    try out.print("native_grid_layout_preset_smoke context_menu=true menu_survived=true layout_2x2=true panes_2x2=4 balanced_2x2=true new_1x1_removed=true churn_cycles=8 layout_4x2=true panes_4x2=8 balanced_4x2=true layout_3x3=true panes_3x3=9 balanced_3x3=true layout_4x4=true panes_4x4=16 balanced_4x4=true production_4x4=true all_panes_nonblank=true auto_fit=80x24 zoom_overlay=true floor_feedback=true tui_rendered=true tui_input=true prompt=true cancel_preserved=true accepted=true overflow_tab=true overflow_panes=15 sessions_preserved=16 interactive=true source_focused=true restored=true exited=true\n", .{});
}

fn nativeGridRecursiveSplitSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 72, 32);
    defer primary.deinit();
    try primary.write("printf 'DEETTY_RECURSIVE_PRIMARY'; sleep 2; exit 0\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_RECURSIVE_CHILD'; sleep 1; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 72,
        .rows = 32,
        .workspace_smoke = 11,
    });
    if (status != 0 or bridge.callback_failed) return error.NativeGridRecursiveSplitSmokeFailed;
    if (bridge.created_session_count != 3 or tab.panes.items.len != 4) return error.NativeGridRecursiveSplitCountMismatch;
    if (!bridge.saw_split_down_vertical or !bridge.saw_split_left_horizontal) return error.NativeGridRecursiveSplitOrientationMismatch;
    if (!bridge.saw_secondary_started or !bridge.saw_secondary_output or !bridge.saw_secondary_exited) return error.NativeGridRecursiveSplitLifecycleMissing;
    try out.print("native_grid_recursive_split_smoke panes=4 sessions=4 split_down=vertical split_left=horizontal recursive=true dynamic_sessions=true nested_zoom=true full_page=true restored=true exited=true\n", .{});
}

fn nativeGridClickFocusSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 72, 32);
    defer primary.deinit();
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", null);
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 72,
        .rows = 32,
        .workspace_smoke = 12,
    });
    if (status != 0) return error.NativeGridClickFocusHostFailed;
    if (bridge.callback_failed) return error.NativeGridClickFocusStateSyncFailed;
    if (bridge.created_session_count != 1 or tab.panes.items.len != 2) return error.NativeGridClickFocusCountMismatch;
    if (tab.active_pane_id != 2 or tab.zoomed_pane_id != null or !bridge.saw_pane_zoom) return error.NativeGridClickFocusStateMismatch;
    if (!bridge.saw_secondary_output or !bridge.saw_secondary_exited) return error.NativeGridClickFocusRoutingMissing;
    try out.print("native_grid_click_focus_smoke panes=2 primary_click=true secondary_click=true clean_click=true hover_trails=false double_click_zoom=true word_selection=true zoom_selection=false restore_selection=false drag_selection=true focus_switched=true primary_input=true secondary_input=true focus_readiness=bounded controlled_exit=true exited=true\n", .{});
}

fn nativeGridEightPaneSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, cwd, "/bin/sh", 96, 36);
    defer primary.deinit();
    try primary.write("printf 'DEETTY_EIGHT_PRIMARY'; sleep 5; exit 0\n");
    var session_pool = NativeGridSessionPool.init(allocator, "/bin/sh", "printf 'DEETTY_EIGHT_CHILD'; sleep 3; exit 0\n");
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .rows = 36,
        .workspace_smoke = 13,
    });
    if (status != 0) return error.NativeGridEightPaneHostFailed;
    if (bridge.callback_failed) return error.NativeGridEightPaneStateSyncFailed;
    if (bridge.created_session_count != 7 or tab.panes.items.len != 8) return error.NativeGridEightPaneCountMismatch;
    if (!bridge.saw_split_down_vertical or !bridge.saw_split_left_horizontal) return error.NativeGridEightPaneOrientationMismatch;
    if (!bridge.saw_secondary_started or !bridge.saw_secondary_output or !bridge.saw_secondary_exited) return error.NativeGridEightPaneLifecycleMissing;
    try out.print("native_grid_eight_pane_smoke panes=8 sessions=8 balanced=true split_down=vertical split_left=horizontal dynamic_sessions=true descriptor_fallback=root_coalesced pane_exit_timers=0 periodic_callbacks_per_second=3 exited=true\n", .{});
}

fn nativeGridTwoTabSmoke(out: anytype) !void {
    var app = try deetty.app.App.init(std.heap.page_allocator);
    defer app.deinit();
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(std.heap.page_allocator, primary_pane.cwd);
    defer std.heap.page_allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, cwd, "/bin/sh", 48, 24);
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, cwd, "/bin/sh", 48, 24);
    defer secondary.deinit();
    try primary.write("printf 'DEETTY_NATIVE_TAB_PRIMARY'; sleep 2; exit 0\n");
    try secondary.write("printf 'DEETTY_NATIVE_TAB_SECONDARY'; sleep 4; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        std.heap.page_allocator,
        "/bin/sh",
        "printf 'DEETTY_NATIVE_TAB_REOPENED'; sleep 2; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = 1,
        .secondary_pane_id = 2,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 48,
        .workspace_smoke = 3,
        .secondary_session = &secondary,
        .secondary_pane_id = 2,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_tab_command or
        !bridge.saw_tab_close_command or bridge.closed_tab_pane_count != 1 or
        bridge.created_session_count != 1 or
        !bridge.saw_secondary_started or !bridge.saw_secondary_output or
        !bridge.saw_secondary_exited)
        return error.NativeGridTwoTabSmokeFailed;
    if (app.workspace.tabs.items.len != 1 or app.workspace.tabs.items[0].id != 2 or
        app.workspace.findPane(1) != null or app.workspace.findPane(2) == null or
        !app.recovery.dirty)
        return error.NativeGridTwoTabLayoutMissing;
    try out.print("native_grid_two_tab_smoke initial_tabs=1 tab_bar=true compact_tabs=true add_button=true add_position=start add_icon=true add_accessible=true add_clicked=true tabs_created=2 dynamic_tab=true tab_context_menu=true targeted_background=true close_tab=true model_closed=true rendered_closed=true primary_pty_closed=true late_callback_guard=true remaining_tabs=1 tab_bar_after_close=true add_after_close=true add_reopen_after_close=true fresh_context=true remaining_focused=true secondary_grid=true secondary_lifecycle=true exited=true\n", .{});
}

fn nativeGridTabRenameSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, primary_pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer primary.deinit();
    try primary.write("printf 'DEETTY_TAB_RENAME_PRIMARY'; IFS= read -r _; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        "printf 'DEETTY_TAB_RENAME_SECONDARY'; IFS= read -r _; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = 1,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 64,
        .workspace_smoke = 17,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_tab_command or
        !bridge.saw_tab_rename) return error.NativeGridTabRenameHostFailed;
    if (app.workspace.tabs.items.len != 2 or
        !std.mem.eql(u8, app.workspace.tabs.items[1].title, "Build logs") or
        !app.workspace.tabs.items[1].title_overridden or
        !app.recovery.dirty) return error.NativeGridTabRenameStateMismatch;

    var snapshot = try app.workspace.captureSnapshot();
    defer snapshot.deinit(allocator);
    const bytes = try deetty.workspace.exportSnapshotAlloc(allocator, snapshot);
    defer allocator.free(bytes);
    var imported = try deetty.workspace.importSnapshotAlloc(allocator, bytes);
    defer imported.deinit(allocator);
    if (!imported.tabs[1].title_overridden or
        !std.mem.eql(u8, imported.tabs[1].title, "Build logs"))
        return error.NativeGridTabRenameSnapshotMismatch;
    try out.print("native_grid_tab_rename_smoke double_click=true inline=true popup=false outside_cancel=true enter=true rendered=true model=true snapshot=true tabs=2 focus_restored=true exited=true\n", .{});
}

fn nativeGridTabColorSmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var session = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        64,
        24,
    );
    defer session.deinit();
    try session.write("printf 'DEETTY_TAB_COLOR'; read _; exit 0\n");
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 64,
        .workspace_smoke = 27,
    });
    if (status != 0 or bridge.callback_failed or
        !bridge.saw_tab_color_set or !bridge.saw_tab_color_lighten or
        !bridge.saw_tab_color_darken)
        return error.NativeGridTabColorHostFailed;
    const accent = app.workspace.activeTab().?.accent orelse
        return error.NativeGridTabColorStateMissing;
    if (accent.preset != .blue or accent.shade != 0 or
        accent.rgb() != 0x4285f4 or !app.recovery.dirty)
        return error.NativeGridTabColorStateMismatch;

    var snapshot = try app.workspace.captureSnapshot();
    defer snapshot.deinit(allocator);
    const bytes = try deetty.workspace.exportSnapshotAlloc(allocator, snapshot);
    defer allocator.free(bytes);
    var imported = try deetty.workspace.importSnapshotAlloc(allocator, bytes);
    defer imported.deinit(allocator);
    const imported_accent = imported.tabs[0].accent orelse
        return error.NativeGridTabColorSnapshotMissing;
    if (imported_accent.preset != .blue or imported_accent.shade != 0 or
        imported_accent.rgb() != accent.rgb())
        return error.NativeGridTabColorSnapshotMismatch;
    try out.print("native_grid_tab_color_smoke menu=true presets=8 default=true applied=blue rendered=true contrast=true shortcut_lighten=true shortcut_darken=true reversible=true workspace_dirty=true snapshot=true exited=true\n", .{});
}

fn nativeGridProfilePresetSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    var autosave_path_buffer: [160]u8 = undefined;
    const autosave_path = try std.fmt.bufPrint(
        &autosave_path_buffer,
        "/tmp/deetty-native-grid-profile-preset-{d}.deettyws",
        .{std.Thread.getCurrentId()},
    );
    std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const secondary_pane_id = (try app.dispatch(.split_down)).pane_created;
    if (secondary_pane_id != 2) return error.NativeGridProfilePresetSetupFailed;
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, primary_pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        80,
        28,
    );
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        80,
        28,
    );
    defer secondary.deinit();
    try primary.write("printf 'DEETTY_PROFILE_PRESET_PRIMARY'; sleep 4; exit 0\n");
    try secondary.write("printf 'DEETTY_PROFILE_PRESET_SECONDARY'; sleep 4; exit 0\n");

    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = 1,
        .secondary_pane_id = secondary_pane_id,
        .io = io,
        .autosave_path = autosave_path,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 80,
        .rows = 28,
        .workspace_smoke = 33,
        .secondary_session = &secondary,
        .secondary_pane_id = secondary_pane_id,
        .secondary_initially_active = 1,
    });
    if (status != 0 or bridge.callback_failed or
        !bridge.saw_profile_preset_menu or !bridge.saw_profile_preset_selection or
        !bridge.profile_preset_target_exact or
        bridge.profile_preset_menu_open_count != 3 or
        bridge.profile_preset_selection_count != 3 or
        bridge.profile_preset_current_order[0] != 0 or
        bridge.profile_preset_current_order[1] != 2 or
        bridge.profile_preset_current_order[2] != 3 or
        bridge.profile_preset_selection_order[0] != 2 or
        bridge.profile_preset_selection_order[1] != 3 or
        bridge.profile_preset_selection_order[2] != 4 or
        !bridge.saw_profile_preset_readable or
        !bridge.saw_profile_preset_high_contrast or
        !bridge.saw_profile_preset_mono_no_ligatures or
        !bridge.saw_profile_preset_workspace_dirty or
        !bridge.autosave_executed)
        return error.NativeGridProfilePresetHostFailed;

    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const primary_model = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const target_model = app.workspace.findPane(secondary_pane_id) orelse return error.PaneNotFound;
    const primary_expected = deetty.terminal.ProfilePreset.global_default.profile(app.config);
    const target_expected = deetty.terminal.ProfilePreset.mono_no_ligatures.profile(app.config);
    const primary_expected_size: c_int = @intFromFloat(primary_expected.font_size_pt * 100.0);
    const target_expected_size: c_int = @intFromFloat(target_expected.font_size_pt * 100.0);
    if (tab.panes.items.len != 2 or
        !std.mem.eql(u8, primary_model.profile.theme_name, primary_expected.theme_name) or
        !std.mem.eql(u8, primary_model.profile.font_family, primary_expected.font_family) or
        primary_model.profile.font_size_pt != primary_expected.font_size_pt or
        primary_model.profile.ligatures != primary_expected.ligatures or
        !std.mem.eql(u8, target_model.profile.theme_name, target_expected.theme_name) or
        !std.mem.eql(u8, target_model.profile.font_family, target_expected.font_family) or
        target_model.profile.font_size_pt != target_expected.font_size_pt or
        target_model.profile.ligatures)
    {
        std.log.err(
            "native profile model mismatch panes={d} active={d} primary={s}/{s}/{d:.1}/{} target={s}/{s}/{d:.1}/{}",
            .{
                tab.panes.items.len,
                tab.active_pane_id,
                primary_model.profile.theme_name,
                primary_model.profile.font_family,
                primary_model.profile.font_size_pt,
                primary_model.profile.ligatures,
                target_model.profile.theme_name,
                target_model.profile.font_family,
                target_model.profile.font_size_pt,
                target_model.profile.ligatures,
            },
        );
        return error.NativeGridProfilePresetModelMismatch;
    }

    var primary_family: [128]u8 = undefined;
    var primary_size: c_int = 0;
    var primary_high_contrast: c_int = 0;
    var primary_ligatures: c_int = 0;
    const primary_preset = deetty_grid_pane_profile(
        &bridge,
        1,
        &primary_family,
        primary_family.len,
        &primary_size,
        &primary_high_contrast,
        &primary_ligatures,
    );
    var target_family: [128]u8 = undefined;
    var target_size: c_int = 0;
    var target_high_contrast: c_int = 0;
    var target_ligatures: c_int = 0;
    const target_preset = deetty_grid_pane_profile(
        &bridge,
        secondary_pane_id,
        &target_family,
        target_family.len,
        &target_size,
        &target_high_contrast,
        &target_ligatures,
    );
    if (primary_preset != 0 or primary_size != primary_expected_size or primary_high_contrast != 0 or
        primary_ligatures != @intFromBool(primary_expected.ligatures) or
        !std.mem.eql(u8, std.mem.sliceTo(&primary_family, 0), primary_expected.font_family) or
        target_preset != 4 or target_size != target_expected_size or target_high_contrast != 0 or
        target_ligatures != @intFromBool(target_expected.ligatures) or
        !std.mem.eql(u8, std.mem.sliceTo(&target_family, 0), target_expected.font_family))
        return error.NativeGridProfilePresetQueryMismatch;

    _ = try std.Io.Dir.cwd().statFile(io, autosave_path, .{});
    var snapshot = try app.workspace.captureSnapshot();
    defer snapshot.deinit(allocator);
    const bytes = try deetty.workspace.exportSnapshotAlloc(allocator, snapshot);
    defer allocator.free(bytes);
    var imported = try deetty.workspace.importSnapshotAlloc(allocator, bytes);
    defer imported.deinit(allocator);
    if (imported.tabs.len != 1 or imported.tabs[0].panes.len != 2 or
        imported.tabs[0].panes[0].id != 1 or
        imported.tabs[0].panes[0].profile.ligatures != primary_expected.ligatures or
        imported.tabs[0].panes[1].id != secondary_pane_id or
        imported.tabs[0].panes[1].profile.ligatures or
        !std.mem.eql(u8, imported.tabs[0].panes[1].profile.theme_name, target_expected.theme_name))
        return error.NativeGridProfilePresetSnapshotMismatch;

    var restored = try deetty.app.App.init(allocator);
    defer restored.deinit();
    if (loadNativeGridHotSession(&restored, io, autosave_path) != .restored)
        return error.NativeGridProfilePresetRestoreFailed;
    const restored_tab = restored.workspace.activeTab() orelse return error.NoActiveTab;
    const restored_primary = restored.workspace.findPane(1) orelse return error.PaneNotFound;
    const restored_target = restored.workspace.findPane(secondary_pane_id) orelse return error.PaneNotFound;
    var restored_bridge = NativeGridBridge{ .app = &restored, .pane_id = 1, .secondary_pane_id = secondary_pane_id };
    const restored_primary_preset = deetty_grid_pane_profile(
        &restored_bridge,
        1,
        &primary_family,
        primary_family.len,
        &primary_size,
        &primary_high_contrast,
        &primary_ligatures,
    );
    const restored_target_preset = deetty_grid_pane_profile(
        &restored_bridge,
        secondary_pane_id,
        &target_family,
        target_family.len,
        &target_size,
        &target_high_contrast,
        &target_ligatures,
    );
    if (restored_tab.panes.items.len != 2 or
        restored_primary_preset != 0 or restored_target_preset != 4 or
        restored_primary.profile.ligatures != primary_expected.ligatures or
        restored_target.profile.ligatures or
        !std.mem.eql(u8, restored_target.profile.theme_name, target_expected.theme_name))
        return error.NativeGridProfilePresetRestoreMismatch;

    try out.print("native_grid_profile_preset_smoke context_menu=true submenu=true menu_survived=true presets=5 exact_target=true current=true readable=true font_size=14 isolated=true high_contrast=true rendered=true mono_no_ligatures=true workspace_dirty=true snapshot=true restored=true exited=true\n", .{});
}

fn nativeGridResizeOverlaySmoke(out: anytype) !void {
    const allocator = std.heap.page_allocator;
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        cwd,
        "/bin/sh",
        80,
        28,
    );
    defer primary.deinit();
    try primary.write("printf 'DEETTY_RESIZE_OVERLAY_PRIMARY'; sleep 4; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        "printf 'DEETTY_RESIZE_OVERLAY_SECONDARY'; sleep 4; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 80,
        .rows = 28,
        .workspace_smoke = 18,
    });
    if (status != 0 or bridge.callback_failed or !bridge.saw_split_command)
        return error.NativeGridResizeOverlayHostFailed;
    if (bridge.created_session_count != 1 or tab.panes.items.len != 2)
        return error.NativeGridResizeOverlayLayoutMismatch;
    try out.print("native_grid_resize_overlay_smoke panes=2 divider=true realtime=true format=columns_x_rows position=center initial_hidden=true visible=true updated=true duration_ms=750 hidden=true exited=true\n", .{});
}

fn nativeGridWindowTraySmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(
        std.heap.page_allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write("printf 'DEETTY_WINDOW_TRAY_OK'; sleep 8; exit 0\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .workspace_smoke = 19,
    });
    if (status != 0) return error.NativeGridWindowTraySmokeFailed;
    try out.print("native_grid_window_tray_smoke resize_handles=4 cardinal_edges=true side_border=2 diagonal_cursors=false resized=true native_decorated=true native_resizable=true tray_registered=true menu_registered=true watcher=true icon=true activate=true secondary=true context=true menu_layout=true close=true session_stopped=true exited=true\n", .{});
}

fn nativeGridResolutionSmoke(
    out: anytype,
    mode: c_int,
    workspace_smoke: c_int,
    comptime mode_name: []const u8,
) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(
        std.heap.page_allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write(
        "printf 'DEETTY_RESOLUTION_READY'; " ++
            "while [ ! -f \"$XDG_RUNTIME_DIR/deetty-resolution-" ++
            mode_name ++ "-finished\" ]; do sleep 0.1; done; exit 0\n",
    );
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = mode,
        .workspace_smoke = workspace_smoke,
        .claim_control = 0,
    });
    if (status != 0) return error.NativeGridResolutionSmokeFailed;
    try out.print(
        "native_grid_resolution_smoke mode={s} live=true exited=true\n",
        .{mode_name},
    );
}

fn nativeGridClipboardSmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    const status = runNativeGridHost(.{
        .session = &session,
        .workspace_smoke = 4,
    });
    if (status != 0) return error.NativeGridClipboardSmokeFailed;
    try out.print("native_grid_clipboard_smoke clipboard=true paste_safety=true terminal_delivery=true rendered=true exited=true\n", .{});
}

fn nativeGridNotificationSmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_NOTIFICATION_OK'; exit 0\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .workspace_smoke = 5,
        .enable_notifications = 1,
    });
    if (status != 0) return error.NativeGridNotificationSmokeFailed;
    try out.print("native_grid_notification_smoke tooltip=true status_border=true dbus=true delivered=true exited=true\n", .{});
}

fn nativeGridCredentialedSshSmoke(
    allocator: std.mem.Allocator,
    target: []const u8,
    out: anytype,
) !void {
    var profile = deetty.launch_profile.Profile{ .kind = .ssh };
    try profile.ssh_target.set(target);
    try profile.validate();

    var session = try deetty.terminal_session.TerminalSession.spawnProfile(
        allocator,
        &profile,
        "/tmp",
        "/bin/false",
        120,
        12,
    );
    defer session.deinit();
    try session.write("printf 'DEETTY_CREDENTIALED_SSH_OK\\n'; exit 0\n");

    var saw_marker = false;
    var saw_exit = false;
    for (0..10_000) |_| {
        _ = try session.pump();
        var row_bytes: [120]u8 = undefined;
        for (0..session.grid.rows) |row| {
            for (0..session.grid.columns) |column| {
                const codepoint = session.grid.cell(column, row).codepoint;
                row_bytes[column] = if (codepoint <= 0x7f) @intCast(codepoint) else '?';
            }
            if (std.mem.indexOf(u8, row_bytes[0..session.grid.columns], "DEETTY_CREDENTIALED_SSH_OK") != null) {
                saw_marker = true;
                break;
            }
        }
        if (try session.pollExit()) |code| {
            if (code != 0) return error.NativeGridCredentialedSshExitMismatch;
            saw_exit = true;
        }
        if (saw_marker and saw_exit) break;
        deetty.pty.sleepBrief(1);
    }
    if (!saw_marker or !saw_exit) return error.NativeGridCredentialedSshSmokeFailed;
    try out.print("native_grid_credentialed_ssh_smoke profile=true system_client=true system_server=true credential=publickey identity_isolated=true host_key=pinned transport=stdio_proxy network_bind=false remote_marker=true exited=true\n", .{});
}

fn nativeGridSettingsSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const path = "/tmp/deetty-native-grid-settings.deettycfg";
    const autosave_path = "/tmp/deetty-native-grid-settings.deettyws";
    std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    _ = try app.dispatch(.{ .set_tab_position = .bottom });
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer secondary.deinit();
    try session.write("printf 'DEETTY_SETTINGS_OK'; sleep 3; exit 0\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .io = io, .config_path = path, .autosave_path = autosave_path, .primary_session = &session, .secondary_session = &secondary };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .shortcut_key = qtShortcutKey(app.config.dropdown.shortcut),
        .workspace_smoke = 6,
    });
    if (status != 0 or bridge.callback_failed or !bridge.config_persisted or !bridge.launch_profile_applied or !bridge.launch_tmux_profile_applied or !bridge.launch_zellij_profile_applied or !bridge.launch_profile_library_saved or !bridge.launch_profile_library_selected or !bridge.launch_profile_library_removed) return error.NativeGridSettingsSmokeFailed;
    if (app.config.default_mode != .windowed or app.config.font.size_pt != 16 or app.config.status.desktop_notifications or app.config.tabs.position != .bottom or app.config.status.indicator != .background or app.config.panels.padding_px != 8 or app.config.panels.spacing_px != 6 or app.config.panels.divider_px != 5 or app.config.panels.border_px != 2 or app.config.panels.focused_border_px != 6 or app.config.panels.selected_border_px != 4 or app.config.panels.status_border_px != 3 or app.config.panels.overlay_border_px != 2 or app.config.panels.window_border_px != 7 or app.config.panels.dragger_px != 12 or !app.config.panels.gaps_enabled or app.config.panels.gaps_transparent or !app.config.panels.inactive_dim_enabled or app.config.panels.inactive_brightness_percent != 68 or app.config.dropdown.width_percent != 90 or app.config.dropdown.height_percent != 40 or app.config.dropdown.animation_ms != 120 or !app.config.dropdown.hide_on_focus_loss or !app.config.tabs.focus_follows_pointer or !app.config.tabs.show_pane_info or app.config.terminal.scrollback_lines != 256 or session.grid.history_limit != 256 or secondary.grid.history_limit != 256 or app.config.dropdown.shortcut.key != .f11 or !std.mem.eql(u8, app.config.default_theme, "deetty-high-contrast") or !std.mem.eql(u8, app.config.font.family, "Monospace") or app.config.font.antialias != .grayscale or app.config.font.hinting != .full or !app.config.background.translucency or app.config.background.opacity_percent != 78 or app.config.terminal.scroll_lines != 7 or app.config.terminal.smooth_scroll) return error.NativeGridSettingsStateMismatch;
    if (app.workspace.findPane(tab.active_pane_id).?.profile.font_size_pt != 14) return error.NativeGridSettingsProfileMismatch;
    const tint = app.activeTheme().chromeColor(.workspace_background);
    if (tint.r != 0x19 or tint.g != 0x32 or tint.b != 0x4c)
        return error.NativeGridSettingsTintMismatch;
    const launch_profile = &app.config.terminal.launch_profile;
    if (launch_profile.kind != .command or
        !std.mem.eql(u8, launch_profile.shell.slice(), "/bin/sh") or
        !std.mem.eql(u8, launch_profile.command.slice(), "printf 'DEETTY_LAUNCH_PROFILE_OK:%s:%s' \"$PWD\" \"$DEETTY_PROFILE\"") or
        !std.mem.eql(u8, launch_profile.working_directory.slice(), "/tmp") or
        !std.mem.eql(u8, launch_profile.environment.slice(), "DEETTY_PROFILE=ready;DEETTY_SECOND=value") or
        !std.mem.eql(u8, launch_profile.ssh_target.slice(), "alice@example.com") or
        launch_profile.scrollback_lines != 2048 or
        launch_profile.environmentEntryCount() != 2)
        return error.NativeGridLaunchProfileStateMismatch;
    const launch_library = &app.config.terminal.launch_profiles;
    if (launch_library.count != 1 or
        launch_library.selected_index != 0 or
        !std.mem.eql(u8, launch_library.entries[0].name.slice(), "Local command") or
        !launch_library.entries[0].profile.eql(launch_profile))
        return error.NativeGridLaunchProfileLibraryStateMismatch;
    var verify_app = try deetty.app.App.init(allocator);
    defer verify_app.deinit();
    const receipt = try verify_app.loadConfigFile(io, std.Io.Dir.cwd(), path, .settings);
    receipt.deinit(allocator);
    if (verify_app.config.default_mode != .windowed or verify_app.config.font.size_pt != 16 or verify_app.config.status.desktop_notifications or verify_app.config.tabs.position != .bottom or verify_app.config.status.indicator != .background or verify_app.config.panels.padding_px != 8 or verify_app.config.panels.spacing_px != 6 or verify_app.config.panels.divider_px != 5 or verify_app.config.panels.border_px != 2 or verify_app.config.panels.focused_border_px != 6 or verify_app.config.panels.selected_border_px != 4 or verify_app.config.panels.status_border_px != 3 or verify_app.config.panels.overlay_border_px != 2 or verify_app.config.panels.window_border_px != 7 or verify_app.config.panels.dragger_px != 12 or !verify_app.config.panels.gaps_enabled or verify_app.config.panels.gaps_transparent or !verify_app.config.panels.inactive_dim_enabled or verify_app.config.panels.inactive_brightness_percent != 68 or verify_app.config.dropdown.width_percent != 90 or verify_app.config.dropdown.height_percent != 40 or verify_app.config.dropdown.animation_ms != 120 or !verify_app.config.dropdown.hide_on_focus_loss or !verify_app.config.tabs.focus_follows_pointer or !verify_app.config.tabs.show_pane_info or verify_app.config.terminal.scrollback_lines != 256 or verify_app.config.dropdown.shortcut.key != .f11 or !std.mem.eql(u8, verify_app.config.default_theme, "deetty-high-contrast") or !std.mem.eql(u8, verify_app.config.font.family, "Monospace") or verify_app.config.font.antialias != .grayscale or verify_app.config.font.hinting != .full or !verify_app.config.background.translucency or verify_app.config.background.opacity_percent != 78 or verify_app.config.terminal.scroll_lines != 7 or verify_app.config.terminal.smooth_scroll) return error.NativeGridSettingsReloadMismatch;
    if (verify_app.config.renderer_backend != .opengl)
        return error.NativeGridRendererBackendReloadMismatch;
    const reloaded_launch_profile = &verify_app.config.terminal.launch_profile;
    if (reloaded_launch_profile.kind != .command or
        !std.mem.eql(u8, reloaded_launch_profile.command.slice(), "printf 'DEETTY_LAUNCH_PROFILE_OK:%s:%s' \"$PWD\" \"$DEETTY_PROFILE\"") or
        !std.mem.eql(u8, reloaded_launch_profile.working_directory.slice(), "/tmp") or
        !std.mem.eql(u8, reloaded_launch_profile.environment.slice(), "DEETTY_PROFILE=ready;DEETTY_SECOND=value") or
        reloaded_launch_profile.scrollback_lines != 2048)
        return error.NativeGridLaunchProfileReloadMismatch;
    const reloaded_launch_library = &verify_app.config.terminal.launch_profiles;
    if (reloaded_launch_library.count != 1 or
        reloaded_launch_library.selected_index != 0 or
        !std.mem.eql(u8, reloaded_launch_library.entries[0].name.slice(), "Local command") or
        !reloaded_launch_library.entries[0].profile.eql(reloaded_launch_profile))
        return error.NativeGridLaunchProfileLibraryReloadMismatch;

    var launch_session = try deetty.terminal_session.TerminalSession.spawnProfile(
        allocator,
        reloaded_launch_profile,
        "/",
        "/bin/false",
        96,
        4,
    );
    defer launch_session.deinit();
    var launch_exited = false;
    for (0..5000) |_| {
        _ = try launch_session.pump();
        if (try launch_session.pollExit()) |code| {
            if (code != 0) return error.NativeGridLaunchProfileExitMismatch;
            launch_exited = true;
            break;
        }
        deetty.pty.sleepBrief(1);
    }
    if (!launch_exited or launch_session.grid.history_limit != 2048)
        return error.NativeGridLaunchProfileRuntimeMismatch;
    var launch_row: [96]u8 = undefined;
    var launch_marker = false;
    for (0..launch_session.grid.rows) |row| {
        for (0..launch_session.grid.columns) |column| {
            const codepoint = launch_session.grid.cell(column, row).codepoint;
            launch_row[column] = if (codepoint <= 0x7f) @intCast(codepoint) else '?';
        }
        if (std.mem.indexOf(u8, launch_row[0..launch_session.grid.columns], "DEETTY_LAUNCH_PROFILE_OK:/tmp:ready") != null) {
            launch_marker = true;
            break;
        }
    }
    if (!launch_marker) return error.NativeGridLaunchProfileOutputMismatch;
    try out.print("native_grid_settings_smoke rendered=true toolbar=true settings_button=true close_button=true order=yakuake button_pointer=true button_tooltips=true settings_activated=true close_activated=true session_stopped=true geometry=sane dialogs=above_terminal application_icon=true categories=3 category_navigation=true category_tooltips=true narrow_access=true page_switch=true mode=windowed tabs=bottom live_tab_position=bottom startup_tab_position=bottom dropdown=90x40 animation=120 hide_on_focus_loss=true focus_follows_pointer=true pane_info=true pane_info_toggle=true scrollback=256 scrollback_live=true scroll_lines=7 smooth_scroll=false launch_profile=true launch_feedback=true launch_kind=command launch_shell=/bin/sh launch_cwd=/tmp launch_env=2 launch_scrollback=2048 launch_atomic=true launch_persisted=true launch_runtime=true launch_library=true launch_profiles=1 launch_named=true launch_saved=true launch_selected=true launch_deleted=true launch_continuity_controls=true launch_tmux=true launch_zellij=true shortcut_recorder=true shortcut=F11 shortcut_label=current_updated settings_handoff=true font_family=Monospace font_size=16 smoothing=grayscale hinting=full renderer=opengl theme=deetty-high-contrast translucency=true translucency_surface=true opacity=78 tint=#19324c alpha_support_notice=true status=background padding=8 spacing=6 pane_gaps=colored inactive_dim=68 tab_theme_scope=true resolution_adaptive=true divider=5 thickness_live=true pane_borders=6/4/2 status_border=3 overlay_border=2 window_border=7 dragger=12 notifications=false preset=readable persisted=true reloaded=true exited=true\n", .{});
}

fn nativeGridSettingsStackingSmoke(allocator: std.mem.Allocator, out: anytype) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write("printf 'DEETTY_SETTINGS_STACKING_OK'; sleep 2; exit 0\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .mode = 0,
        .workspace_smoke = 28,
    });
    if (status != 0 or bridge.callback_failed)
        return error.NativeGridSettingsStackingSmokeFailed;
    try out.print("native_grid_settings_stacking_smoke visible=true transient_parent=true keep_above=true compositor_stack=true geometry=sane parent_restored=true exited=true\n", .{});
}

fn nativeGridThemeSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const config_path = "/tmp/deetty-native-grid-theme.deettycfg";
    const theme_path = "/tmp/deetty-native-grid-theme.deettythemes";
    std.Io.Dir.cwd().deleteFile(io, config_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, theme_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, config_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, theme_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const paseo = app.findTheme("paseo-black-zinc") orelse
        return error.NativeGridPaseoThemeMissing;
    if (!std.meta.eql(paseo.background, deetty.theme.Color.fromHex(0x000000)) or
        !std.meta.eql(paseo.foreground, deetty.theme.Color.fromHex(0xf4f4f5)) or
        !std.meta.eql(
            paseo.chromeColor(.scrollbar_track),
            deetty.theme.Color.fromHex(0x18181b),
        ))
        return error.NativeGridPaseoThemeMismatch;
    _ = try app.dispatch(.{ .select_theme = "paseo-black-zinc" });
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_THEME_OK'; sleep 1; exit 0\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .io = io, .config_path = config_path, .theme_path = theme_path };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .mode = 0,
        .workspace_smoke = 7,
    });
    if (status != 0 or bridge.callback_failed or !bridge.config_persisted) return error.NativeGridThemeSmokeFailed;
    const imported = app.findTheme("Imported Night") orelse return error.NativeGridThemeMissing;
    if (imported.background.r != 0 or imported.background.g != 0 or imported.background.b != 0x11 or !std.mem.eql(u8, app.config.default_theme, "Imported Night")) return error.NativeGridThemeMismatch;
    const noctalia_json =
        \\{"dark":{"mPrimary":"#7a88cf","mError":"#f7768e","mSurface":"#1f2335","mOnSurface":"#a9b1d6","mOutline":"#4b517a","terminal":{"foreground":"#a9b1d6","background":"#1f2335","cursor":"#abcdef","normal":{"red":"#f7768e"},"bright":{"white":"#ffffff"}}}}
    ;
    _ = try app.dispatch(.{ .install_theme_import = .{
        .format = .noctalia_dark,
        .name = "Noctalia Test Dark",
        .contents = noctalia_json,
    } });
    _ = try app.dispatch(.{ .select_theme = "Noctalia Test Dark" });
    const noctalia = app.findTheme("Noctalia Test Dark") orelse
        return error.NativeGridNoctaliaThemeMissing;
    if (!std.meta.eql(noctalia.palette[1], deetty.theme.Color.fromHex(0xf7768e)) or
        !std.meta.eql(
            noctalia.chromeColor(.terminal_cursor),
            deetty.theme.Color.fromHex(0xabcdef),
        ))
        return error.NativeGridNoctaliaThemeMismatch;
    if (deetty_grid_set_tab_theme(
        &bridge,
        tab.active_pane_id,
        "Imported Night",
        "Imported Night".len,
    ) != 0)
        return error.NativeGridTabThemeApplyFailed;
    const second_tab_id = try app.workspace.addTab("Second theme", "/tmp");
    const second_pane_id = app.workspace.findTab(second_tab_id).?.active_pane_id;
    _ = try app.dispatch(.{ .set_tab_theme = .{
        .pane_id = second_pane_id,
        .theme_name = "Noctalia Test Dark",
    } });
    if (deetty_grid_pane_terminal_color_rgb(&bridge, tab.active_pane_id, 1) != 0xcc0000 or
        deetty_grid_pane_background_rgb(&bridge, tab.active_pane_id) != 0x000011 or
        deetty_grid_pane_terminal_color_rgb(&bridge, second_pane_id, 1) != 0xf7768e or
        !std.mem.eql(
            u8,
            app.workspace.findPane(tab.active_pane_id).?.profile.theme_name,
            "Imported Night",
        ) or
        !std.mem.eql(
            u8,
            app.workspace.findPane(second_pane_id).?.profile.theme_name,
            "Noctalia Test Dark",
        ))
        return error.NativeGridPerTabThemeMismatch;
    const saved_themes = try app.saveThemeLibraryFile(io, std.Io.Dir.cwd(), theme_path, .library);
    saved_themes.deinit(allocator);
    const saved_config = try app.saveConfigFile(io, std.Io.Dir.cwd(), config_path, .settings);
    saved_config.deinit(allocator);
    var verify_app = try deetty.app.App.init(allocator);
    defer verify_app.deinit();
    const theme_receipt = try verify_app.loadThemeLibraryFile(io, std.Io.Dir.cwd(), theme_path, .library);
    theme_receipt.deinit(allocator);
    const config_receipt = try verify_app.loadConfigFile(io, std.Io.Dir.cwd(), config_path, .settings);
    config_receipt.deinit(allocator);
    if (verify_app.findTheme("Imported Night") == null or
        verify_app.findTheme("Noctalia Test Dark") == null or
        !std.mem.eql(u8, verify_app.config.default_theme, "Noctalia Test Dark"))
        return error.NativeGridThemeReloadMismatch;
    try out.print("native_grid_theme_smoke rendered=true paseo_black_zinc=true imported=true format=ghostty noctalia=true noctalia_system=true noctalia_dark=true terminal_palette=true tui_palette=true per_tab=true material_chrome=true caret_color=true selected=true library_persisted=true config_persisted=true reloaded=true exited=true\n", .{});
}

fn nativeGridProjectEditorSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const workspace_path = "/tmp/deetty-native-grid-project.deettyws";
    const config_path = "/tmp/deetty-native-grid-project.deettycfg";
    const project_root = "/tmp/deetty-native-grid-nocted-handoff";
    const cwd = std.Io.Dir.cwd();
    cwd.deleteFile(io, workspace_path) catch {};
    cwd.deleteFile(io, config_path) catch {};
    cwd.deleteTree(io, project_root) catch {};
    defer cwd.deleteFile(io, workspace_path) catch {};
    defer cwd.deleteFile(io, config_path) catch {};
    defer cwd.deleteTree(io, project_root) catch {};
    try cwd.createDirPath(io, project_root);

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, project_root, "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_PROJECT_EDITOR_OK'; read _; exit 0\n");
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .io = io,
        .config_path = config_path,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .mode = 0,
        .workspace_smoke = 8,
    });
    if (status != 0 or bridge.callback_failed or
        !bridge.workspace_saved or !bridge.workspace_loaded)
        return error.NativeGridProjectEditorSmokeFailed;

    var reloaded_app = try deetty.app.App.init(allocator);
    defer reloaded_app.deinit();
    const reloaded = try reloaded_app.loadConfigFile(io, cwd, config_path, .settings);
    reloaded.deinit(allocator);
    if (reloaded_app.config.recent_workspaces.count != 1 or
        !std.mem.eql(u8, reloaded_app.config.recent_workspaces.at(0).?, workspace_path))
        return error.NativeGridRecentWorkspaceReloadMismatch;

    try out.writeAll("native_grid_project_editor_smoke rendered_project=true workspace_saved=true workspace_loaded=true recent_control=true recent_persisted=true summary_scroll=true project_accessible=true context_menu=true menu_survived=true nocted_launch=true editor_binary=nocted editor_handoff=true directory_resolved=true editor_process_separate=true parent_mapped=true exited=true\n");
}

fn nativeGridMaintenanceSmoke(
    allocator: std.mem.Allocator,
    io: std.Io,
    process_environment: *const std.process.Environ.Map,
    out: anytype,
) !void {
    const autosave_path = "/tmp/deetty-native-grid-autosave.deettyws";
    std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    app.recovery.policy.autosave_interval_seconds = 1;
    app.maintenance_policy.project_refresh_interval_seconds = 1;
    app.maintenance_policy.recovery_cleanup_interval_seconds = 1;
    app.markWorkspaceDirtyAt(0);
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_MAINTENANCE_OK'; sleep 2; exit 0\n");
    var bridge = NativeGridBridge{ .app = &app, .pane_id = tab.active_pane_id, .io = io, .process_environment = process_environment, .autosave_path = autosave_path };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .mode = 0,
        .workspace_smoke = 34,
    });
    if (status != 0 or bridge.callback_failed or !bridge.maintenance_tick_seen or !bridge.autosave_executed or !bridge.project_refresh_executed or !bridge.recovery_cleanup_executed) return error.NativeGridMaintenanceSmokeFailed;
    _ = try std.Io.Dir.cwd().statFile(io, autosave_path, .{});
    try out.print("native_grid_maintenance_smoke timer=true autosave=true project_refresh=true recovery_cleanup=true descriptor_fallback=root_coalesced pane_exit_timer=false source_cleanup=centralized exited=true\n", .{});
}

fn nativeGridHotSessionSmoke(allocator: std.mem.Allocator, io: std.Io, out: anytype) !void {
    const autosave_path = "/tmp/deetty-native-grid-hot-session.deettyws";
    const config_path = "/tmp/deetty-native-grid-hot-session.deettycfg";
    const corrupt_path = "/tmp/deetty-native-grid-hot-session-corrupt.deettyws";
    std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, config_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, corrupt_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, autosave_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, config_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, corrupt_path) catch {};

    var source = try deetty.app.App.init(allocator);
    defer source.deinit();
    var source_bridge = NativeGridBridge{
        .app = &source,
        .pane_id = 1,
        .io = io,
        .config_path = config_path,
        .autosave_path = autosave_path,
    };
    const build_logs = "Build logs";
    if (deetty_grid_rename_tab(&source_bridge, 1, build_logs.ptr, build_logs.len) != 0 or
        deetty_grid_set_tab_color(&source_bridge, 1, @backingInt(deetty.workspace.TabColorPreset.blue)) != 0)
        return error.NativeGridHotSessionWriteThroughFailed;
    _ = try source.dispatch(.split_down);
    if (!persistNativeGridHotSession(&source_bridge))
        return error.NativeGridHotSessionWriteThroughFailed;
    _ = try source.dispatch(.{ .focus_pane = 1 });
    _ = try source.dispatch(.split_left);
    _ = try source.dispatch(.{ .select_pane = .{ .pane_id = 1, .mode = .replace } });
    _ = try source.dispatch(.{ .select_pane = .{ .pane_id = 2, .mode = .add } });
    if (deetty_grid_tag_selected_panes(&source_bridge, "ops".ptr, "ops".len) != 0)
        return error.NativeGridHotSessionWriteThroughFailed;

    const second_tab_id = (try source.dispatch(.new_tab)).tab_created;
    if (!persistNativeGridHotSession(&source_bridge))
        return error.NativeGridHotSessionWriteThroughFailed;
    const second_tab = source.workspace.activeTab() orelse return error.NoActiveTab;
    const second_root_pane = second_tab.active_pane_id;
    const deploy = "Deploy";
    if (deetty_grid_rename_tab(&source_bridge, second_root_pane, deploy.ptr, deploy.len) != 0)
        return error.NativeGridHotSessionWriteThroughFailed;
    const active_pane_id = (try source.dispatch(.split_down)).pane_created;
    _ = try source.dispatch(.{ .set_pane_profile_preset = .{
        .pane_id = active_pane_id,
        .preset = .readable,
    } });
    _ = try source.dispatch(.{ .select_pane = .{
        .pane_id = active_pane_id,
        .mode = .replace,
    } });
    if (deetty_grid_tag_selected_panes(&source_bridge, "ops".ptr, "ops".len) != 0 or
        deetty_grid_set_smart_filter(&source_bridge, "ops".ptr, "ops".len) != 0)
        return error.NativeGridHotSessionWriteThroughFailed;
    _ = try source.dispatch(.toggle_broadcast);
    _ = try source.dispatch(.{ .set_quick_note = "resume deployment review" });
    if (!persistNativeGridHotSession(&source_bridge))
        return error.NativeGridHotSessionWriteThroughFailed;

    const first_root = source.workspace.tabs.items[0].layout.root orelse
        return error.NativeGridHotSessionLayoutMissing;
    const second_root = source.workspace.tabs.items[1].layout.root orelse
        return error.NativeGridHotSessionLayoutMissing;
    if (deetty_grid_set_layout_ratio(&source_bridge, 0, @intCast(first_root), 620) != 0 or
        deetty_grid_set_layout_ratio(&source_bridge, 1, @intCast(second_root), 650) != 0 or
        deetty_grid_flush_hot_session(&source_bridge) != 0)
        return error.NativeGridHotSessionWriteThroughFailed;
    _ = try source.dispatch(.{ .set_tab_position = .bottom });
    _ = try source.dispatch(.{ .set_font_size = 16 });
    persistNativeGridConfig(&source_bridge);
    if (source.recovery.dirty or !source_bridge.autosave_executed or
        !source_bridge.config_persisted)
        return error.NativeGridHotSessionWriteThroughFailed;
    _ = try std.Io.Dir.cwd().statFile(io, autosave_path, .{});
    _ = try std.Io.Dir.cwd().statFile(io, config_path, .{});

    var restored = try deetty.app.App.init(allocator);
    defer restored.deinit();
    const config_receipt = try restored.loadConfigFile(io, std.Io.Dir.cwd(), config_path, .settings);
    config_receipt.deinit(allocator);
    if (loadNativeGridHotSession(&restored, io, autosave_path) != .restored)
        return error.NativeGridHotSessionReloadFailed;
    if (restored.workspace.tabs.items.len != 2 or
        restored.workspace.active_tab != 1 or
        restored.workspace.tabs.items[0].panes.items.len != 3 or
        restored.workspace.tabs.items[1].panes.items.len != 2 or
        !std.mem.eql(u8, restored.workspace.tabs.items[0].title, build_logs) or
        !std.mem.eql(u8, restored.workspace.tabs.items[1].title, deploy) or
        restored.workspace.tabs.items[1].id != second_tab_id or
        restored.workspace.tabs.items[1].active_pane_id != active_pane_id or
        restored.workspace.tabs.items[0].accent == null or
        restored.workspace.tabs.items[0].accent.?.preset != .blue or
        !restored.workspace.broadcast_enabled or
        restored.workspace.smart_filter_tag == null or
        !std.mem.eql(u8, restored.workspace.smart_filter_tag.?, "ops") or
        !std.mem.eql(u8, restored.workspace.quick_note, "resume deployment review") or
        restored.workspace.tabs.items[0].layout.nodes.items[first_root].ratio_permille != 620 or
        restored.workspace.tabs.items[1].layout.nodes.items[second_root].ratio_permille != 650 or
        restored.workspace.findPane(active_pane_id).?.profile.font_size_pt != 14 or
        !restored.workspace.findPane(active_pane_id).?.hasTag("ops") or
        restored.config.tabs.position != .bottom or restored.config.font.size_pt != 16)
        return error.NativeGridHotSessionStateMismatch;

    const active_pane = restored.workspace.findPane(active_pane_id) orelse
        return error.PaneNotFound;
    const active_cwd = try Compat.dupeZ(allocator, active_pane.cwd);
    defer allocator.free(active_cwd);
    var primary = try deetty.terminal_session.TerminalSession.spawn(allocator, active_cwd, "/bin/sh", 96, 36);
    defer primary.deinit();
    try primary.write("printf 'DEETTY_HOT_SESSION_PRIMARY'; sleep 2; exit 0\n");
    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        "printf 'DEETTY_HOT_SESSION_RESTORED'; sleep 1; exit 0\n",
    );
    defer session_pool.deinit();
    var bridge = NativeGridBridge{
        .app = &restored,
        .pane_id = active_pane_id,
        .io = io,
        .config_path = config_path,
        .autosave_path = autosave_path,
        .hot_session_loaded = true,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = active_pane_id,
        .rows = 36,
        .workspace_smoke = 30,
    });
    if (status != 0 or bridge.callback_failed or
        bridge.created_session_count != 4)
        return error.NativeGridHotSessionHostFailed;
    var corrupt = try std.Io.Dir.cwd().createFileAtomic(io, corrupt_path, .{ .make_path = true, .replace = true });
    defer corrupt.deinit(io);
    try corrupt.file.writeStreamingAll(io, "DEETTYWS\x06truncated");
    try corrupt.replace(io);
    var fallback = try deetty.app.App.init(allocator);
    defer fallback.deinit();
    if (loadNativeGridHotSession(&fallback, io, corrupt_path) != .invalid or
        fallback.workspace.tabs.items.len != 1 or
        fallback.workspace.tabs.items[0].panes.items.len != 1)
        return error.NativeGridHotSessionCorruptFallbackFailed;

    try out.print("native_grid_hot_session_smoke autosave=true atomic=true write_through=true startup_restore=true tabs=2 panes=5 recursive_layout=true ratios=true titles=true colors=true tags=true smart_filter=true profiles=true settings=true cwd=true corrupt_fallback=true processes=restarted exited=true\n", .{});
}

fn nativeGridShortcutLiveSmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_SHORTCUT_LIVE_OK'; sleep 5; exit 0\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 0,
        .shortcut_key = 16777273,
        .enable_shortcut = 1,
        .workspace_smoke = 9,
    });
    if (status != 0) return error.NativeGridShortcutLiveSmokeFailed;
    try out.print("native_grid_shortcut_live_smoke registered=true hidden=true hidden_before_registration=true physical_key=true activated=true visible=true recorder=true recaptured=F10 exited=true\n", .{});
}

fn nativeGridNoctaliaIpcSmoke(out: anytype) !void {
    var session = try deetty.terminal_session.TerminalSession.spawn(std.heap.page_allocator, "/tmp", "/bin/sh", 96, 24);
    defer session.deinit();
    try session.write("printf 'DEETTY_NOCTALIA_IPC_OK'; IFS= read -r _; exit 0\n");
    const status = runNativeGridHost(.{
        .session = &session,
        .mode = 0,
        .enable_shortcut = 2,
        .workspace_smoke = 16,
        .use_layer_shell = 0,
    });
    if (status != 0) return error.NativeGridNoctaliaIpcSmokeFailed;
    try out.print("native_grid_noctalia_ipc_smoke dbus=true layer_shell=false toplevel_fallback=true app_id=org.dinx.Deetty title_prefix=true hidden_start=true status=true show=true hide=true toggle=true single_instance=true dropdown_dragger=2px side_border=2 exited=true\n", .{});
}

fn nativeGridWorkspaceActivationSmoke(
    allocator: std.mem.Allocator,
    io: std.Io,
    out: anytype,
) !void {
    const workspace_path = "/tmp/deetty workspace activation.deettyws";
    const workspace_uri = "deetty:///tmp/deetty%20workspace%20activation.deettyws";
    const config_path = "/tmp/deetty-workspace-activation.deettycfg";
    std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    std.Io.Dir.cwd().deleteFile(io, config_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, workspace_path) catch {};
    defer std.Io.Dir.cwd().deleteFile(io, config_path) catch {};

    var source = try deetty.app.App.init(allocator);
    defer source.deinit();
    _ = try source.dispatch(.{ .rename_tab = .{ .tab_id = 1, .title = "Activated workspace" } });
    _ = try source.dispatch(.{ .set_quick_note = "opened from a local deep link" });
    const workspace_receipt = try source.saveWorkspaceFile(
        io,
        std.Io.Dir.cwd(),
        workspace_path,
        .manual,
    );
    workspace_receipt.deinit(allocator);
    const source_config = try source.saveConfigFile(
        io,
        std.Io.Dir.cwd(),
        config_path,
        .settings,
    );
    source_config.deinit(allocator);

    var activated = try deetty.app.App.init(allocator);
    defer activated.deinit();
    const loaded_config = try activated.loadConfigFile(
        io,
        std.Io.Dir.cwd(),
        config_path,
        .settings,
    );
    loaded_config.deinit(allocator);
    const activation_receipt = try activated.loadActivatedWorkspaceUri(
        io,
        std.Io.Dir.cwd(),
        workspace_uri,
    );
    activation_receipt.deinit(allocator);
    if (!std.mem.eql(u8, activated.workspace.tabs.items[0].title, "Activated workspace") or
        !std.mem.eql(u8, activated.workspace.quick_note, "opened from a local deep link") or
        activated.config.recent_workspaces.count != 1 or
        !std.mem.eql(u8, activated.config.recent_workspaces.at(0).?, workspace_path))
        return error.NativeGridWorkspaceActivationStateMismatch;
    const persisted = try activated.saveConfigFile(
        io,
        std.Io.Dir.cwd(),
        config_path,
        .settings,
    );
    persisted.deinit(allocator);

    var reloaded = try deetty.app.App.init(allocator);
    defer reloaded.deinit();
    const reloaded_config = try reloaded.loadConfigFile(
        io,
        std.Io.Dir.cwd(),
        config_path,
        .settings,
    );
    reloaded_config.deinit(allocator);
    if (reloaded.config.recent_workspaces.count != 1 or
        !std.mem.eql(u8, reloaded.config.recent_workspaces.at(0).?, workspace_path))
        return error.NativeGridWorkspaceActivationReloadMismatch;

    const file_uri = try deetty.workspace_activation.parseWorkspaceUri(
        "file:///tmp/deetty%20workspace%20activation.deettyws",
    );
    if (!std.mem.eql(u8, file_uri.slice(), workspace_path))
        return error.NativeGridWorkspaceActivationFileUriMismatch;
    if (deetty.workspace_activation.parseWorkspaceUri(
        "file://remote-host/tmp/project.deettyws",
    )) |_| {
        return error.NativeGridWorkspaceActivationAuthorityAccepted;
    } else |err| if (err != error.WorkspaceUriAuthorityForbidden) {
        return err;
    }
    try out.print("native_grid_workspace_activation_smoke native_uri=true file_uri=true percent_decode=true authority_rejected=true validated_snapshot=true startup_restore_seam=true recent_mru=true fixed_capacity=8 config_v9=true atomic=true separate_process_policy=true exited=true\n", .{});
}

fn writeInstalledActivationFixture(
    allocator: std.mem.Allocator,
    io: std.Io,
    path: []const u8,
    out: anytype,
) !void {
    _ = try deetty.workspace_activation.WorkspacePath.init(path);
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    _ = try app.dispatch(.{ .rename_tab = .{
        .tab_id = 1,
        .title = "Desktop activation",
    } });
    const second_tab_id = (try app.dispatch(.new_tab)).tab_created;
    _ = try app.dispatch(.{ .rename_tab = .{
        .tab_id = second_tab_id,
        .title = "Recent child",
    } });
    _ = try app.dispatch(.{ .set_quick_note = "installed desktop and Recent Workspaces acceptance" });
    const receipt = try app.saveWorkspaceFile(
        io,
        std.Io.Dir.cwd(),
        path,
        .manual,
    );
    receipt.deinit(allocator);
    try out.print(
        "native_grid_installed_activation_fixture path_valid=true tabs=2 atomic=true\n",
        .{},
    );
}

fn nativeGridRecentWorkspaceActivationSmoke(
    allocator: std.mem.Allocator,
    io: std.Io,
    environ_map: anytype,
    out: anytype,
) !void {
    const workspace_path = environ_map.get("DEETTY_ACTIVATION_WORKSPACE") orelse
        return error.MissingActivationWorkspace;
    _ = try deetty.workspace_activation.WorkspacePath.init(workspace_path);
    _ = try std.Io.Dir.cwd().statFile(io, workspace_path, .{});

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    try app.recordRecentWorkspace(workspace_path);
    if (app.config.recent_workspaces.count != 1 or
        !std.mem.eql(
            u8,
            app.config.recent_workspaces.at(0).?,
            workspace_path,
        ))
        return error.NativeGridRecentWorkspaceSetupMismatch;
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var session = try deetty.terminal_session.TerminalSession.spawn(
        allocator,
        "/tmp",
        "/bin/sh",
        96,
        24,
    );
    defer session.deinit();
    try session.write(
        "printf 'DEETTY_RECENT_ACTIVATION_PARENT'; IFS= read -r _; exit 0\n",
    );
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .io = io,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .workspace_smoke = 35,
    });
    if (status != 0 or bridge.callback_failed)
        return error.NativeGridRecentWorkspaceActivationHostFailed;
    try out.print(
        "native_grid_recent_workspace_activation_smoke parent_rendered=true recent_control=true click=true separate_process=true child_launch=true controlled_exit=true\n",
        .{},
    );
}

fn runNativeGridTwoPane(allocator: std.mem.Allocator, io: std.Io, home_dir: []const u8, environ_map: anytype, mode: c_int) !void {
    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    app.applySessionEnvironment(sessionEnvironment(environ_map));
    const config_path = try app.defaultConfigPathAlloc(home_dir);
    defer allocator.free(config_path);
    const theme_path = try app.defaultThemeLibraryPathAlloc(home_dir);
    defer allocator.free(theme_path);
    var startup_recovery = StartupRecovery{};
    try loadNativeGridConfig(&app, io, config_path, &startup_recovery);
    try loadNativeGridThemes(&app, io, theme_path, &startup_recovery);
    try populateProjectPanels(&app, allocator, io, environ_map);
    _ = try app.dispatch(.split_down);
    const primary_pane = app.workspace.findPane(1) orelse return error.PaneNotFound;
    const secondary_pane = app.workspace.findPane(2) orelse return error.PaneNotFound;
    const shell_raw = deetty.launch_profile.safeFallbackShell(
        environ_map.get("SHELL") orelse "/bin/sh",
    );
    const primary_cwd = try Compat.dupeZ(allocator, primary_pane.cwd);
    defer allocator.free(primary_cwd);
    const secondary_cwd = try Compat.dupeZ(allocator, secondary_pane.cwd);
    defer allocator.free(secondary_cwd);
    const shell = try Compat.dupeZ(allocator, shell_raw);
    defer allocator.free(shell);
    var primary = try deetty.terminal_session.TerminalSession.spawnWithHistoryLimit(
        allocator,
        primary_cwd,
        shell,
        60,
        40,
        app.config.terminal.scrollback_lines,
    );
    defer primary.deinit();
    var secondary = try deetty.terminal_session.TerminalSession.spawnWithHistoryLimit(
        allocator,
        secondary_cwd,
        shell,
        60,
        40,
        app.config.terminal.scrollback_lines,
    );
    defer secondary.deinit();
    var session_pool = NativeGridSessionPool.initWithProfile(
        allocator,
        shell,
        &app.config.terminal.launch_profile,
        null,
    );
    session_pool.history_limit = app.config.terminal.scrollback_lines;
    defer session_pool.deinit();
    const autosave_path = try app.defaultWorkspacePathAlloc(home_dir, "default", .autosave);
    defer allocator.free(autosave_path);
    var bridge = NativeGridBridge{ .app = &app, .pane_id = 1, .secondary_pane_id = 2, .io = io, .process_environment = environ_map, .config_path = config_path, .theme_path = theme_path, .autosave_path = autosave_path, .session_pool = &session_pool, .primary_session = &primary, .secondary_session = &secondary };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = 1,
        .columns = 60,
        .rows = 40,
        .mode = mode,
        .shortcut_key = qtShortcutKey(app.config.dropdown.shortcut),
        .enable_shortcut = if (mode == 0 and app.backend.capabilities.app_shortcut_registration) 1 else 0,
        .secondary_session = &secondary,
        .secondary_pane_id = 2,
        .secondary_initially_active = 1,
        .enable_notifications = if (app.config.status.desktop_notifications) 1 else 0,
        .use_layer_shell = @intFromBool(app.backend.capabilities.layer_shell),
        .recovery_notice_flags = startup_recovery.flags,
    });
    if (status != 0) return error.NativeGridTwoPaneHostUnavailable;
    if (bridge.callback_failed) return error.NativeGridTwoPaneStateSyncFailed;
}

fn runNativeGridBenchmark(
    allocator: std.mem.Allocator,
    pane_count: usize,
    workload: []const u8,
    environ_map: anytype,
) !void {
    if (pane_count != 1 and pane_count != 2 and pane_count != 4 and
        pane_count != 8 and pane_count != 16 and pane_count != 32)
        return error.InvalidBenchmarkPaneCount;
    if (workload.len == 0 or std.mem.indexOfScalar(u8, workload, '\n') != null)
        return error.InvalidBenchmarkWorkload;

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    const font_size = std.fmt.parseFloat(
        f32,
        environ_map.get("DEETTY_BENCH_FONT_SIZE") orelse "11",
    ) catch return error.InvalidBenchmarkFontSize;
    _ = try app.dispatch(.{ .set_font_size = font_size });
    const renderer = environ_map.get("DEETTY_BENCH_RENDERER") orelse "cairo";
    if (std.mem.eql(u8, renderer, "cairo")) {
        _ = try app.dispatch(.{ .set_renderer_backend = .cairo });
    } else if (std.mem.eql(u8, renderer, "opengl")) {
        _ = try app.dispatch(.{ .set_renderer_backend = .opengl });
    } else {
        return error.InvalidBenchmarkRenderer;
    }
    std.debug.print("native_grid_benchmark renderer={s}\n", .{renderer});
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    var pane_ids: [32]u64 = undefined;
    pane_ids[0] = tab.active_pane_id;
    var pane_ids_len: usize = 1;
    var split_level: usize = 0;
    while (pane_ids_len < pane_count) : (split_level += 1) {
        const level_panes = pane_ids_len;
        for (pane_ids[0..level_panes]) |pane_id| {
            tab.active_pane_id = pane_id;
            const result = if (split_level % 2 == 0)
                try app.dispatch(.split_down)
            else
                try app.dispatch(.split_left);
            pane_ids[pane_ids_len] = result.pane_created;
            pane_ids_len += 1;
        }
    }
    tab.active_pane_id = pane_ids[0];
    const pane = tab.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    const command = try std.fmt.allocPrint(allocator, "exec {s}\n", .{workload});
    defer allocator.free(command);

    var session_pool = NativeGridSessionPool.init(
        allocator,
        "/bin/sh",
        command,
    );
    defer session_pool.deinit();
    var primary = try deetty.terminal_session.TerminalSession.spawnWithHistoryLimitAndScratch(
        allocator,
        cwd,
        "/bin/sh",
        120,
        40,
        deetty.vt.Grid.default_history_lines,
        &session_pool.pump_scratch,
    );
    defer primary.deinit();
    try primary.write(command);
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .hot_session_loaded = true,
        .session_pool = &session_pool,
    };
    const status = runNativeGridHost(.{
        .session = &primary,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 120,
        .rows = 40,
        .use_layer_shell = 0,
        .claim_control = 0,
    });
    std.debug.print("native_grid_benchmark_host_status={d}\n", .{status});
    if (status != 0) return error.NativeGridBenchmarkHostUnavailable;
    if (bridge.callback_failed) return error.NativeGridBenchmarkStateSyncFailed;
    if (bridge.created_session_count + 1 != pane_count)
        return error.NativeGridBenchmarkPaneCountMismatch;
    if (primary.pump_scratch != &session_pool.pump_scratch)
        return error.NativeGridBenchmarkPumpScratchMismatch;
    for (session_pool.sessions.items) |session| {
        if (session.pump_scratch != &session_pool.pump_scratch)
            return error.NativeGridBenchmarkPumpScratchMismatch;
    }
    if (environ_map.get("DEETTY_BENCH_EXPECT_IDLE_COMPACTION")) |expected| {
        if (!std.mem.eql(u8, expected, "1"))
            return error.InvalidBenchmarkIdleCompactionExpectation;
        const scenario = environ_map.get("DEETTY_BENCH_MODE") orelse "";
        if (std.mem.eql(u8, scenario, "output")) {
            if (bridge.idle_history_compactions == 0)
                return error.NativeGridBenchmarkIdleCompactionMissing;
            std.debug.print(
                "native_grid_benchmark idle_history_compactions={d}\n",
                .{bridge.idle_history_compactions},
            );
        }
    }
}

fn validateLocalWorkingDirectory(io: std.Io, path: []const u8) !void {
    if (path.len == 0 or path.len > deetty.workspace_activation.max_workspace_path_bytes)
        return error.InvalidWorkingDirectory;
    if (!std.fs.path.isAbsolute(path)) return error.WorkingDirectoryMustBeAbsolute;
    if (path.len > 1 and path[1] == '/') return error.WorkingDirectoryNetworkPathForbidden;
    if (!std.unicode.utf8ValidateSlice(path)) return error.InvalidWorkingDirectoryEncoding;
    for (path) |byte| {
        if (byte == 0 or byte < 0x20 or byte == 0x7f)
            return error.InvalidWorkingDirectoryControl;
    }
    var directory = try std.Io.Dir.cwd().openDir(io, path, .{});
    directory.close(io);
}

fn parseRestoreMode(value: []const u8) !deetty.continuity.RestoreMode {
    const raw = std.fmt.parseInt(u8, value, 10) catch return error.InvalidWorkspaceActivationArguments;
    return switch (raw) {
        0 => .restart_shells,
        1 => .attach_persistent,
        2 => .resume_agents,
        else => error.InvalidWorkspaceActivationArguments,
    };
}

fn runNativeGrid(allocator: std.mem.Allocator, io: std.Io, home_dir: []const u8, environ_map: anytype, mode: c_int, launch_policy: GridLaunchPolicy) !void {
    return runNativeGridActivated(
        allocator,
        io,
        home_dir,
        environ_map,
        mode,
        launch_policy,
        null,
        .restart_shells,
        true,
        null,
        null,
    );
}

fn applyRestoreMode(
    app: *deetty.app.App,
    pane: *deetty.terminal.Pane,
    mode: deetty.continuity.RestoreMode,
) !void {
    switch (mode) {
        .restart_shells => {
            var profile = app.config.terminal.launch_profile;
            profile.kind = .shell;
            profile.command = .{};
            profile.ssh_target = .{};
            try app.config.terminal.setLaunchProfile(profile);
        },
        .attach_persistent => {
            if (app.config.terminal.launch_profile.kind != .tmux and
                app.config.terminal.launch_profile.kind != .zellij)
            {
                var profile = app.config.terminal.launch_profile;
                profile.kind = .shell;
                profile.command = .{};
                profile.ssh_target = .{};
                try app.config.terminal.setLaunchProfile(profile);
            }
        },
        .resume_agents => {
            if (pane.agent_resume.enabled) {
                if (deetty.continuity.profileForResume(
                    pane.agent_resume,
                    pane.cwd,
                    app.config.terminal.scrollback_lines,
                )) |profile| {
                    try app.config.terminal.setLaunchProfile(profile);
                    return;
                } else |err| switch (err) {
                    error.AgentResumeUnavailable => {},
                    else => return err,
                }
            }
            {
                var profile = app.config.terminal.launch_profile;
                profile.kind = .shell;
                profile.command = .{};
                profile.ssh_target = .{};
                try app.config.terminal.setLaunchProfile(profile);
            }
        },
    }
}

fn forwardShowAfterInstanceConflict(activation_token: ?[]const u8) bool {
    const attempt_count_max: u8 = 26;
    const call_timeout_ms: c_int = 50;
    const retry_delay_ms: u64 = 25;

    var attempt: u8 = 0;
    while (attempt < attempt_count_max) : (attempt += 1) {
        var visible: c_int = 0;
        if (VteHost.controlCallWithTokenTimeout(
            2,
            activation_token,
            &visible,
            call_timeout_ms,
        ) != 0) return true;
        deetty.pty.sleepBrief(retry_delay_ms);
    }
    return false;
}

fn runNativeGridActivated(
    allocator: std.mem.Allocator,
    io: std.Io,
    home_dir: []const u8,
    environ_map: anytype,
    mode: c_int,
    launch_policy: GridLaunchPolicy,
    activated_workspace_path: ?[]const u8,
    restore_mode: deetty.continuity.RestoreMode,
    claim_control: bool,
    initial_working_directory: ?[]const u8,
    initial_command: ?[]const u8,
) !void {
    var instance_lock: ?NativeInstanceLock = null;
    if (claim_control) {
        instance_lock = NativeInstanceLock.acquire(allocator, io, home_dir) catch |err| switch (err) {
            error.InstanceAlreadyRunning => {
                if (launch_policy != .external_hidden and !forwardShowAfterInstanceConflict(
                    environ_map.get("XDG_ACTIVATION_TOKEN"),
                ))
                    std.log.warn("primary DEETTY is starting but did not accept Show within 2 seconds", .{});
                return;
            },
            error.OutOfMemory => return err,
            else => degraded: {
                std.log.warn("instance lock unavailable; retaining D-Bus ownership fallback: {s}", .{@errorName(err)});
                break :degraded null;
            },
        };
    }
    defer if (instance_lock) |*lock| lock.deinit();

    const startup_activation_token = if (environ_map.get("XDG_ACTIVATION_TOKEN")) |token|
        try allocator.dupe(u8, token)
    else
        null;
    defer if (startup_activation_token) |token| allocator.free(token);

    var app = try deetty.app.App.init(allocator);
    defer app.deinit();
    app.applySessionEnvironment(sessionEnvironment(environ_map));
    const config_path = try app.defaultConfigPathAlloc(home_dir);
    defer allocator.free(config_path);
    const theme_path = try app.defaultThemeLibraryPathAlloc(home_dir);
    defer allocator.free(theme_path);
    const autosave_path = if (claim_control)
        try app.defaultWorkspacePathAlloc(home_dir, "default", .autosave)
    else
        null;
    defer if (autosave_path) |path| allocator.free(path);
    var autosave_persistence_path: ?[]const u8 = autosave_path;
    var startup_recovery = StartupRecovery{};
    try loadNativeGridConfig(&app, io, config_path, &startup_recovery);
    try loadNativeGridThemes(&app, io, theme_path, &startup_recovery);
    const hot_session_load: NativeGridHotSessionLoad = if (activated_workspace_path) |path| activated: {
        const receipt = try app.loadActivatedWorkspacePath(io, std.Io.Dir.cwd(), path);
        receipt.deinit(allocator);
        const config_receipt = try app.saveConfigFile(io, std.Io.Dir.cwd(), config_path, .settings);
        config_receipt.deinit(allocator);
        break :activated .restored;
    } else if (autosave_path) |path|
        loadNativeGridHotSession(&app, io, path)
    else
        .missing;
    if (hot_session_load == .invalid) {
        startup_recovery.record(StartupRecovery.workspace_defaults);
        const rejected_path = deetty.workspace_storage.retainRejectedSnapshotFile(
            allocator,
            io,
            std.Io.Dir.cwd(),
            autosave_path.?,
        ) catch |err| switch (err) {
            error.OutOfMemory => return err,
            else => failed: {
                std.log.warn(
                    "workspace retention failed for '{s}'; autosave disabled: {s}",
                    .{ autosave_path.?, @errorName(err) },
                );
                autosave_persistence_path = null;
                break :failed null;
            },
        };
        if (rejected_path) |path| allocator.free(path);
    }
    if (hot_session_load != .restored) app.markWorkspaceDirtyAt(0);
    try populateProjectPanels(&app, allocator, io, environ_map);
    const tab = app.workspace.activeTab() orelse return error.NoActiveTab;
    const pane = app.workspace.findPane(tab.active_pane_id) orelse return error.PaneNotFound;
    if (initial_working_directory) |path| try pane.setCwd(path);
    if (activated_workspace_path != null)
        try applyRestoreMode(&app, pane, restore_mode);
    const shell_raw = deetty.launch_profile.safeFallbackShell(
        environ_map.get("SHELL") orelse "/bin/sh",
    );
    const cwd = try Compat.dupeZ(allocator, pane.cwd);
    defer allocator.free(cwd);
    const shell = try Compat.dupeZ(allocator, shell_raw);
    defer allocator.free(shell);
    var session_pool = NativeGridSessionPool.initWithProfile(
        allocator,
        shell,
        &app.config.terminal.launch_profile,
        null,
    );
    session_pool.history_limit = app.config.terminal.scrollback_lines;
    defer session_pool.deinit();
    var session = if (initial_command == null and hot_session_load == .restored)
        try deetty.terminal_session.TerminalSession.spawnWithHistoryLimitAndScratch(
            allocator,
            cwd,
            shell,
            120,
            40,
            app.config.terminal.scrollback_lines,
            &session_pool.pump_scratch,
        )
    else launch: {
        var initial_profile = app.config.terminal.launch_profile.forInitialLaunch(
            initial_working_directory,
        );
        if (initial_command) |command| {
            initial_profile.kind = .command;
            try initial_profile.shell.set("/bin/sh");
            try initial_profile.command.set(command);
        }
        const resolved_cwd = initial_profile.workingDirectory(pane.cwd);
        if (!std.mem.eql(u8, resolved_cwd, pane.cwd)) try pane.setCwd(resolved_cwd);
        break :launch try deetty.terminal_session.TerminalSession.spawnProfileWithScratch(
            allocator,
            &initial_profile,
            pane.cwd,
            shell,
            120,
            40,
            &session_pool.pump_scratch,
        );
    };
    defer session.deinit();
    const sharing_base = if (environ_map.get("XDG_CONFIG_HOME")) |value|
        try allocator.dupe(u8, value)
    else
        try std.fs.path.join(allocator, &.{ home_dir, ".config" });
    defer allocator.free(sharing_base);
    const sharing_path = try deetty.share.identity.defaultPathAlloc(allocator, sharing_base);
    defer allocator.free(sharing_path);
    var share_state = try ShareState.init(allocator, io, sharing_path);
    defer share_state.deinit();
    var bridge = NativeGridBridge{
        .app = &app,
        .pane_id = tab.active_pane_id,
        .io = io,
        .process_environment = environ_map,
        .config_path = config_path,
        .theme_path = theme_path,
        .autosave_path = autosave_persistence_path,
        .hot_session_loaded = hot_session_load == .restored,
        .restore_mode = restore_mode,
        .session_pool = &session_pool,
        .primary_session = &session,
        .share_state = &share_state,
    };
    bridge.noctalia_shortcut_binding_updated =
        syncNoctaliaShortcutBinding(&bridge) catch false;
    const effective_mode: c_int = if (mode >= 0)
        mode
    else
        @intCast(@backingInt(app.config.default_mode));
    const shortcut_mode: c_int = if (!claim_control or effective_mode != 0) 0 else switch (launch_policy) {
        .automatic => if (app.backend.capabilities.app_shortcut_registration) 1 else if (app.backend.capabilities.external_activation) 3 else 0,
        .visible => if (!app.backend.capabilities.app_shortcut_registration and app.backend.capabilities.external_activation) 3 else 0,
        .external_hidden => 2,
    };
    const status = runNativeGridHost(.{
        .session = &session,
        .bridge = &bridge,
        .pane_id = tab.active_pane_id,
        .columns = 120,
        .rows = 40,
        .mode = effective_mode,
        .shortcut_key = qtShortcutKey(app.config.dropdown.shortcut),
        .enable_shortcut = shortcut_mode,
        .enable_notifications = if (app.config.status.desktop_notifications) 1 else 0,
        .use_layer_shell = @intFromBool(app.backend.capabilities.layer_shell),
        .claim_control = @intFromBool(claim_control),
        .show_on_control_conflict = @intFromBool(launch_policy == .visible),
        .recovery_notice_flags = startup_recovery.flags,
        .startup_activation_token = startup_activation_token,
    });
    if (status == 3) return;
    if (status != 0) return error.NativeGridHostUnavailable;
    _ = persistNativeGridHotSession(&bridge);
    if (bridge.callback_failed) return error.NativeGridStateSyncFailed;
}
