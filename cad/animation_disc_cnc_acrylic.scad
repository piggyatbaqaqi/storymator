// ============================================================================
// One-Piece CNC Animation Disc, 1/2" Clear Acrylic
// Variation on animation_disc_17_5in.scad (2-ply plywood + removable window).
// Units: Inches (scale by 25.4 if exporting STL for metric slicers/CAD)
// ============================================================================
//
// What changes from the plywood disc (operator, 2026-12-26):
//   * One piece of 1/2" unfrosted clear acrylic, CNC cut.
//   * No window: the whole disc is clear, so there is no cutout, no thinned
//     area, no removable acrylic, and none of its M3 screws or inserts.
//   * The step that drops into the desk hole is 16 3/8" across, and the
//     flange round it is 1 1/4" wide, which makes the disc 18 7/8" across.
//
// What carries over unchanged: the optical-centre origin, the honbay_0001
// peg bar channel and its M2 inserts, the grab holes, and the ChArUco
// target keep-outs.  Their measurements and reasons are recorded in
// animation_disc_17_5in.scad and are not repeated here.

$fn = 180;

// --- Primary Dimensions (Inches) ---
stock_thick       = 0.5;      // 1/2" clear cast acrylic
step_dia          = 16.375;   // 16 3/8": in a 16.5" desk hole, 1/16" play per side
flange_w          = 1.25;     // radial width of the flange that rests on the desk
outer_dia         = step_dia + 2 * flange_w;   // 18.875" = 18 7/8"
// ASSUMED: how far the step drops into the desk hole.  The plywood disc's
// 3/4" step was the full desk thickness; 1/2" stock cannot do that, so this
// takes half the stock and leaves a 1/4" flange.  Change to taste: deeper
// locates better in the hole, shallower leaves a stiffer flange.
step_depth        = 0.25;
flange_thick      = stock_thick - step_depth;
top_round_r       = 0.125;    // 1/8" round-over bit on the top outer edge

// --- 12F sheet & ACME peg bar (Inches) ---
// Same origin and numbers as animation_disc_17_5in.scad: the origin is the
// optical centre of the 12" x 9" image area, and the bar is south (-Y).
view_w            = 12.0;     // image area, for the layout ghost only
view_h            = 9.0;
sheet_w           = 12.5;
sheet_h           = 10.5;
image_lo          = 1.00;
image_hi          = 10.00;
optical_ctr       = (image_lo + image_hi) / 2;   // 5.50"
punch_offset      = 11 / 32;
peg_line_y        = -(optical_ctr - punch_offset);   // -5.15625"

bar_len           = 9.875;
bar_hole_from_end = 58.05 / 25.4;
bar_hole_sp       = bar_len - 2 * bar_hole_from_end;   // 134.7 mm
slot_len_clear    = 1.5 / 25.4;
slot_w_clear      = 0.3 / 25.4;
slot_len          = bar_len + slot_len_clear;   // 252.3 mm
slot_w            = 20.0 / 25.4 + slot_w_clear; // 20.3 mm
bar_thick         = 1.40 / 25.4;
slot_depth        = bar_thick;      // flush with the top face
slot_corner_r     = 1 / 8;          // 1/4" end mill
bar_corner_r      = 2.0 / 25.4;
slot_ctr_y        = peg_line_y;

// M2 x 6 mm x 4 mm OD knurled brass inserts, epoxied, as on the plywood disc.
// The plywood disc's whole acrylic window is now the disc, so the bar no
// longer has to come off for anything but a bar change; inserts are still
// better than tapping M2 into acrylic, whose fine threads strip.
bar_pilot_d       = 4.5 / 25.4;
bar_pilot_depth   = 6.5 / 25.4;     // below the channel floor
// The CNC cannot locate these better than the numbers it is given, and
// bar_hole_sp comes from a ruler length (+/- ~1 mm) less two caliper
// readings.  The epoxy float is only ~0.45 mm per side.  So by default the
// pockets are NOT cut: rout the channel, seat the bar, transfer-punch its
// holes and drill the pockets on the drill press.  Set true once the hole
// spacing has been measured centre to centre with calipers and entered in
// bar_hole_sp.
cut_bar_pockets   = false;

// --- Grab holes, for turning the disc (Inches) ---
// Through holes.  The plywood disc's finger-cup option needed 1/2" of depth,
// which is the whole stock here, and a clear disc has no light leak to stop.
grab_d            = 1.0;
grab_y            = [165.0 / 25.4, -175.0 / 25.4];   // N, S

// --- ChArUco target keep-outs (Inches): layout ghosts only, not cut ---
target_piece      = 53.5 / 25.4;
target_gap        = 3.0 / 25.4;
target_dx_ns      = 60.0 / 25.4;
show_layout       = false;

// --- Display Mode Selector ---
// 3D: "disc", "assembled_in_desk"
// 2D, one per CNC operation, for File > Export > DXF/SVG (F6 first):
//   "cut_profile"  through cuts: outer circle and grab holes
//   "cut_step"     bottom face, pocket step_depth deep: the ring outside step_dia
//   "cut_channel"  top face, pocket slot_depth deep: the peg bar channel
//   "cut_pockets"  top face, from the channel floor, bar_pilot_depth deep
view_mode         = "disc";

// --- Animated camera (View > Animate); see animation_disc_17_5in.scad ---
animate_camera    = true;
cam_dist          = 30.0;
cam_low           = -20.0;
cam_high          = 45.0;
cam_aim_z         = 0.25;
cam_az            = 0;

cam_z             = cam_low + (cam_high - cam_low) * (1 - cos(360 * $t)) / 2;
cam_rise          = cam_z - cam_aim_z;
$vpt = [0, 0, cam_aim_z];
$vpr = animate_camera ? [atan2(cam_dist, cam_rise), 0, cam_az] : [60, 0, cam_az];
$vpd = animate_camera ? sqrt(cam_dist * cam_dist + cam_rise * cam_rise) : 60;

// ============================================================================
// 2D outlines (shared by the 3D model and the CNC layers)
// ============================================================================

module rounded_rect_2d(w, h, r) {
    offset(r = r)
        square([w - 2*r, h - 2*r], center = true);
}

module channel_2d() {
    translate([0, slot_ctr_y]) rounded_rect_2d(slot_len, slot_w, slot_corner_r);
}

module bar_pockets_2d() {
    for (sx = [-1, 1])
        translate([sx * bar_hole_sp / 2, peg_line_y])
            circle(d = bar_pilot_d, $fn = 32);
}

module grab_holes_2d() {
    for (gy = grab_y) translate([0, gy]) circle(d = grab_d, $fn = 96);
}

module profile_2d() {
    difference() {
        circle(d = outer_dia);
        grab_holes_2d();
    }
}

module step_ring_2d() {
    difference() {
        circle(d = outer_dia + 0.5);   // past the edge, so the cutter clears it
        circle(d = step_dia);
    }
}

// ============================================================================
// The disc
// ============================================================================

module part_disc() {
    color([0.75, 0.92, 1.0, 0.55])
    difference() {
        // Step below, flange above it, 1/8" round-over on the top edge.
        rotate_extrude(convexity = 10) {
            union() {
                square([step_dia / 2, stock_thick - top_round_r]);
                square([outer_dia / 2 - top_round_r, stock_thick]);
                translate([0, step_depth])
                    square([outer_dia / 2, flange_thick - top_round_r]);
                translate([outer_dia / 2 - top_round_r, stock_thick - top_round_r])
                    circle(r = top_round_r);
            }
        }

        // Peg bar channel
        translate([0, 0, stock_thick - slot_depth])
            linear_extrude(height = slot_depth + 0.05) channel_2d();

        // Bar insert pockets, from the channel floor
        if (cut_bar_pockets)
            translate([0, 0, stock_thick - slot_depth - bar_pilot_depth])
                linear_extrude(height = bar_pilot_depth + 0.05) bar_pockets_2d();

        // Grab holes, through
        translate([0, 0, -0.05])
            linear_extrude(height = stock_thick + 0.1) grab_holes_2d();
    }
}

// Derived layout, in disc coordinates (origin = optical centre).
sheet_far_y   = peg_line_y - punch_offset + sheet_h;   // +5.00"
sheet_edge_y  = peg_line_y - punch_offset;             // -5.50"
slot_lo_y     = slot_ctr_y - slot_w / 2;
slot_hi_y     = slot_ctr_y + slot_w / 2;
target_centres = [
    [ target_dx_ns, sheet_far_y + target_gap + target_piece / 2],      // N
    [ sheet_w / 2 + target_gap + target_piece / 2, 0],                 // E
    [-target_dx_ns, slot_lo_y - target_gap - target_piece / 2],        // S
    [-(sheet_w / 2 + target_gap + target_piece / 2), 0],               // W
];

module layout_ghosts(z) {
    translate([0, 0, z + 0.01]) {
        color([1, 1, 1, 0.35])
            translate([-sheet_w / 2, sheet_edge_y, 0])
                cube([sheet_w, sheet_h, 0.005]);
        color([0.2, 0.6, 1.0, 0.35])
            translate([-view_w / 2, -view_h / 2, 0.005])
                cube([view_w, view_h, 0.005]);
        for (c = target_centres)
            color([0.1, 0.1, 0.1, 0.6])
                translate([c[0] - target_piece / 2, c[1] - target_piece / 2, 0])
                    cube([target_piece, target_piece, 0.01]);
    }
}

// Reference section of the 3/4" desk top with its 16 1/2" hole.  The disc's
// flange rests on the desk, so the desk top is at z = step_depth.
module part_desk_section() {
    desk_thick = 0.7585;
    desk_hole_dia = 16.5;
    color([0.45, 0.48, 0.52, 0.35])
    translate([0, 0, step_depth - desk_thick])
    difference() {
        translate([-11, -11, 0]) cube([22, 22, desk_thick]);
        translate([0, 0, -0.05]) cylinder(d = desk_hole_dia, h = desk_thick + 0.1);
    }
}

// ============================================================================
// Clearance checks
// ============================================================================

assert(abs((outer_dia - step_dia) / 2 - flange_w) < 1e-6, "Flange width mismatch");
assert(step_depth > 0 && flange_thick >= 0.25 - 1e-6,
       str("Flange is ", flange_thick, " in thick; keep at least 1/4 in"));
assert(flange_thick > top_round_r, "Round-over is deeper than the flange");
assert(stock_thick - slot_depth - (cut_bar_pockets ? bar_pilot_depth : 0) > 3 / 25.4,
       "Under 3 mm of acrylic below the bar pockets");
assert(abs((image_hi - image_lo) - view_h) < 1e-6, "Image area is not the window height");
assert(abs((sheet_edge_y - slot_lo_y) - 1 / 32) < 0.04,
       str("Bar overhangs the punched edge by ", sheet_edge_y - slot_lo_y, " in"));
bar_corner_gap = slot_corner_r - bar_corner_r
                 - norm([(slot_len - bar_len) / 2 - (slot_corner_r - bar_corner_r),
                         (slot_w - 20.0 / 25.4) / 2 - (slot_corner_r - bar_corner_r)]);
assert(bar_corner_gap >= 0,
       str("Bar's corners foul the channel's by ", -bar_corner_gap * 25.4, " mm"));
assert(bar_len / 2 > (102.722 + 12.75 / 2) / 25.4, "Bar is shorter than its own rect pegs");
// The channel is cut from the top at full stock thickness, so it must stay
// inside the step, where nothing has been taken off the bottom.
assert(norm([slot_len / 2, slot_lo_y]) < step_dia / 2 - 0.25,
       "Channel corner is too close to the step");

function sq_dist(p, c, half) =
    norm([max(abs(p[0] - c[0]) - half, 0), max(abs(p[1] - c[1]) - half, 0)]);
for (gy = grab_y) {
    assert(abs(gy) + grab_d / 2 < step_dia / 2 - 0.25,
           str("Grab hole at y=", gy, " reaches the step"));
    assert(gy > 0 ? gy - grab_d / 2 > sheet_far_y + 0.5
                  : gy + grab_d / 2 < slot_lo_y - 0.5,
           str("Grab hole at y=", gy, " is within 1/2 in of the paper or bar"));
    for (c = target_centres)
        assert(sq_dist([0, gy], c, target_piece / 2) - grab_d / 2 > 0.5,
               str("Grab hole at y=", gy, " is within 1/2 in of a target"));
}
for (c = target_centres) {
    far = max([for (sx = [-1, 1], sy = [-1, 1])
               norm([c[0] + sx * target_piece / 2, c[1] + sy * target_piece / 2])]);
    assert(far < outer_dia / 2 - top_round_r,
           str("Target at ", c, " runs onto the round-over"));
}

// ============================================================================
// Render Dispatcher
// ============================================================================
if (view_mode == "disc") {
    part_disc();
    if (show_layout) layout_ghosts(stock_thick);
} else if (view_mode == "assembled_in_desk") {
    part_disc();
    part_desk_section();
    if (show_layout) layout_ghosts(stock_thick);
} else if (view_mode == "cut_profile") {
    profile_2d();
} else if (view_mode == "cut_step") {
    step_ring_2d();
} else if (view_mode == "cut_channel") {
    channel_2d();
} else if (view_mode == "cut_pockets") {
    bar_pockets_2d();
}
