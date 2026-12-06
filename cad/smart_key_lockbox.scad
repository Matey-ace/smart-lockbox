/* SMART KEY LOCKBOX / BAROQUE EDITION
   Millimeters. Closed coordinates: X left to right, Y front to hinge, Z up.
   OpenSCAD 2021.01+. No external libraries or assets.
   With both sets of leads unplugged, lift the ESP32 rear short edge
   through the rear shoulder opening. For the Hall PCB, raise the front
   edge, then move the pitched board about 2.75 mm toward the front.
   For the servo, set the measured axial travel with shoulder fasteners
   so the body bearings can engage before an ear reaches its retention stop.
   Secure the extension splice inside the previewed parking envelope.
   Lift the inner cover nearly vertically by its two finger recesses.
   Print the lid with its decoration facing up and support under the lid. */

/* [Envelope and clearances] */
length = 108;  // [106:0.5:108]
width = 67.7;
height = 45;
fit_lid = 0.30;
fit_part = 0.70;
lip_fit = 0.50;
wall = 3.6;
floor = 3.2;
lid_thickness = 3.2;
body_left = 8.2;
corner_r = 2.8;
bed_chamfer = 0.45;
rear_shoulder_z = 34.8;
hinge_r = 3.3;
hinge_inset = 0.55;  // Axis offset behind the lid seam.
hinge_z_from_rim = -0.25;
hinge_knuckles = [14,13,13,13,14];
hinge_pin = 2.65;  // For a nominal diameter 2.0 captured metal pin.
hinge_head = [4.15,2.2];
hinge_axial_fit = 0.55;
hinge_radial_fit = 0.48;
hinge_liner = 1.80;
lip_t = 1.80;
lip_drop = 4.3;
elec_lip_drop = 1.70; // Stepped above electronics bay so cover seals wall-to-wall.
partition_x = 46.2;
partition_t = 3.1;
partition_top_gap = 4.075;
key_envelope = [34,60,26];

/* [Power module] */
power_size = [30,42.2,11.4];  // Upper as-purchased battery plus PCB envelope.
power_floor = 2.65;
power_rise = 0.35;
power_installed_h = 36;
power_usb_xz = [15,12.7];   // Midpoint of the measured 12.4-13.0 range.
power_usb_hole = [13.5,8];
power_usb_relief = [18.5,10.5];
power_usb_relief_depth = 2.25;
power_ph_width = 7;
power_ph_travel = 10;
power_ph_z = [7.8,19.5];     // Includes the outward bend.
power_ph_corner = "right"; // [right,left]
power_stop_t = 1.25;
power_y_fit = 0.54;
power_stop_back_w = 4.25;
usb_hood_t = 1.6;
usb_hood_y = 3.72;
enable_power_button = false;
power_button_xy = [2.3,21];  // XY offset from the power module origin.
power_button_d = 2.5;

/* [ESP32-C3 inverted cradle] */
esp_board = [18,22.5,1.6];   // Long axis along Y.
esp_xy = [51.35,40];
esp_rise = 4.8;
esp_fit = 0.55;
esp_pin = 8.5;
esp_face_height = 3.3;
dupont_length = 14;
esp_pin_engagement = 5.5;
esp_wire_bend = 4.6;
esp_finger_gap = 11;
esp_rail_w = 1.25;
esp_contact = 1.45;
esp_end_extra = 1.55;
esp_usb_width = 9.2;
esp_service_relief_h = 33.0;
esp_service_relief_w = 9.74;
esp_service_front_x_clear = 0.45;
esp_service_high_y = 38.95;
esp_service_low_top = 15.90;
esp_rear_service = [58.55,37.0,1.5,5.9]; // Y, Z, width along Y, height.
hinge_service_web = 1.48;
esp_corner_h = 2.05;
esp_solder_sink = 1.1;
esp_front_pad = 0.82;
esp_rear_pad = 1.32;

/* [KY-035 and magnet] */
hall_board = [18.9,14.7,1.6];
hall_y = 48.4;
hall_wall_setback = 1.4;
hall_chip_ext = 4.2;
hall_chip_xy = [21,7.35];   // Chip center from PCB left/front edges.
hall_chip_top = 3;
hall_pin_length = 6;
hall_clear_after_pin = 21.5;
hall_plug_width = 8.2;
hall_wire_z = [-0.5,4.3];  // Relative to PCB underside.
hall_front_locator_h = 0.36;
hall_gap = 4.65;            // Chip top to magnet face; field passes through the solid cover.
magnet = [6,3];
magnet_socket = [6.7,3.35]; // Magnet sits fully recessed in the boss.
magnet_boss_drop = 1.70;    // Boss stays above the cover, so the cover needs no magnet hole.
magnet_boss_d = 10.2;
magnet_glue = 0.08;
magnet_rear_runout = [8.15,0.85,1.4];

/* [Servo and lock] */
lock_xy_full = [64.5,18];  // Shaft in closed world XY at length = 108.
lock_compact_shift = 0.85;
servo_size = [22.8,12.2,28.5];
servo_case_h = 26.55;
servo_spline_d = 4.8;
servo_ear_span = 32.5;
servo_pivot_offset = 5.3;
servo_pitch = 27.5;
servo_ear_z = 18.5;
servo_rise = 0.55;
servo_ear_t = 1.85;
servo_axial_play = [1.2,1.35];
servo_pilot = 1.7;
servo_post_d = 5.05;
servo_end_fit = 0.30;
servo_wire_width = 9.6;
servo_wire_height = 8;
servo_wire_crown = 3.0;
servo_splice_size = [8.2,28,4.0];
servo_splice_from_power = [6.3,14,21]; // X offset from power board, absolute Y and Z.
servo_portal_t = 1.6;
servo_guide_t = 1.1;
horn_l = 14.5;
horn_w = 5.4;
horn_hub = 7.6;
horn_leaf_above = [26.8,27.3];
horn_fit_z = 0.6;
horn_t = 2.5;
horn_screw_d = 5.2;
horn_screw_h = 1.60;
tongue_left = 18.0;
tongue_right = 8.2;
tongue_y = -12.90;
tongue_t = 4.6;
tongue_drop = 16.0;
tongue_root_r = 1.75;
tongue_tip_chamfer = [2.55,7.7];
lock_window = [11,6.2];
guide_fit = 0.6;
guide_t = 3.2;
guide_y = -12.60;
guide_depth = 5.30;
guide_rear_t = 2.8;
guide_rear_y = -9.6;
guide_top_drop = 1.85;
receiver_y = [-14.70,-13.25];
rear_bearing_y = [-7.98,-6.43];
rear_bearing_roof = 3.35;
receiver_w = 22;
receiver_root = -16.5;
receiver_roof = 3.3;
cover_horn_stop_x = [58.35,61.20];
cover_horn_stop_y_half = 4.35;

/* [Removable electronics cover] */
cover_z = 37.75;
cover_t = 2.00;
power_cover_z = 39.55;
power_cover_t = 1.93;
cover_wall_gap = 0.50;
cover_back_wall_gap = 0.36;
cover_edge_gap = 0.40;
cover_xy_fit = 0.30;
cover_corner_r = 0.85;
cover_latch_fit = 0.60;
cover_latch_front_allowance = 0.57;
cover_notch_y = 42.55;
cover_notch_d = 8.2;
cover_left_notch_d = 7.2;
cover_right_notch_shift = 1.25;
cover_snap_y = [56.30,48.35];  // In-plane flexure, anchor then free end.
cover_snap_beam = 2.15;
cover_snap_slot = 1.25;
cover_snap_overlap = 0.20;
// Cover-only snug-fit tuning (keeps body/lid bit-for-bit compatible with already-printed parts).
cover_right_expand = 0.32;    // Right edge 103.90 -> 104.22 (0.18 mm gap to 104.40 ABS wall)
cover_front_expand = 0.27;    // Front edge 4.05 -> 3.78 (0.18 mm gap to 3.60 ABS wall)
cover_rear_expand  = 0.20;    // Rear edge 59.89 -> 60.09 (0.16 mm clear of 60.25 rim)
cover_key_fit      = 0.12;    // Tighter keyway clearance (was 0.30 mm) around existing ABS posts
cover_snap_tab_ext = 0.24;    // Catch tab extends left to X=48.48 -> 0.44 mm total hook under ABS detent (48.92)
cover_crush_rib    = 0.20;    // Smooth 0.20 mm friction nubs peaking at line-to-line (104.42 / 3.58)
cover_right_key_y = 49.2;
cover_press_xy = [[66.9,12],[88,52],[62.5,18]];
cover_press_d = 5.2;
cover_press_gap = 0.30;
cover_etch_depth = 0.40;
cover_etch_stroke = 0.78;
cover_etch_inset = [1.4,3.2];
cover_etch_latch_gap = 1.06;
cover_left_ledge_w = 1.43;
cover_aft_ledge_w = 1.13;
right_lip_rear_ease = [12,57.55]; // X distance from right wall, start Y.

/* [Baroque relief and bow] */
enable_filigree = true;
enable_cover_etch = false;
enable_peek_window = false;
panel_depth = 0.75;
relief_height = 0.65;
filigree_stroke = 0.80;
bead_d = 1.00;
bead_pitch = 2.45;
lid_panel_margin = [5.5,5.8];
belt_z = 25.2;
belt_height = 15.4;
belt_edge = 5.0;
port_ornament_gap = 1.35;
peek_size = [18.8,22.2];
peek_depth = 1.2;
peek_pad_drop = 1.0;
bow_y = 34;
bow_z = 17.6;
bow_h = 7.2;
bow_hole = 5.5;
bow_hole_x = 4.55;
bow_half_span = 10.3;

/* [View and export] */
view = "print";  // [print,closed,open]
open_angle = 105;
show_hardware = false;
lid_print_upright = false; // Flat, decorated face up. Support the inside.
print_gap = 12;
$fn = 48;

/* [Hidden] */
e = 0.025;
lid_z = height-lid_thickness;
rim = lid_z-fit_lid;
hinge_y = width-hinge_r;
hinge_z = rim+hinge_z_from_rim;
seam_y = hinge_y-hinge_inset;
hinge_total = sum5(hinge_knuckles)+4*hinge_axial_fit;
hinge_start = (body_left+length-hinge_total)/2;
lip_z = lid_z-lip_drop;
elec_lip_z = lid_z-elec_lip_drop;
lip_inset = wall+lip_fit;
partition_z = lid_z-partition_top_gap;
partition_right = partition_x+partition_t;
key_origin = [body_left+wall+0.20,(width-key_envelope[1])/2,floor];
power_xy = [length-wall-fit_part-power_size[0],wall+fit_part];
power_z = power_floor+power_rise;
usb_center = [power_xy[0]+power_usb_xz[0],power_z+power_usb_xz[1]];
button_center = power_xy+power_button_xy;
power_back = power_xy[1]+power_size[1];
ph_x = power_xy[0]+(power_ph_corner=="right" ? power_size[0]-power_ph_width : 0);
esp_z = floor+esp_rise;
esp_top = esp_z+esp_board[2];
esp_wire_top = esp_top+esp_pin+dupont_length-esp_pin_engagement+esp_wire_bend;
hall_xy = [length-wall-fit_part-hall_chip_ext-hall_board[0]-hall_wall_setback,hall_y];
magnet_z = lid_z-magnet_boss_drop-(magnet[1]-magnet_socket[1])-magnet_glue;
hall_z = magnet_z-hall_gap-hall_chip_top;
magnet_xy = hall_xy+hall_chip_xy;
hall_axis_y = hall_xy[1]+hall_chip_xy[1];
hall_travel = hall_pin_length+hall_clear_after_pin;
lock_xy = [lock_xy_full[0]-lock_compact_shift*(108-length)/2,lock_xy_full[1]];
horn_stop_x = cover_horn_stop_x+[lock_xy[0]-lock_xy_full[0],lock_xy[0]-lock_xy_full[0]];
servo_x = -servo_pivot_offset;
servo_z = floor+servo_rise;
servo_seat = servo_z+servo_ear_z;
horn_low = servo_z+horn_leaf_above[0];
horn_high = servo_z+horn_leaf_above[1];
horn_z = (horn_low+horn_high)/2;
horn_pass_z = horn_low-horn_fit_z;
bearing_z = horn_high+horn_t+horn_fit_z;
lock_window_z = horn_z+horn_t/2;
window_z = lock_window_z-lock_window[1]/2;
tongue_z = lid_z-tongue_drop;
medallion_xy = [body_left+(partition_x-body_left)/2, seam_y/2];
c_top = cover_z+cover_t;
c_x0 = partition_right-0.58;
c_x1 = length-wall-cover_wall_gap;
c_y0 = wall+0.45;
c_y1 = seam_y-wall-cover_back_wall_gap;
c_step_x = power_xy[0]-1.64;
c_step_y = power_back+1.72;
power_cover_top = power_cover_z+power_cover_t;
c_front_key = [partition_right-0.78,c_y0+2.7];
c_key_post = [1.55,2.0];
c_right_key_inset = 0.76;
c_latch_x = lock_xy[0]+tongue_y-cover_latch_fit-cover_xy_fit;
c_latch_y = lock_xy[1]-tongue_right-cover_latch_fit-cover_xy_fit-cover_latch_front_allowance;
c_latch_w = tongue_t+2*(cover_latch_fit+cover_xy_fit);
c_latch_l = tongue_left+tongue_right+2*(cover_latch_fit+cover_xy_fit)+cover_latch_front_allowance;
c_latch_flare = max(0,tongue_root_r-(lid_z-c_top));
c_latch_front = lock_xy[1]-tongue_right;
c_latch_chamfer_runout = max(
    norm([hinge_y-c_latch_front,hinge_z-tongue_z-tongue_tip_chamfer[1]]),
    norm([hinge_y-c_latch_front-tongue_tip_chamfer[0],hinge_z-tongue_z])
) - (hinge_y-c_latch_front);
c_front_pier = (lock_xy[0]+servo_size[1]/2+power_xy[0])/2;
c_front_pier_w = 1.50;
hinge_liner_r = hinge_r+hinge_radial_fit+hinge_liner;
c_press_z = c_top+cover_press_gap;
power_wire_top = power_z+power_installed_h;
hall_wire_top = hall_z+hall_wire_z[1];

function sum5(a) = a[0]+a[1]+a[2]+a[3]+a[4];
function knuckle_x(i) = i==0 ? hinge_start : knuckle_x(i-1)+hinge_knuckles[i-1]+hinge_axial_fit;
function back_at(z) = z<=rear_shoulder_z ? width : width-(width-seam_y)*(z-rear_shoulder_z)/(rim-rear_shoulder_z);
module box(p,s) { translate(p) cube(s); }

module rr(w,h,r) {
    translate([r,r]) offset(r=r) square([w-2*r,h-2*r]);
}
module centered_rr(w,h,r) { translate([-w/2,-h/2]) rr(w,h,r); }

module shell_section(x0,y0,x1,y1,z,r) {
    translate([x0,y0,z]) linear_extrude(e) rr(x1-x0,y1-y0,r);
}

module shell_blank() {
    hull() {
        shell_section(body_left+bed_chamfer,bed_chamfer,length-bed_chamfer,
            width-bed_chamfer,0,corner_r-bed_chamfer);
        shell_section(body_left,0,length,width,bed_chamfer,corner_r);
        shell_section(body_left,0,length,width,rear_shoulder_z-e,corner_r);
    }
    hull() {
        shell_section(body_left,0,length,width,rear_shoulder_z-e,corner_r);
        shell_section(body_left,0,length,seam_y,rim-e,corner_r);
    }
}
module shell_cavity() {
    hull() {
        shell_section(body_left+wall,wall,length-wall,width-wall,floor,0.65);
        shell_section(body_left+wall,wall,length-wall,width-wall,rear_shoulder_z-e,0.65);
    }
    hull() {
        shell_section(body_left+wall,wall,length-wall,width-wall,rear_shoulder_z-e,0.65);
        shell_section(body_left+wall,wall,length-wall,seam_y-wall,rim+e,0.65);
    }
}
module lid_blank() {
    hull() {
        shell_section(body_left,0,length,seam_y,lid_z,corner_r);
        shell_section(body_left,0,length,seam_y,height-bed_chamfer-e,corner_r);
        shell_section(body_left+bed_chamfer,bed_chamfer,length-bed_chamfer,
            seam_y-bed_chamfer,height-e,corner_r-bed_chamfer);
    }
}
module prism_x(x,n) {
    multmatrix([[0,0,1,x],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
        linear_extrude(n,convexity=8) children();
}
module prism_y(y,n) {
    multmatrix([[1,0,0,0],[0,0,1,y],[0,1,0,0],[0,0,0,1]])
        linear_extrude(n,convexity=8) children();
}
module hinge_disk(x,n,r) {
    prism_x(x,n) translate([hinge_y,hinge_z]) circle(r=r);
}
module hinge_set(lid_side=false) {
    for (i=lid_side ? [1,3] : [0,2,4]) {
        x=knuckle_x(i); n=hinge_knuckles[i];
        hull() {
            hinge_disk(x,n,hinge_r);
            if (lid_side)
                box([x,seam_y-2.1,lid_z+0.15],[n,1.75,lid_thickness-0.15-e]);
            else {
                low=rear_shoulder_z+0.4;
                high=hinge_z-0.65;
                box([x,back_at(low)-1.65,low],[n,1.52,e]);
                box([x,back_at(high)-1.65,high],[n,1.52,e]);
            }
        }
    }
}
module hinge_void(lid_side=false) {
    for (i=lid_side ? [0,2,4] : [1,3])
        hinge_disk(knuckle_x(i)-hinge_axial_fit+0.045,
            hinge_knuckles[i]+2*(hinge_axial_fit-0.045),hinge_r+hinge_radial_fit);
    prism_x(hinge_start-e,hinge_total+2*e)
        translate([hinge_y,hinge_z]) scale([1,lid_side ? -1 : 1]) union() {
            r=hinge_pin/2;
            circle(r=r);
            polygon([[-r/sqrt(2),r/sqrt(2)],[0,r*sqrt(2)],[r/sqrt(2),r/sqrt(2)]]);
        }
    if (!lid_side) for (x=[hinge_start-e,hinge_start+hinge_total-hinge_head[1]])
        hinge_disk(x,hinge_head[1]+e,hinge_head[0]/2);
}
module hinge_lining_volume(r, ax) {
    for (i=[1,3])
        hinge_disk(knuckle_x(i)-ax,hinge_knuckles[i]+2*ax,r);
}
module hinge_rear_lining() {
    intersection() {
        shell_blank();
        union() {
            hinge_lining_volume(hinge_liner_r,hinge_liner+hinge_axial_fit);
            // Tangent at 45 degrees to the lower inboard quadrant.
            join_y=hinge_y-hinge_liner_r/sqrt(2);
            join_z=hinge_z-hinge_liner_r/sqrt(2);
            run=min(width-join_y-0.55,4.0);
            for (i=[1,3])
                prism_x(knuckle_x(i)-hinge_liner-hinge_axial_fit,hinge_knuckles[i]+2*(hinge_liner+hinge_axial_fit))
                    polygon([[join_y+run,join_z-run],[width,join_z-run],
                             [width,join_z+e],[join_y,join_z+e]]);
        }
    }
}
module bow_shape() {
    translate([0,bow_y]) polygon([
        [0,-1.65],[0.4,-3.85],[1.6,-5.25],[3.15,-6.0],[5.2,-6.25],
        [7.0,-7.35],[8.15,-bow_half_span],[9.2,-bow_half_span],
        [9.45,bow_half_span],[8.15,bow_half_span],[7.0,7.35],[5.2,6.25],
        [3.15,6.0],[1.6,5.25],[0.4,3.85],[0,1.65]]);
}
module bow() {
    difference() {
        union() {
            translate([0,0,bow_z-e]) linear_extrude(bow_h+e) bow_shape();
            hull() {
                translate([0,0,bow_z-e]) linear_extrude(2*e) bow_shape();
                box([body_left-e,bow_y-bow_half_span+1,bow_z-body_left-0.4],
                    [1.25,2*(bow_half_span-1),2*e]);
            }
        }
        translate([bow_hole_x,bow_y,bow_z-body_left-1])
            cylinder(d=bow_hole,h=bow_h+body_left+2);
    }
}
module partition() {
    hull() {
        box([partition_x,wall-e,floor-e],[partition_t,width-2*wall+2*e,e*2]);
        box([partition_x,wall-e,rear_shoulder_z-e],[partition_t,width-2*wall+2*e,2*e]);
    }
    hull() {
        box([partition_x,wall-e,rear_shoulder_z-e],[partition_t,width-2*wall+2*e,2*e]);
        box([partition_x,wall-e,partition_z-e],
            [partition_t,back_at(partition_z)-2*wall+e,2*e]);
    }
}
module power_floor_well() {
    box([power_xy[0]-0.48,power_xy[1]-0.46,power_floor],
        [power_size[0]+0.93,power_size[1]+0.99,floor-power_floor+e]);
}
module power_mount() {
    x=power_xy[0]; y=power_xy[1]; w=power_size[0]; d=power_size[1];
    for (yy=[y+1,y+d-4]) box([x+1,yy,power_floor-e],[w-2,2,power_rise+e]);
    for (xx=[x-fit_part-power_stop_t,x+w+fit_part],yy=[y+5,y+d-10])
        box([xx,yy,power_floor-e],[power_stop_t,3.8,power_rise+2.6+e]);
    for (xx=[x+0.4,x+w-3.9])
        box([xx,y-power_y_fit-power_stop_t,power_floor-e],
            [3.5,power_stop_t,power_rise+2.6+e]);
    box([x+(w-power_stop_back_w)/2,power_back+power_y_fit,power_floor-e],
        [power_stop_back_w,power_stop_t,power_rise+2.15+e]);
}
module usb_probe_hood() {
    r=power_usb_hole[0]/2+0.95;
    z=usb_center[1]+power_usb_hole[1]/2+0.30;
    prism_x(usb_center[0]-r,2*r) polygon([
        [wall-e,z-0.15],[wall+0.03,z-0.15],[usb_hood_y,z+usb_hood_y-wall],
        [usb_hood_y,z+usb_hood_t],[wall-e,z+usb_hood_t]]);
}
module power_probe_partition() {
    w=c_front_pier_w;
    x=c_front_pier-w/2;
    difference() {
        box([x,wall-e,floor-e],[w,power_back-2.8-wall+e,cover_z-floor-0.055+e]);
        // Two open wire-retention notches for a removable insulating tie.
        for (y=[32.5,40.5])
            box([x-e,y,cover_z-2.7],[w+2*e,2.25,3.0]);
    }
}
module esp_mount() {
    x=esp_xy[0]; y=esp_xy[1]; w=esp_board[0]; d=esp_board[1];
    side=esp_fit+esp_rail_w;
    for (xx=[x-side,x+w-esp_contact]) {
        box([xx,y,floor-e],[side+esp_contact,d,esp_z-floor-esp_solder_sink+e]);
        box([xx,y,esp_z-esp_solder_sink-e],[side+esp_contact,esp_front_pad,esp_solder_sink+e]);
        box([xx,y+d-esp_rear_pad,esp_z-esp_solder_sink-e],
            [side+esp_contact,esp_rear_pad,esp_solder_sink+e]);
    }
    for (xx=[x-side,x+w+esp_fit],yy=[y,y+d-4.3])
        box([xx,yy,floor-e],[esp_rail_w,4.3,esp_z-floor+esp_corner_h+e]);
    for (xx=[x+0.48,x+w-2.48],yy=[y-esp_fit-esp_rail_w,y+d+esp_fit])
        box([xx,yy,floor-e],[2.0,esp_rail_w,esp_z-floor+esp_corner_h+e]);
}
module esp_end_relief() {
    x=esp_xy[0]+(esp_board[0]-esp_usb_width)/2;
    sx=esp_xy[0]+(esp_board[0]-esp_service_relief_w)/2;
    xx=sx-esp_service_front_x_clear;
    yy=esp_xy[1]-esp_end_extra+0.1;
    zz=esp_z-esp_face_height-2*e;
    box([xx,yy,zz],[esp_service_relief_w+esp_service_front_x_clear,
        esp_end_extra-0.05,esp_service_low_top-zz]);
    box([xx,esp_service_high_y,esp_service_low_top-e],[esp_service_relief_w+esp_service_front_x_clear,
        yy+esp_end_extra-0.05-esp_service_high_y,zz+esp_service_relief_h-esp_service_low_top+e]);
    box([x,esp_xy[1]+esp_board[1]-e,esp_z-esp_face_height-e],
        [esp_usb_width,esp_end_extra+e,esp_face_height+2*e]);
    difference() {
        box([sx,esp_rear_service[0],esp_rear_service[1]],
            [esp_service_relief_w,esp_rear_service[2],esp_rear_service[3]]);
        hinge_disk(sx-e,esp_service_relief_w+2*e,hinge_r+hinge_radial_fit+hinge_service_web);
    }
}
module hall_mount() {
    x=hall_xy[0]; y=hall_xy[1]; w=hall_board[0]; d=hall_board[1];
    for (yy=[y+0.6,y+d-2.5]) {
        box([x+1.5,yy,floor-e],[3.2,1.85,hall_z-floor+e]);
        prism_y(yy,1.85) polygon([
            [length-wall+e,hall_z-7.55],[length-wall+0.7,hall_z-7.55],
            [length-wall+0.7,hall_z],[x+w-1.45,hall_z]]);
    }
    for (yy=[y-fit_part-1.0,y+d+fit_part]) {
        // Printable buttresses join the PCB edge guides to their reinforced seats.
        a=min(yy,yy<y ? y+1.25 : y+d-1.2);
        b=max(yy+1.0,yy<y ? y+1.25 : y+d-1.2);
        box([x+1.5,a,floor-e],[3.2,b-a,hall_z-floor+e]);
        hh=yy<y ? hall_front_locator_h : hall_board[2]+0.9;
        box([x+1.5,yy,hall_z-e],[3.2,1.0,hh+e]);
    }
    // End locators are on the lateral corners, outside the center pins and chip.
    box([x-fit_part-1.0,y+0.6,hall_z-0.9],[1.0,2.0,3.4]);
    box([x+1.5,y+0.6,floor-e],[2.6,2.0,hall_z-floor+e]);
    prism_y(y+0.6,2.0) polygon([
        [x+1.9,hall_z-4.35],[x+2.4,hall_z-4.35],[x+2.4,hall_z-0.46],
        [x-fit_part-1.0,hall_z-0.46],[x-fit_part-1.0,hall_z-0.9]]);
    box([x+w+fit_part,y+0.6,hall_z-0.8],
        [length-wall+0.6-x-w-fit_part,1.85,3.25]);
}

module lock_frame() { translate([lock_xy[0],lock_xy[1],0]) rotate([0,0,-90]) children(); }
module pilot(p,z,d,h) { translate([p[0],p[1],z-h]) cylinder(d=d,h=h+e); }
module horn_profile() {
    union() {
        translate([0,-horn_w/2]) square([horn_l,horn_w]);
        circle(d=horn_hub);
    }
}
module horn_sweep(z0,z1) {
    translate([0,0,z0]) linear_extrude(z1-z0,convexity=6)
        offset(delta=fit_lid+0.07) union()
            for (a=[180:5:265]) hull() { rotate(a) horn_profile(); rotate(a+5) horn_profile(); }
}
module servo_mount() {
    x0=servo_x-servo_size[0]/2; y0=-servo_size[1]/2;
    difference() {
        union() {
            for (s=[-1,1]) translate([servo_x+s*servo_pitch/2,0,floor-e])
                cylinder(d=servo_post_d,h=servo_seat-floor+e);
            box([servo_x+servo_pitch/2-servo_post_d/2,-servo_wire_width/2-servo_portal_t,floor-e],
                [servo_post_d,servo_wire_width+2*servo_portal_t,servo_seat-floor-1.35+e]);
            for (xx=[x0+2,x0+servo_size[0]-6], yy=[y0-fit_part-servo_guide_t,-y0+fit_part])
                box([xx,yy,floor-e],[4,servo_guide_t,3.1]);
            box([x0-fit_part-servo_guide_t,-3,floor-e],[servo_guide_t,6,3.1]);
        }
        for (s=[-1,1]) pilot([servo_x+s*servo_pitch/2,0],servo_seat,servo_pilot,6);
        box([x0-servo_end_fit,y0-fit_part,servo_z-e],
            [servo_size[0]+2*servo_end_fit,servo_size[1]+2*fit_part,servo_size[2]+2*fit_part]);
    }
}
module servo_wire_void() {
    r=servo_wire_width/2;
    z=floor+e;
    h=servo_wire_height;
    c=servo_wire_crown;
    prism_x(servo_x+servo_size[0]/2-1,8.8) polygon([
        [-r,z],[r,z],[r,z+h],[r-c,z+h+c],[-r+c,z+h+c],[-r,z+h]]);
}
module latch_body() {
    lx=-tongue_left-guide_fit-guide_rear_t;
    rx=tongue_right+guide_fit+c_latch_chamfer_runout;
    h=min(rim-guide_top_drop,cover_z-0.15)-floor+e;
    rear_edge=max(guide_rear_y,55.10-lock_xy[0]);
    difference() {
        union() {
            box([lx,rear_edge,floor-e],
                [guide_rear_t,guide_y+guide_depth-rear_edge,h]);
            box([rx,guide_y,floor-e],[guide_t,guide_depth,h]);
            box([-receiver_w/2,receiver_root,floor-e],
                [receiver_w,receiver_y[1]-receiver_root,horn_pass_z-0.43-floor+e]);
            box([-receiver_w/2,receiver_y[0],horn_pass_z-0.46],
                [receiver_w,receiver_y[1]-receiver_y[0],bearing_z+receiver_roof-horn_pass_z+0.46]);
            // Reinforced inboard shoulder outside both tongue and 12.2 mm servo ears.
            box([-17,rear_bearing_y[0],floor-e],
                [23,rear_bearing_y[1]-rear_bearing_y[0],bearing_z+rear_bearing_roof-floor+e]);
        }
        horn_sweep(horn_pass_z,bearing_z);
    }
}
module latch_lid() {
    tw=tongue_left+tongue_right;
    difference() {
        union() {
            box([-tongue_left,tongue_y,tongue_z],[tw,tongue_t,tongue_drop+e]);
            hull() {
                box([-tongue_left,tongue_y,lid_z-tongue_root_r],[tw,tongue_t,e]);
                translate([-tongue_left-tongue_root_r,tongue_y-tongue_root_r,lid_z-e])
                    linear_extrude(2*e) rr(tw+2*tongue_root_r,tongue_t+2*tongue_root_r,tongue_root_r);
            }
        }
        box([-lock_window[0]/2,tongue_y-e,window_z],[lock_window[0],tongue_t+2*e,lock_window[1]]);
        horn_sweep(horn_pass_z,bearing_z);
        prism_y(tongue_y-e,tongue_t+2*e) polygon([
            [tongue_right-tongue_tip_chamfer[0],tongue_z-e],
            [tongue_right+e,tongue_z-e],
            [tongue_right+e,tongue_z+tongue_tip_chamfer[1]+0.1]]);
    }
}
module lid_lip() {
    difference() {
        union() {
            // Full-depth anti-pry skirt around the key bay (X <= partition_x - fit_lid).
            intersection() {
                translate([0,0,lip_z]) linear_extrude(lip_drop+e) difference() {
                    translate([body_left+lip_inset,lip_inset])
                        rr(length-body_left-2*lip_inset,seam_y-2*lip_inset,1.25);
                    translate([body_left+lip_inset+lip_t,lip_inset+lip_t])
                        rr(length-body_left-2*(lip_inset+lip_t),seam_y-2*(lip_inset+lip_t),0.65);
                }
                box([body_left,0,lip_z-e],[partition_x-fit_lid-body_left,seam_y,lip_drop+2*e]);
            }
            // Stepped perimeter skirt over the electronics bay so the inner cover seals wall-to-wall.
            translate([0,0,elec_lip_z]) linear_extrude(elec_lip_drop+e) difference() {
                translate([body_left+lip_inset,lip_inset])
                    rr(length-body_left-2*lip_inset,seam_y-2*lip_inset,1.25);
                translate([body_left+lip_inset+lip_t,lip_inset+lip_t])
                    rr(length-body_left-2*(lip_inset+lip_t),seam_y-2*(lip_inset+lip_t),0.65);
            }
            // Full-depth partition rib sealing the key bay along partition_x.
            box([partition_x-fit_lid-lip_t,lip_inset+lip_t-e,lip_z],
                [lip_t,seam_y-2*(lip_inset+lip_t)+2*e,lip_drop+e]);
        }
        // Cleanly interrupt rear lip at hinge liners (i=1,3) so no <0.8 mm razor sliver remains.
        for (i=[1,3]) {
            ax=hinge_liner+hinge_axial_fit+0.44;
            box([knuckle_x(i)-ax,seam_y-lip_inset-lip_t-0.6,lip_z-e],
                [hinge_knuckles[i]+2*ax,lip_t+1.2,lip_drop+2*e]);
        }
        // The raised inner roof shields this segment of the electronics-side seam.
        box([length-lip_inset-lip_t-0.65,c_y0-0.83,elec_lip_z-e],
            [lip_t+1.3,cover_right_key_y+2.1-c_y0,elec_lip_drop+2*e]);
        box([c_step_x-0.88,lip_inset-0.32,elec_lip_z-e],
            [length-c_step_x+0.92,lip_t+0.93,elec_lip_drop+2*e]);
        box([length-right_lip_rear_ease[0],right_lip_rear_ease[1],elec_lip_z-e],
            [right_lip_rear_ease[0]+e,width-right_lip_rear_ease[1],elec_lip_drop+2*e]);
    }
}
module partition_lip_cuts() {
    // Only shallow top notches for the stepped electronics-bay lip; partition stays solid below 39.8 mm.
    cut_z=elec_lip_z-fit_lid;
    box([partition_x-e,0,cut_z],
        [partition_t+2*e,lip_inset+lip_t+fit_lid,height-cut_z]);
    yy=seam_y-lip_inset-lip_t-fit_lid-1.2;
    box([partition_x-e,yy,cut_z],
        [partition_t+2*e,width-yy,height-cut_z]);
}
module rotation_open(angle) {
    translate([0,hinge_y,hinge_z]) rotate([-angle,0,0])
        translate([0,-hinge_y,-hinge_z]) children();
}

// All ornament paths are 2D. Each decorated face uses one relief extrusion.
function ts(n) = [for (i=[0:n]) i/n];
function polar(r,a) = [r*cos(a),r*sin(a)];
function bez(q,t) = pow(1-t,3)*q[0]+3*pow(1-t,2)*t*q[1]+3*(1-t)*t*t*q[2]+t*t*t*q[3];
function normal(p,i) =
    let(d=p[min(i+1,len(p)-1)]-p[max(i-1,0)])
    [-d[1],d[0]]/max(norm(d),0.001);
function spine(q,n=17) = [for (t=ts(n)) bez(q,t)];
function signpow(a,p) = sign(a)*pow(abs(a),p);
function panel_pts(w,h,n=80) = [for (i=[0:n-1])
    let(a=i*360/n,c=cos(a),s=sin(a),sc=1-0.028*cos(a*8))
    [w/2*signpow(c,0.44)*sc,h/2*signpow(s,0.58)*sc]];
function perimeter_lengths(p,i=0,a=[0]) =
    i==len(p) ? a : perimeter_lengths(p,i+1,concat(a,[a[i]+norm(p[(i+1)%len(p)]-p[i])]));
function segment_at(a,d,i=0) = d<=a[i+1] ? i : segment_at(a,d,i+1);
function around(p,a,d) =
    let(i=segment_at(a,d),t=(d-a[i])/(a[i+1]-a[i]))
    p[i]*(1-t)+p[(i+1)%len(p)]*t;

module ribbon(p,widths) {
    polygon(concat(
        [for (i=[0:len(p)-1]) p[i]+normal(p,i)*max(0.04,widths[i])/2],
        [for (i=[len(p)-1:-1:0]) p[i]-normal(p,i)*max(0.04,widths[i])/2]
    ));
}
module vine(q,s=1) {
    p=spine(q);
    ribbon(p,[for (t=ts(17)) filigree_stroke*s*(0.92+0.45*sin(180*t))]);
}
module volute(r,phase,sweep,s=1) {
    p=[for (t=ts(28)) polar(r*exp(-1.66*t),phase+sweep*t)];
    ribbon(p,[for (t=ts(28)) filigree_stroke*s*(1.15-0.29*t)]);
    translate(p[len(p)-1]) circle(d=filigree_stroke*1.36*s,$fn=14);
}
module acanthus(l,w,bend=1.5,lobes=3) {
    q=[[0,0],[l*.28,-bend*.65],[l*.72,bend*.36],[l,bend]];
    p=spine(q,20);
    wide=[for (t=ts(20)) w*pow(max(0,sin(180*t)),0.82)*
          (0.75+0.25*pow(sin(t*180*lobes),2))*(1.13-0.37*t)];
    ribbon(p,wide);
}
module bud(l=2.8,w=1.5) { acanthus(l,w,0.35,1); }

module fleur(s=1) {
    scale(s) union() {
        rotate(88) acanthus(4.5,1.65,0,2);
        for (i=[-1,1]) scale([i,1]) {
            translate([0,0.25]) rotate(33) acanthus(3.95,1.35,1.25,2);
            translate([0.4,1.3]) rotate(-26) bud(2.7,1.05);
        }
        translate([0,0.4]) centered_rr(3.55,0.57,0.22);
    }
}
module corner_spray() {
    vine([[0.8,1.7],[9,0.45],[15.7,10.2],[28.1,10.1]],1.35);
    vine([[3.2,3.2],[5.6,8.4],[4.8,14.8],[8.9,18.5]],1.05);
    translate([10.25,7.5]) volute(5.4,226,299,1.03);
    translate([21.9,12.2]) volute(4.4,218,-271,0.92);
    translate([9.4,14.1]) volute(3.55,257,284,0.91);
    translate([16.9,4.45]) volute(2.65,145,-247,0.91);
    for (a=[[3.9,2.3,12,5.4,1.85],[6.3,4.65,87,4.75,1.65],
            [9.1,4.25,-15,4.9,1.65],[12.8,5.8,-21,4.8,1.55],
            [15.3,7.2,83,5.2,1.85],[18.4,8.9,6,5.2,1.65],
            [21.1,9.7,-32,4.35,1.65],[23.3,10.2,47,4.7,1.65],
            [4.4,8.7,129,4.5,1.55],[5.5,13.15,67,4.5,1.55],
            [7.6,16.9,105,3.6,1.5]])
        translate([a[0],a[1]]) rotate(a[2]) acanthus(a[3],a[4]);
    for (a=[[2.0,2.0,-18],[28.0,10.1,24],[9.0,18.5,75],[17.4,4.8,-42]])
        translate([a[0],a[1]]) rotate(a[2]) bud();
}
module shield() {
    polygon([[-8.9,8.7],[-5.6,8.35],[-3.25,10.25],[0,11.85],[3.25,10.25],
        [5.6,8.35],[8.9,8.7],[8.5,5.5],[9.2,2.55],[8.2,-1.95],
        [6.1,-5.7],[2.6,-8.8],[0,-10.7],[-2.6,-8.8],[-6.1,-5.7],
        [-8.2,-1.95],[-9.2,2.55],[-8.5,5.5]]);
}
module keyhole() {
    translate([0,2.2]) circle(d=5.5,$fn=32);
    polygon([[-1.25,1.4],[1.25,1.4],[2.45,-5.1],[-2.45,-5.1]]);
}
module shield_ornament() {
    difference() { shield(); offset(delta=-0.67) shield(); }
    difference() { offset(delta=-1.48) shield(); offset(delta=-2.03) shield(); }
    translate([0,10.8]) fleur(0.93);
    translate([0,-10.1]) rotate(180) fleur(0.78);
    for (i=[-1,1]) scale([i,1]) {
        translate([8.0,0.7]) volute(3.1,58,-266,0.93);
        translate([8.7,-3.15]) rotate(-18) acanthus(5,1.85,1.6);
        translate([8.8,4.25]) rotate(21) acanthus(4.7,1.65,1.4);
    }
    if (!enable_peek_window) keyhole();
}
module panel_outline(w,h) { polygon(panel_pts(w,h)); }
module frame_lines(w,h) {
    difference() { panel_outline(w,h); offset(delta=-0.57) panel_outline(w,h); }
    difference() {
        offset(delta=-1.25) panel_outline(w,h);
        offset(delta=-1.82) panel_outline(w,h);
    }
    // Equal arclength spacing keeps the curved-corner bead rhythm consistent.
    p=panel_pts(w-5.35,h-5.35);
    arc=perimeter_lengths(p);
    count=max(4,round(arc[len(p)]/bead_pitch));
    for (i=[0:count-1]) translate(around(p,arc,arc[len(p)]*i/count))
        circle(d=bead_d,$fn=10);
}
module belt_scroll() {
    vine([[-9.8,0],[-4.5,5.5],[4.5,-5.5],[9.8,0]],1.12);
    for (i=[-1,1]) scale([i,i]) {
        translate([4.35,-1.2]) volute(3.35,-20,-277,0.97);
        translate([2.4,-0.85]) rotate(56) acanthus(5.3,1.8,1.25);
        translate([6.45,-1.1]) rotate(49) bud(3.1,1.34);
        translate([8.5,-0.85]) rotate(20) bud(2.55,1.17);
    }
}
module belt_pattern(w,h) {
    frame_lines(w-1.1,h-0.9);
    count=max(1,round((w-7)/19.2));
    pitch=(w-9)/count;
    for (i=[0:count-1])
        translate([(i-(count-1)/2)*pitch,0]) scale([pitch/19.2,1]) belt_scroll();
}
module top_pattern(w,h,panel_c) {
    frame_lines(w-1,h-1);
    difference() {
        union() {
            for (i=[-1,1],j=[-1,1])
                translate([i*(w/2-6.3),j*(h/2-6.0)])
                    scale([-i,-j]) corner_spray();
            for (j=[-1,1]) translate([w*0.24,j*(h/2-9.7)])
                scale([1,-j]) rotate(28) fleur(0.91);
            translate([w*0.29,0]) rotate(180) fleur(1.18);
            translate([w*0.29,0]) fleur(1.18);
            for (j=[-1,1]) scale([1,j])
                translate([w*.03,0.6]) scale([1.25,1.2]) belt_scroll();
        }
        translate(medallion_xy-panel_c) offset(delta=1.4) shield();
    }
    translate(medallion_xy-panel_c) shield_ornament();
}

module face_frame(face) {
    if (face=="top")
        translate([0,0,height]) mirror([0,0,1]) children();
    else if (face=="front")
        multmatrix([[1,0,0,0],[0,0,1,0],[0,1,0,0],[0,0,0,1]]) children();
    else if (face=="back")
        multmatrix([[1,0,0,0],[0,0,-1,width],[0,1,0,0],[0,0,0,1]]) children();
    else if (face=="left")
        multmatrix([[0,0,1,body_left],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) children();
    else
        multmatrix([[0,0,-1,length],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) children();
}
function belt_ranges(face) =
    face=="left" ? [[belt_edge,bow_y-bow_half_span-1.1],
                    [bow_y+bow_half_span+1.1,width-belt_edge]] :
    face=="right" ? [[belt_edge,width-belt_edge]] :
    [[body_left+belt_edge,length-belt_edge]];
module port_keepout() {
    translate(usb_center) centered_rr(power_usb_relief[0]+2*port_ornament_gap,
        power_usb_relief[1]+2*port_ornament_gap,1.75);
}
module belt_panel(face,relief=false) {
    difference() {
        union() for (a=belt_ranges(face)) {
            w=a[1]-a[0];
            translate([(a[1]+a[0])/2,belt_z])
                if (!relief) panel_outline(w,belt_height);
                else intersection() {
                    panel_outline(w,belt_height);
                    belt_pattern(w,belt_height);
                }
        }
        if (face=="front") port_keepout();
    }
}
module lid_panel(relief=false) {
    w=length-body_left-2*lid_panel_margin[0];
    h=seam_y-2*lid_panel_margin[1];
    c=[(body_left+length)/2,seam_y/2];
    difference() {
        translate(c)
            if (!relief) panel_outline(w,h);
            else intersection() {
                panel_outline(w,h);
                top_pattern(w,h,c);
            }
        translate(magnet_xy) circle(d=magnet_socket[0]+2.0);
    }
}
module ornament(face,relief=false) {
    face_frame(face)
        translate([0,0,relief ? panel_depth-relief_height : -e])
            linear_extrude(relief ? relief_height+2*e : panel_depth+e,convexity=12)
                if (relief) offset(delta=0.035) offset(delta=-0.035)
                    ornament_profile(face,relief);
                else ornament_profile(face,relief);
}
module ornament_profile(face,relief) {
    if (face=="top") lid_panel(relief);
    else belt_panel(face,relief);
}
module usb_profile(w,h,corner=0) {
    if (corner==0) square([w,h],center=true);
    else polygon([[-w/2,-h/2],[w/2,-h/2],[w/2,h/2-corner],
        [w/2-corner,h/2],[-w/2+corner,h/2],[-w/2,h/2-corner]]);
}
module usb_ports() {
    prism_y(-e,wall+2*e) translate(usb_center)
        usb_profile(power_usb_hole[0],power_usb_hole[1]);
    prism_y(-e,power_usb_relief_depth+e) translate(usb_center)
        usb_profile(power_usb_relief[0],power_usb_relief[1],3.5);
}
module peek_pad() {
    translate([medallion_xy[0],medallion_xy[1],lid_z-peek_pad_drop])
        linear_extrude(peek_pad_drop+e)
            centered_rr(peek_size[0]+3.1,peek_size[1]+3.1,2.4);
}
module peek_cuts() {
    translate([medallion_xy[0],medallion_xy[1],lid_z-peek_pad_drop-e])
        linear_extrude(peek_depth+e) centered_rr(peek_size[0],peek_size[1],1.9);
    translate([medallion_xy[0],medallion_xy[1],lid_z-peek_pad_drop-e])
        linear_extrude(lid_thickness+peek_pad_drop+2*e) keyhole();
}
module magnet_boss() {
    intersection() {
        translate([magnet_xy[0],magnet_xy[1],lid_z-magnet_boss_drop])
            cylinder(d=magnet_boss_d,h=magnet_boss_drop+e);
        box([body_left,0,lid_z-magnet_boss_drop-e],
            [length-wall+0.3-body_left,magnet_xy[1]+4.35,magnet_boss_drop+3*e]);
    }
}
module magnet_wall_relief() {
    z0=lid_z-magnet_boss_drop-fit_lid;
    box([length-wall-e-0.23,magnet_xy[1]-magnet_boss_d/2-0.85,z0],
        [0.3+fit_lid+e+0.23,magnet_boss_d+2.1,rim-z0+2*e]);
    box([magnet_xy[0]-magnet_rear_runout[0]/2,magnet_xy[1]+4.0,rim+2*e-magnet_rear_runout[2]],
        magnet_rear_runout);
}
module magnet_recess() {
    translate([magnet_xy[0],magnet_xy[1],lid_z-magnet_boss_drop-e])
        cylinder(d=magnet_socket[0],h=magnet_socket[1]+e);
}

// Open upward locators allow lift-out without passing under any right-side hook.
module cover_ledges() {
    difference() {
        union() {
            for (s=[[c_y0+0.4,51.35,cover_left_ledge_w],
                    [51.35-e,c_y1-0.53,cover_aft_ledge_w]])
                prism_y(s[0],s[1]-s[0]) polygon([
                    [partition_right-0.28,cover_z-s[2]],
                    [partition_right-0.28+s[2],cover_z],
                    [partition_right-0.28,cover_z]]);
            for (span=[[c_y0+0.4,36],[46.3,50.9]])
                prism_y(span[0],span[1]-span[0]) polygon([
                    [partition_right-0.20,cover_z-1.65],[partition_right,cover_z-1.65],
                    [partition_right+1.15,cover_z-0.5],[partition_right+1.15,cover_z],
                    [partition_right-0.20,cover_z]]);
        }
        translate([c_x0,cover_notch_y,cover_z-3.5])
            cylinder(d=cover_notch_d+2.1,h=5.5);
    }
    box([c_front_key[0]-c_key_post[0]/2,c_front_key[1]-c_key_post[1]/2,cover_z-0.12],
        [c_key_post[0],c_key_post[1],1.55]);
    yc=cover_right_key_y;
    prism_y(yc-1.46,2.92) polygon([
        [length-wall+e,cover_z-2.10],[length-wall+e,cover_z],
        [length-wall-2.10,cover_z]]);
    box([c_x1-c_right_key_inset,yc-c_key_post[1]/2,cover_z-0.08],
        [c_key_post[0],c_key_post[1],1.47]);
    // The only undercut is a small compliant side detent.
    prism_y(cover_snap_y[1]+0.73,1.85) polygon([
        [c_x0-1.2,cover_z-0.16],[c_x0-0.28,cover_z-0.16],
        [c_x0-0.28,c_top-0.02],[c_x0+cover_snap_overlap,c_top+0.40],
        [c_x0+cover_snap_overlap,c_top+0.55],[c_x0-0.25,c_top+0.91],
        [c_x0-1.2,c_top+0.91]]);
}
module cover_press_pads() {
    for (p=cover_press_xy) translate([p[0],p[1],c_press_z])
        cylinder(d=cover_press_d,h=lid_z-c_press_z+e);
}
module cover_outline(keys=true) {
    cx1 = c_x1 + cover_right_expand;
    cy0 = c_y0 - cover_front_expand;
    cy1 = c_y1 + cover_rear_expand;
    difference() {
        union() {
            translate([c_x0,cy0]) rr(cx1-c_x0,cy1-cy0,cover_corner_r);
            // Smooth 0.20 mm friction nubs on right and front edges for a snug zero-rattle press fit.
            hull() {
                translate([cx1-1.0+cover_crush_rib,17.0]) circle(d=2.0,$fn=20);
                translate([cx1-1.0+cover_crush_rib,21.0]) circle(d=2.0,$fn=20);
            }
            hull() {
                translate([cx1-1.0+cover_crush_rib,54.5]) circle(d=2.0,$fn=20);
                translate([cx1-1.0+cover_crush_rib,56.5]) circle(d=2.0,$fn=20);
            }
            hull() {
                translate([86.0,cy0+1.0-cover_crush_rib]) circle(d=2.0,$fn=20);
                translate([90.0,cy0+1.0-cover_crush_rib]) circle(d=2.0,$fn=20);
            }
        }
        for (i=[1,3]) {
            g=hinge_liner+hinge_axial_fit+cover_edge_gap;
            y=hinge_y-hinge_liner_r-cover_edge_gap;
            translate([knuckle_x(i)-g,y])
                square([hinge_knuckles[i]+2*g,width-y+e]);
        }
        translate([c_x0,cover_notch_y]) circle(d=cover_left_notch_d);
        translate([cx1,cover_notch_y+cover_right_notch_shift]) circle(d=5.2);
        if (keys) cover_keyways();
    }
}
module cover_keyways() {
    // Tighter keyways (cover_key_fit = 0.12 mm) matching existing ABS posts, open to outer edge.
    w_fk = c_key_post[0]+2*cover_key_fit;
    h_fk = c_front_key[1]+c_key_post[1]/2+cover_key_fit-(c_y0-cover_front_expand-e);
    translate([c_front_key[0]-w_fk/2,c_y0-cover_front_expand-e]) square([w_fk,h_fk]);
    translate([c_x1-c_right_key_inset-cover_key_fit,cover_right_key_y-c_key_post[1]/2-cover_key_fit])
        square([c_key_post[0]+2*cover_key_fit+cover_right_expand+1.0,c_key_post[1]+2*cover_key_fit]);
}
module cover_flexure_cuts() {
    lo=cover_snap_y[1]; hi=cover_snap_y[0];
    translate([c_x0+cover_snap_beam,lo-cover_snap_slot/2])
        square([cover_snap_slot,hi-lo+cover_snap_slot/2]);
    translate([c_x0+cover_snap_beam+cover_snap_slot/2,hi])
        circle(d=cover_snap_slot,$fn=24);
    translate([c_x0-e,lo-cover_snap_slot/2])
        square([cover_snap_beam+cover_snap_slot+2*e,cover_snap_slot]);
}
module cover_power_region() {
    translate([c_step_x,c_y0-1.0]) square([c_x1-c_step_x+2.0,c_step_y-(c_y0-1.0)]);
}
module cover_transition() {
    union() {
        translate([c_step_x-e,c_y0-1.0]) square([1.33+e,c_step_y-(c_y0-1.0)+e]);
        translate([c_step_x,c_step_y-1.45]) square([c_x1-c_step_x+2.0,1.45+e]);
    }
}
module cover_latch_2d(flare=0) {
    translate([c_latch_x-flare,c_latch_y-flare])
        square([c_latch_w+2*flare,c_latch_l+2*flare]);
}
module cover_latch_cut() {
    z0=c_top-c_latch_flare;
    translate([0,0,cover_z-e]) linear_extrude(z0-cover_z+2*e)
        cover_latch_2d();
    if (c_latch_flare>e) hull() {
        translate([0,0,z0]) linear_extrude(e) cover_latch_2d();
        translate([0,0,c_top]) linear_extrude(e) cover_latch_2d(c_latch_flare);
    }
}
module cover_etch() {
    difference() {
        union() {
            for (a=cover_etch_inset) difference() {
                offset(delta=-a) cover_outline(false);
                offset(delta=-a-cover_etch_stroke) cover_outline(false);
            }
            for (x=[c_x1-6.5,c_x1-8.5],y=[c_y0+6.2,c_y1-8.0])
                if ((x==c_x1-6.5 && y<c_y1-10) || (x==c_x1-8.5 && y>c_y1-10))
                    translate([x,y]) rotate(y<c_y1-10 ? 32 : 142) fleur(0.61);
            for (y=[c_y0+6.2,c_y1-7.0])
                translate([c_latch_x+c_latch_w+7.1,y])
                    rotate(y<c_y1-10 ? -38 : 208) fleur(0.61);
        }
        offset(delta=cover_etch_latch_gap) cover_latch_2d(c_latch_flare);
        offset(delta=1.10) cover_flexure_cuts();
        offset(delta=1.0) cover_keyways();
        offset(delta=0.85) cover_power_region();
        translate(magnet_xy) circle(d=magnet_boss_d+1.0);
        translate([c_x0-e,cover_snap_y[1]-2.1])
            square([cover_snap_beam+1.55,c_y1-cover_snap_y[1]+2.1]);
        for (p=cover_press_xy) translate(p) circle(d=cover_press_d+1.25);
        if (enable_power_button) translate(button_center) circle(d=power_button_d+2.3);
        // Keep etching clear of rear hinge liner cutout.
        for (i=[1,3])
            translate([knuckle_x(i)-hinge_liner-1.2,c_y1-3.2])
                square([hinge_knuckles[i]+2*(hinge_liner+1.2),4.0]);
    }
}
module cover() {
    difference() {
        union() {
            translate([0,0,cover_z]) linear_extrude(cover_t,convexity=8) difference() {
                cover_outline();
                cover_flexure_cuts();
                cover_power_region();
            }
            translate([0,0,power_cover_z]) linear_extrude(power_cover_t) intersection() {
                cover_outline(); cover_power_region();
            }
            translate([0,0,cover_z]) linear_extrude(power_cover_top-cover_z) intersection() {
                cover_outline(); cover_transition();
            }
            box([horn_stop_x[0],lock_xy[1]-cover_horn_stop_y_half,bearing_z],
                [horn_stop_x[1]-horn_stop_x[0],2*cover_horn_stop_y_half,
                 cover_z-bearing_z+e]);
            // Shallow 1.0 mm underside T-ribs in open mid-bay headroom (clear of all PCB/wires/ledges).
            box([64.50,8.00,cover_z-1.0],[2.00,41.00,1.0+e]);
            box([53.50,43.50,cover_z-1.0],[16.50,2.00,1.0+e]);
            // Left flexure catch tab hooking 0.44 mm under existing ABS detent (48.92) with bottom lead-in.
            prism_y(49.15, 1.80) polygon([
                [c_x0+0.4, cover_z], [c_x0+0.4, c_top],
                [c_x0-cover_snap_tab_ext, c_top],
                [c_x0-cover_snap_tab_ext, cover_z+0.35],
                [c_x0, cover_z]
            ]);
        }
        cover_latch_cut();
        if (enable_filigree && enable_cover_etch)
            translate([0,0,c_top-cover_etch_depth]) linear_extrude(cover_etch_depth+e,convexity=10)
                offset(delta=0.08) offset(delta=-0.08) cover_etch();
        if (enable_power_button)
            translate([button_center[0],button_center[1],cover_z-e])
                cylinder(d=power_button_d+0.55,h=power_cover_top-cover_z+2*e);
    }
}

module body_structure() {
    union() {
        difference() { shell_blank(); shell_cavity(); power_floor_well(); }
        hinge_set();
        hinge_rear_lining();
        bow();
        difference() { partition(); partition_lip_cuts(); lock_frame() horn_sweep(horn_pass_z,bearing_z+0.1); }
        power_mount();
        usb_probe_hood();
        power_probe_partition();
        esp_mount();
        hall_mount();
        cover_ledges();
        lock_frame() {
            servo_mount();
            latch_body();
        }
    }
}
module body() {
    difference() {
        union() {
            difference() {
                body_structure();
                if (enable_filigree) for (face=["front","left","right","back"]) ornament(face);
            }
            if (enable_filigree)
                for (face=["front","left","right","back"]) ornament(face,true);
        }
        hinge_void();
        usb_ports();
        magnet_wall_relief();
        lock_frame() servo_wire_void();
        esp_end_relief();
    }
}
module lid() {
    difference() {
        union() {
            difference() {
                union() {
                    lid_blank();
                    lid_lip();
                    hinge_set(true);
                    lock_frame() latch_lid();
                    magnet_boss();
                    cover_press_pads();
                    if (enable_peek_window) peek_pad();
                }
                if (enable_filigree) ornament("top");
            }
            if (enable_filigree) ornament("top",true);
        }
        hinge_void(true);
        magnet_recess();
        if (enable_peek_window) peek_cuts();
        if (enable_power_button)
            translate([button_center[0],button_center[1],lid_z-e])
                cylinder(d=power_button_d,h=lid_thickness+2*e);
    }
}

module power_envelope() {
    box([power_xy[0],power_xy[1],power_z],power_size);
}
module power_wire_envelope() {
    box([power_xy[0]+power_size[0]-8,power_xy[1],power_z+power_size[2]],
        [8,power_size[1],power_installed_h-power_size[2]]);
}
module ph_envelope() {
    box([ph_x,power_back,power_ph_z[0]],[power_ph_width,power_ph_travel,power_ph_z[1]-power_ph_z[0]]);
}
module esp_envelope() {
    box([esp_xy[0],esp_xy[1],esp_z],esp_board);
    box([esp_xy[0]+esp_contact+0.4,esp_xy[1]+0.85,esp_z-esp_face_height],
        [esp_board[0]-2*(esp_contact+0.4),esp_board[1]-1.7,esp_face_height]);
}
module esp_wire_envelope() {
    box([esp_xy[0],esp_xy[1],esp_top],[esp_board[0],esp_board[1],esp_wire_top-esp_top]);
}
module hall_envelope() {
    box([hall_xy[0],hall_xy[1],hall_z],hall_board);
    box([hall_xy[0]+hall_board[0],hall_axis_y-2.1,hall_z],
        [hall_chip_ext,4.2,hall_chip_top]);
}
module hall_wire_envelope() {
    box([hall_xy[0]-hall_travel,hall_axis_y-hall_plug_width/2,hall_z+hall_wire_z[0]],
        [hall_travel,hall_plug_width,hall_wire_z[1]-hall_wire_z[0]]);
}
module servo_envelope() {
    lock_frame() {
        box([servo_x-servo_size[0]/2,-servo_size[1]/2,servo_z],
            [servo_size[0],servo_size[1],servo_case_h]);
        translate([0,0,servo_z+servo_case_h])
            cylinder(d=servo_spline_d,h=servo_size[2]-servo_case_h);
        box([servo_x-servo_ear_span/2,-servo_size[1]/2,servo_seat],
            [servo_ear_span,servo_size[1],servo_ear_t]);
    }
}
module servo_wire_envelope() {
    lock_frame()
        box([servo_x+servo_size[0]/2,-servo_wire_width/2+0.3,floor+0.35],
            [6.7,servo_wire_width-0.6,servo_wire_height-0.9]);
}
module servo_splice_envelope() {
    box(servo_splice_from_power+[power_xy[0],0,0],servo_splice_size);
}
module horn_envelope(angle) {
    lock_frame() {
        translate([0,0,horn_z]) rotate([0,0,angle])
            linear_extrude(horn_t) horn_profile();
        translate([0,0,horn_z+horn_t]) cylinder(d=horn_screw_d,h=horn_screw_h);
    }
}
module key_clearance() { box(key_origin,key_envelope); }
module magnet_preview() {
    %color("#88518d",0.82) translate([magnet_xy[0],magnet_xy[1],magnet_z])
        cylinder(d=magnet[0],h=magnet[1]);
}
module hardware_preview() {
    %color("#2e8092",0.74) power_envelope();
    %color("#e99230",0.43) power_wire_envelope();
    %color("#db4849",0.65) ph_envelope();
    %color("#337c4d",0.79) esp_envelope();
    %color("#a07ac4",0.49) esp_wire_envelope();
    %color("#337c4d",0.79) hall_envelope();
    %color("#50b6d6",0.59) hall_wire_envelope();
    %color("#38638e",0.80) servo_envelope();
    %color("#f6c45f",0.53) servo_wire_envelope();
    %color("#f6bb45",0.58) servo_splice_envelope();
    %color("#cd803e",0.88) horn_envelope(view=="closed" ? 270 : 180);
    %color("#e6c986",0.21) key_clearance();
}
module dimensions() {
    assert(width <= 68 && height == 45, "Outside Y <= 68; height = 45 mm");
    assert(length>=106 && length<=108);
    assert(wall-panel_depth>=2.8 && lid_thickness-panel_depth>=2.4);
    assert(panel_depth>relief_height && relief_height>0);
    assert(belt_z+belt_height/2<rear_shoulder_z);
    assert(key_origin[0]+key_envelope[0]<partition_x &&
           key_origin[1]+key_envelope[1]<width-wall &&
           floor+key_envelope[2]<rear_shoulder_z);
    assert(power_back+power_ph_travel<=width-wall && power_cover_z-power_wire_top>=0.49);
    assert(power_xy[0]-lock_xy[0]-servo_size[1]/2>=c_front_pier_w+0.40);
    assert(esp_rise>=4.8 && esp_rise>esp_face_height && esp_fit>=0.5);
    assert(esp_wire_top+fit_part<hall_z+hall_wire_z[0]);
    assert(hall_xy[0]-hall_travel>partition_right+fit_lid && hall_clear_after_pin>=21.5);
    assert(magnet_xy[0]+magnet_socket[0]/2+1.0<length-wall+0.3);
    assert(hall_xy[1]+hall_board[1]+fit_part<back_at(hall_z+hall_board[2])-wall);
    assert(power_ph_corner=="right" || power_ph_corner=="left");
    assert(power_ph_z[1]<hall_z+hall_wire_z[0]);
    assert(hall_xy[0]-hall_travel<esp_xy[0]+esp_board[0]);
    assert(servo_wire_width>=9 && tongue_t>=4.5);
    assert(tongue_left>=norm([horn_l,horn_w/2])+guide_fit+2.5);
    assert(window_z+fit_lid<horn_z && bearing_z<window_z+lock_window[1]);
    assert(window_z-tongue_z>=3 && lid_z-window_z-lock_window[1]>3);
    assert(servo_ear_z==18.5 && horn_high<servo_z+servo_size[2]);
    assert(horn_low-horn_pass_z>=horn_fit_z-e && bearing_z-horn_high-horn_t>=horn_fit_z-e);
    assert(horn_stop_x[1]+cover_xy_fit<lock_xy[0]-horn_screw_d/2 &&
           horn_stop_x[0]-cover_xy_fit>lock_xy[0]+tongue_y+tongue_t+fit_lid);
    assert(rear_bearing_y[0]>tongue_y+tongue_t+fit_lid &&
           rear_bearing_y[1]<-servo_size[1]/2-0.30 &&
           rear_bearing_y[1]-rear_bearing_y[0]>=1.50);
    assert(servo_axial_play[0]>bearing_z-horn_low-horn_t);
    assert(hinge_liner>=1.8);
    assert(bearing_z+receiver_roof<cover_z && -horn_l+fit_lid<receiver_y[1]);
    assert(hinge_z+hinge_r<height && hinge_y+hinge_r<=width);
    assert(bow_h>=6 && bow_hole_x+bow_hole/2<body_left);
    assert(power_usb_relief_depth<wall && peek_depth<=peek_pad_drop+0.3);
    assert(cover_z>=37.7 && cover_z<=38.0 && cover_t>=2.0);
    assert(cover_z>=max(hall_wire_top,esp_wire_top)+0.7 && power_cover_top+0.30<lid_z);
    assert(c_top+fit_lid<elec_lip_z && c_press_z>c_top && c_press_z<lid_z);
    assert(c_x0>partition_x && c_x0<partition_right && c_x1<length-wall && c_y0>wall && c_y1<seam_y-wall);
    assert(cover_latch_fit>=0.6 && c_latch_w>=tongue_t+1.2 &&
           c_latch_l>=tongue_left+tongue_right+1.2 &&
           cover_latch_front_allowance>=c_latch_chamfer_runout);
    assert(c_latch_x-c_latch_flare>c_x0+0.8 && c_latch_y-c_latch_flare>c_y0+0.8 &&
           c_latch_y+c_latch_l+c_latch_flare<cover_notch_y-cover_notch_d/2-0.6);
    assert(lid_z-magnet_boss_drop>=c_top+0.3 && magnet_z>=c_top+0.3);
    assert(height-(lid_z-magnet_boss_drop+magnet_socket[1])>=1.4);
    assert(cover_xy_fit>=0.30 && cover_xy_fit<=0.50 && cover_press_gap==0.30);
    assert(cover_snap_y[0]-cover_snap_slot/2-cover_notch_y-cover_notch_d/2>=5 &&
           cover_snap_beam>=2.0);
    assert(cover_right_key_y-1.46>power_back && cover_right_key_y+1.46<magnet_xy[1]-magnet_boss_d/2+0.1);
    assert(c_front_pier_w>=1.5);
    assert(esp_contact>=1.3 && esp_contact>esp_fit && esp_end_extra>=1.5);
    assert(hinge_service_web*cos(180/$fn)>=1.4);
    assert(cover_notch_y+cover_notch_d/2<cover_snap_y[1]-cover_snap_slot/2 &&
           cover_snap_y[0]+cover_snap_slot/2<hinge_y-hinge_liner_r-cover_edge_gap &&
           cover_snap_overlap<cover_snap_slot/2);
    assert(cover_etch_depth<=cover_t-1.4);
}
module print_lid() {
    if (lid_print_upright) translate([0,height,0]) rotate([90,0,0]) lid();
    else translate([0,0,-tongue_z]) lid();
}
module print_cover() {
    translate([-c_x0,-c_y0,-bearing_z]) cover();
}
module print_layout() {
    if (part=="all" || part=="body") body();
    if (part=="all" || part=="lid")
        translate([0,part=="all" ? width+print_gap : 0,0]) print_lid();
    if (part=="all" || part=="cover")
        translate([part=="all" ? length+print_gap : 0,0,0]) print_cover();
}

dimensions();
part = "all";  // [all,body,lid,cover]
assert(part=="all" || part=="body" || part=="lid" || part=="cover");
assert(view=="print" || view=="closed" || view=="open");
if (view=="print" || part!="all") print_layout();
else {
    color("#8f603c") body();
    color("#af8355",($preview && show_hardware) ? 0.38 : 1) cover();
    rotation_open(view=="open" ? open_angle : 0) color("#af8355") lid();
    if ($preview && show_hardware) {
        hardware_preview();
        rotation_open(view=="open" ? open_angle : 0) magnet_preview();
    }
}
