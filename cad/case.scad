// ESP32 Gate Intercom - enclosure, revision 2
// Parametric case for a Waveshare ESP32-S3-AUDIO-Board. Printed in ASA (ADR-009).
//
// STATUS: revision 2 - the form, the fit and the openings are cut. This file has the capsule profile,
// the crown on the front face, the cavity, the joint at y = 8 with its half-lap (the lid's lip in the
// base's recess), the closed grille field over the unit, the button's lands and its cutout, the two
// microphone slots through the bottom, the two M3 x 12 that close the case, and the unit, speaker and
// buck as ghosts to prove they fit. Still to come, in this order, each one reviewed before the next:
//   1. the gasket itself: the ring is drawn now -- printed in TPU 95A, soft -- and it lies flat on the
//      1.70 mm shoulder the lap leaves. No groove -- at that width a groove would leave 0.35 mm of wall
//      -- and the two screws squeeze the ring from 1.00 to 0.70, which is what the joint closes by
//      (ADR-024 and its 2026-09-26 amendment, ADR-017)
//   2. the list is complete as of 2026-09-26. The cable gland's top went in with ADR-025, the vent is cut
//      in the middle of the -X side with ADR-026, and the microphone membranes need NO seat (they are drawn
//      as patches on the bottom's curve -- ADR-023). The unit is cradled by two bands of arcs on the
//      +/-X sides, one at each end of it (ADR-028, ADR-029): the collar that used to hold its back end
//      is GONE, because on the printed base it was too tight to take the unit at all. There are NO
//      mounting ears: what holds the case is the two M4 through its back plate, which was already cut
//      with ADR-021 (ADR-027 records the reversal)
// Every number below is measured or derived; the source of each is docs/dimensions.md.
//
// Frame: X = width, Y = depth (0 at the apex of the front face, CASE_D at the back plate),
// Z = height (0 at the floor). The case stands upright in use.
//
// PRINT ORIENTATION: both parts print lying down, with the case's Y as the printer's Z.
// The base prints on its back plate (cavity opening up, insert holes vertical, microphone slots
// vertical)
// and the lid prints on its face (cavity opening up, so the grille's 49 holes come out as
// vertical holes instead of a 44 mm ceiling to bridge, and the lands that step 2 spot-faces into the
// crown give it its bed contact). The lap costs neither part a support, and with the lip flush there is
// no sideways step in either part: through its last 3 mm the base's wall goes from 3.40 to 1.70 mm and
// the lid's from 3.40 to 1.50, so both shapes only lose material as the print rises.
//
// One feature has its axis IN the bed, and it is the one that costs: the cable gland goes through the
// TOP, along the case's Z, which is the printer's Y. A boss and a hole lying in the bed plane would need
// support on one side (the print rises along -Y, so everything facing +Y hangs), so the boss carries a
// 45 degree tail on its back side and the hole a teardrop inside -- the same shapes the microphone slots
// get, for the same reason. Rule 4's one concession in the whole case is named where it is made, with
// the gland's parameters.
//
// Usage:
//   openscad -D 'part="base"'         -o build/case_base.stl  cad/case.scad
//   openscad -D 'part="lid"'          -o build/case_lid.stl   cad/case.scad
//   openscad -D 'part="assembly"'     -o cad/media/form.png   cad/case.scad   # opaque, outer form
//   openscad -D 'part="inside"'       -o cad/media/in.png     cad/case.scad   # translucent shell
//   openscad -D 'part="inside_parts"' ...                                     # rejected layout
//   openscad -D 'part="section"'      ...                                     # cutaway, review
//   openscad -D 'part="exploded"'     ...                                     # the two parts apart
//   openscad -D 'part="cradles"'      -o build/cradles.stl cad/case.scad       # the four arcs alone, to measure
//   openscad -D 'part="fitcheck"'     ...                                     # must be EMPTY
//   openscad -D 'part="fitcheck_pair"' ...                                    # must be EMPTY
//   openscad -D 'part="probe_grille"' ...                                     # must be EMPTY
//   openscad -D 'part="probe_button"' ...                                     # must be EMPTY
//   openscad -D 'part="probe_mic"'    ...                                     # must be EMPTY
//   openscad -D 'part="probe_gland"'  ...                                     # must be EMPTY
//   openscad -D 'part="probe_m4"'     ...                                     # must be EMPTY
//   openscad -D 'part="probe_vent"'   ...                                     # must be EMPTY
//   openscad -D 'part="probe_vent_nut"' ...                                   # must be EMPTY
//   openscad -D 'part="fitcheck_gasket"' ...                                   # must be EMPTY
//   openscad -D 'part="gasket"'       -o build/gasket.stl ...                 # the ring on its own, to print in TPU
//
// Everything is selected through `part`, one selector for every view. The translucent views need
// --render: without it the PNG export draws the shell as opaque and the internals disappear, which
// makes two views that must differ come out byte-identical. Compare with md5 and with
// --summary all, never by looking at the picture.
//
// Convention: millimetres. Variable names are ASCII only (the parser breaks on accents).

// ------------------------------------------------------ the Z stretch (ADR-034)
// The user needs room UNDER the unit: its 2x9 header is the end that points down, and the case gave it
// 1.25 mm. So the unit rises by `lift` and the whole upper assembly rises with it -- the button and its
// two lands, the joint screws and their carriers, the gland, the cavity's ceiling -- which is what keeps
// every clearance the case was checked for exactly as it was (the switch's body stays 0.25 mm off the
// unit's top edge, the land keeps 4.50 of wall above it, the M3 pair stays in the corridor). The only
// new space is below the unit, and that is the point. The capsule pays for it in its straight band.
lift     = 6.00;        // how far the unit rises, and with it everything above it. 6.00 is the user's
                        // "uns milimetros" with a DuPont connector in mind; it is the ONE number to change
// ---------------------------------------------------------------------------------------------------
// THE KNOBS (2026-10-25: "tem um parametro para eu controlar a altura?"). They are independent, they are
// annotated for the CUSTOMIZER (View > Customizer gives each of them a slider or a step), and `make fit`
// is what guards them: a value that pushes a ghost into a wall fails the check instead of printing.
//   case_h -- the height, apex to apex. FLOOR 99.80: the button's land needs 4.50 of wall above it and
//            the cavity's ceiling sits 3.40 below the apex (btn_cz + 12.50 + 4.50 + 3.40). No ceiling,
//            only the print bed (lying on its back the case needs case_h x 66.80 of plate).
//   btn_cz -- the button's centre, from the bottom. FLOOR 79.40: the switch's body (O22, 30 deep) hangs
//            11.00 below the button's centre and has to clear the unit's top edge (68.15) by 0.25. That
//            is what decides how central the button can look: 164.80 was the height that put it at
//            exactly half, and it read too long; at 130.00 the middle is 65.00 and 79.40 is as near as
//            the hardware goes (the button ends up 14.40 above the middle, and 47.20 below the ceiling)
//   m3b_dz -- the two joint screws, this far BELOW the button (they ride with it, so the pair always
//            stays in the corridor between the unit and the switch). 9.40 is the proven number: the
//            carrier's gusset (3.50 either side of the screw) then tops out at 73.50, 0.52 mm under the
//            switch's ghost, which is what fitcheck_joint's `neighbours` bites on -- 8.80 put it 0.08 mm
//            INTO it (btn 79.40, screws 70.60, gusset top 74.10, ghost floor 74.02). At 9.40 the pair
//            straddles the middle of a 150.00 case: 74.70 against 75.00.
/* [The knobs] */
// height of the case, apex to apex. Floor 99.80, no ceiling but the print bed
case_h   = 130.00;      // [100:2:220]
// the button's centre, from the bottom. Floor 79.40 (the switch's body against the unit)
btn_cz   = 79.40;       // [79.4:0.2:160]
// how far below the button the two joint screws sit. 9.40 is the floor for this button height
m3b_dz   = 9.40;        // [8.6:0.2:16]
// NOT moved by the lift, and they have to be checked against it: the microphone slots (cut in the
// bottom, so they stay where the bottom is -- the air path from them to the unit's own ports grows by
// `lift`, which is why 6.00 was preferred to 10) and the two M4, which are the quarter points of the
// height and therefore drift with it (37.50 and 112.50 at case_h = 150.00) -- still symmetric about it.

// --------------------------------------------------------- measured (docs/dimensions.md)
board_dia    = 57.63;   // board is ROUND. The vendor DXF says 58.00, and the unit's own body calipers
                        // at 57.50 (2026-09-26), so the board sits a shade under both. Unused by any
                        // solid: the assembled unit is what goes in now
board_t      = 1.20;    // PCB thickness, vendor STEP (it is not 1.6)
board_hole_d = 4.00;    // three mounting holes, with a 4.80 ring (the vendor's M2.5 studs)
board_hole_r = 23.75;   // radius of the hole pattern from the board centre
board_hole_a = [36.1, -36.1, 180.0];   // hole angles, board frame, +Y pointing down in the case
comp_h_top   = 5.00;    // tallest part on the component side: the 2x9 header
comp_h_bot   = 4.50;    // tallest part on the solder side: the speaker header
mic_port_r   = 26.83;   // microphone acoustic port, from the board centre, component side
mic_port_a   = [47.2, 132.8];
spk_od       = 43.30;   // SPK-4020-5W, no screw holes of its own (used by the bare-parts ghosts,
spk_d        = 20.50;   // which document the hollowing-out option that was rejected)

// --------------------------------------------------------- case parameters
part    = "review";     // the one selector: review | inside | assembly | inside_parts | base | lid |
                        // gasket | section | exploded | cradles | screwplan | fitcheck | fitcheck_parts |
                        // fitcheck_internal | fitcheck_joint | fitcheck_pair | fitcheck_gasket |
                        // probe_grille | probe_button | probe_mic | probe_gland | probe_m4 |
                        // probe_vent
                        // Default is `review`: the shell and the unit as ghosts, the planned screws whole.
                        // `assembly` is the same thing opaque, for the outer form.

// ------------------------------------------------------- what the review view draws
// The switches below belong to the `review` view (and its alias `screwplan2`) -- `part` chooses WHICH
// view, these choose WHAT it draws. They are annotated for the CUSTOMIZER: OpenSCAD's Customizer panel
// (or View > Customizer) shows them as tick boxes, and F5 redraws as you tick. An untouched file draws
// everything, exactly as before.
//
// Why they exist: the review view is the joint seen through the shell, and six solids at once is a lot
// to read. Un-tick what is in the way -- the unit to look at the carrier against the switch, the screws
// to look at the holes they will sit in, both shells to look at the marker set alone.
//
// One trap, measured: the shell is a % (background) object and `--render` does not draw those at all --
// that is exactly why the markers come out visible in the PNGs. So un-ticking the shells changes F5 (the
// preview you work in) and changes nothing in a `make review` PNG; in a PNG the shell only appears with
// `show_solid`, which draws it as an ordinary opaque object instead.
/* [The review view] */
show_lid      = true;   // [true,false]  the front shell, with its grille and the button
show_base     = true;   // [true,false]  the back tray, with the bosses and the carriers
show_solid    = false;  // [true,false]  the shell solid and opaque, instead of a % (background) object
show_unit     = true;   // [true,false]  the assembled Waveshare, as a ghost
show_screws   = true;   // [true,false]  the two M3, their carriers and the brass inserts
show_cradles  = true;   // [true,false]  the arcs that cradle the unit, at both ends of it (cut material,
                        //                drawn green so it reads under the shell)
show_m4       = true;   // [true,false]  the two M4 into the wall, as markers: the pockets and holes they
                        //                sit in are cut in the base (m4_pockets())
show_gland    = true;   // [true,false]  the PG7 gland on the top's boss, with its cable (a marker: the
                        //                hole and the boss are cut into the base, the gland is not)
show_gasket   = true;   // [true,false]  the joint's gasket ring -- printed in TPU -- on the shoulder the
                        //                lap leaves (a separate part: neither half carries it)
show_vent     = true;   // [true,false]  the breathable membrane over the vent hole (a marker: the hole
                        //                through the side wall is cut, the membrane is stuck on)
show_mic_mem  = true;   // [true,false]  the two hydrophobic membranes over the microphone slots (also
                        //                markers: nothing is cut for them, ADR-023)

// DECIDED (2026-09-24): the Waveshare goes in ASSEMBLED, as one cylinder -- board, black body with
// the speaker inside, acrylic band and cover, all screwed together, and its own acoustic chamber and
// microphone ducting come with it. The case is built around that, which is what the depth above and
// the unit placement below are.
//
// The case is closed except for two kinds of opening, both deliberate: the front is solid over the unit
// with a recessed grille field drilled through it (the sound leaves through ours and then through the
// unit's), and the BOTTOM carries the two microphone ports, low and close behind the unit. Neither of
// the other two faces will do for the microphones: the front field is the speaker's own air path (the
// direct coupling ADR-014 exists to prevent) and the wall face is bedded flat on the gate post, so a
// port there breathes mortar, not air. The bottom is what is left, and it is what ADR-014 asked for all
// along ("on the back and low side, facing down where the geometry allows"). The two slots open into
// the 1.80 mm gap behind the unit, which is the volume the microphones breathe.
//
// Height, and why the model uses 47.30: CALIPER, 2026-09-26, on the real part, and the caliper is
// what decides wherever the vendor files disagree (docs/dimensions.md): the whole unit with its
// three rubber feet measures 50.00, the feet are 2.70 stuck on the grille face, and with the unit's
// grille face forward those feet would press against the front wall -- so they come off and the unit
// is 47.30. Diameter, same caliper: 57.50, half a millimetre under the O58 the vendor files claim.
// The vendor sources, for the record: the STEP measures 49.70 assembled (so it reads 0.30 short),
// the product page says 43.70 + 5.10 = 48.80, the DXF says 44.30 to the bottom of the body and
// 47.00 to the bottom of the O52 disc, and 37.60 is PCB top to body bottom. Everything below
// derives from the two calipered numbers, and the whole interior follows them.
unit_dia  = 57.50;
unit_h    = 47.30;      // 50.00 calipered with the feet on, minus their 2.70
unit_face_y = 6.20;     // its grille face: clears the inner crown at the unit's rim by 1.00 mm
unit_cy   = unit_face_y + unit_h / 2;   // 29.85: unit centre on the depth axis
unit_cz   = 33.40 + lift;   // z_btm (33.40) + the lift: was the LOWEST it could sit and still clear the
                        // rounded bottom, and rising is what frees the room below for the 2x9 header's
                        // connectors (ADR-034). Was 33.00 at a 3.0 mm wall: the skin grew 0.4 and the whole
                        // interior came with it, so the 1.25 mm gap around the unit is untouched

case_w  = 66.8;         // the cavity's O60 plus 2 x 3.4 of wall. Was 66.0 at a 3.0 wall: the case grew
                        // 0.8 across so the joint's lip could sit flush with its surface (ADR-024),
                        // which leaves the board 1.19 mm of clearance a side instead of 1.00
straight = case_h - case_w;    // 83.20: the capsule's straight side, z_btm to z_top, from the height above
                        // (it was 30.00 at 96.80, and 98.00 at the 164.80 that read too long)
case_d  = 58.7;         // the unit's depth 47.30 (feet peeled off) + the front gap at its face (6.20)
                        // + the back gap (1.80) + the plate (3.40) = 58.70, so it follows unit_h one
                        // for one. Was 58.0, then 58.4 when the shell grew to 3.4. DECIDED: the
                        // assembled unit goes in whole. Was 49 when the plan was a bare board and our
                        // own chamber
wall    = 3.4;          // was 3.0. The extra 0.4 a side is what lets the lap's lip sit FLUSH with the
                        // case's own surface instead of standing 0.40 proud as a ridge on the outside
                        // (the user's call: "fica feio"). It also takes the base's rim at the lap from
                        // 1.30 to 1.70 mm. The cavity does not move: still O60, 1.25 mm around the
                        // O57.5 unit (ADR-020)
wall_front = 3.0;       // the FRONT wall stays 3.0, so the crown's inner surface, the grille field's
                        // depth and the unit's seat keep the geometry they were designed with. At 3.4
                        // the inner crown would recede to 6.50 at the unit's rim and the seat's own
                        // plane (6.25) would end up inside the wall -- which is exactly how the
                        // fitcheck caught this: 1.30 mm3 of the unit's ghost buried in the lid
r_end   = case_w / 2;   // 33.4: radius of both ends
z_btm   = r_end;                       // 33.4: centre of the bottom semicircle
z_top   = case_h - r_end;              // 63.4: centre of the top semicircle
crown_s = 5.0;                         // sagitta of the front crown (convex front, ADR-015)
crown_r = (pow(r_end, 2) + pow(crown_s, 2)) / (2 * crown_s);   // 114.06

// The joint is `joint_y` (8.0), defined with the lap further down, because that is where its three
// numbers come from. It used to be 27.5 here, as `split_y`: a flat contact, and neither the lip nor
// the screws of review 3 would work there.
inner_d = case_d - wall;               // 55.30: inner face of the back plate
cav_x   = r_end - wall;                // 30: inner radius; the ends share the outside centres
cav_y0  = wall_front;                  // 3.0: inner apex of the crown, at the front wall's thickness
crown_in = crown_r - wall_front;       // 111.06: its radius, so the front wall is 3.0 and not the shell's

// The three board standoffs (r = 23.75 at -36.1, +36.1, 180 degrees) leave exactly three gaps
// against the wall: around 0 degrees (+X side), 108 degrees (upper left) and 252 degrees (lower
// left). Every joint boss, and every feature that has to reach the back plate, lives in one of those three
// gaps, because the board's 57.63 fills the rest of the back plate. Nothing else fits behind it.
//
// With the bottom end round, the cavity narrows fast below z = 33.4 (at z = 8 it is only +-16.0),
// so the board also has to sit high enough that its 57.63 clears the curve: at its centre height
// of 37.4 mm the clearance is 1 mm a side, and it is the sides, not the floor, that decide.

// The inner face of the front is the crown, so it recedes as it goes out: at the speaker's
// radius (21.65) it sits at y = 5.54 instead of 3.40. A flat speaker face has to clear that,
// which is why it starts at 5.65 and why step 1 spot-faces a flat seat into the crown.
spk_cy   = 15.90;       // speaker front face at 5.65, then half its depth (bare-parts ghost)
board_cy = 30.60;       // board front face at 30.00: 4 mm behind the speaker (bare-parts ghost)
board_cz = 37.40;       // board centre height (bare-parts ghost)
spk_cz   = 26.40;       // speaker centre height (bare-parts ghost)

eps = 0.01;
$fa = 2;
$fs = 0.4;

// --------------------------------------------------------- features: grille (lid, lower half)
// The unit brings its own grille behind the disc face, and the case's front is CLOSED over it: a
// recessed field of through holes, so the sound leaves through ours and then through the unit's. The
// microphones no longer share this field: they have their own two ports through the back plate (the
// microphone block further down), which is what stops the speaker from firing straight into them.
grille_od    = 44.0;    // the field, inside the unit's own O46 grille area
grille_rec   = 0.80;    // recess behind the crown's apex: makes the drip lip and a flat print face
grille_hole  = 2.0;     // hole diameter
grille_pitch = 4.5;     // hole pitch; the grid is clipped to a circle of 4 cells
grille_tilt  = 15.0;    // holes tilted so their outer end is lower and water runs out
// The unit is held axially by two things: this flat seat in the lid (the disc's face presses on it)
// and the pads on the back plate pushing it forward. With the front closed over the unit, nothing can
// come forward any more, so the seat's only job is to be flat and to stop the speaker leaking sideways.
unit_seat_d   = 53.0;   // seat diameter: the disc's O52 plus a shoulder
unit_pad_d    = 8.0;
unit_pad_r    = 23.0;   // clear of the vendor's O1 holes (r <= 8.9) and of the O57.5 edge
unit_pad_h    = 1.75;   // the gap behind the unit is 1.80: 0.05 mm of relief so the fit check still
                        // proves the unit clears. In the build a 1 mm foam pad goes here, which also
                        // seals the disc against the seat: that seal is what keeps the speaker out of
                        // the cavity the microphones breathe.

// --------------------------------------------------- the unit's cradles (base, at both ends of it)
// ADR-028 / ADR-029. The pads above hold the unit axially, but nothing touches its sides: the cavity is
// a O60 bore and the unit is a O57.50 body, so 1.25 mm of daylight rings it and it can slide, rattle
// and -- with the lid off -- drop out. Two BANDS of arcs do the locating, one at each end of the unit:
// 35 degrees either side of the +/-X directions, hugging at a quarter of a millimetre. The ring that
// used to hold the back end (the collar, ADR-020) is OUT: its bore was O57.90 against the unit's
// O57.50 -- 0.20 mm a side, a closed 360 degree ring with nothing to give -- and the printed part was
// too tight to take the unit at all (2026-09-28, the user's call). They are arcs and not a full ring
// either (also the user's call): the top and bottom of the bore are left alone.
cradle_a      = 35.0;   // half the arc, measured about the +/-X directions on the unit's axis
cradle_hug    = 5.00;   // the band that hugs at the design clearance, at each end of the unit
cradle_slope  = 0.84;   // rise per mm of depth: 40 degrees, inside the 45 the print rules allow. The cone
                        // that cuts it runs 0.50 mm past each band's end (that overshoot is what keeps
                        // the subtraction off the material's own face), so the slope it ACTUALLY cuts
                        // is 0.798 per mm -- 38.6 degrees. Measured on the mesh (part = "cradles"):
                        // 29.359 at y = 16.50 and 29.758 at 17.00, 0.40 per half millimetre
cradle_clr    = 0.50;   // radial clearance to the unit's cover. Was 0.25, the collar's 0.20 one step up,
                        // and the print proved it too tight at the mouth: the unit has to find the bore
                        // with its rim at an angle, and 0.25 all round is a 0.50 hole on a 57.50 cover
                        // that goes in by hand. 0.50 is A' of the three options put to the user on
                        // 2026-10-24 (A' takes 390.10 mm3 out of the base); it is the widest that
                        // still holds -- 1.00 mm of total play, and each band keeps its full 5.00 mm of
                        // bore at the unit's end (cradle_hug)
cradle_lead   = 1.20;   // the lead-in bevel at each band's mouth (45 deg) -- the front band's faces
                        // the unit's rim, the back band's faces its back end, so what the unit finds is
                        // a mouth and not a step. Was 0.40: with 0.50 of clearance a 0.40 bevel barely
                        // shows, and this is the bevel that does the guiding
cradle_r_in   = unit_dia / 2 + cradle_clr;                  // 29.25: the hugging surface
cradle_r_out  = cradle_r_in + 15;                           // 44: a bound only, body() clips it
cradle_ramp_r = cradle_r_in + 9.5 * cradle_slope;           // 36.98: wider than the bore's own radius
                        // anywhere in the arc (30 / cos 35 = 36.62), which is what makes a ramp fade to
                        // nothing instead of ending on the ledge a printer would have to bridge
// The FRONT band (ADR-028), the one the print proved: its face at the mouth, its ramp leaning away from
// the mouth as the depth grows, and a bevel at that face.
cradle_y0     = 11.05;  // the mouth-side face. NOT nearer the mouth: the joint's band runs to
                        // y = 11.01 (the base's recess, cut over joint_y +/- eps), and a cradle that
                        // reached into it left the recess cut with coincident faces to work on and the
                        // boolean came back with the ring still in place. 0.04 clear of it, and still
                        // the front quarter of a 50.70 deep base.
cradle_y_full = cradle_y0 + cradle_hug;                     // 16.05: where the ramp takes over
cradle_y_end  = cradle_y_full + 9.5;                        // 25.55: past this the front band adds
                        // nothing
// The BACK band (ADR-029), the collar's replacement: the front band's own profile, TRANSLATED to the
// other end of the unit -- not mirrored, and the difference is the print's. The base prints bedded on
// its back plate, so the deep end of the case is the FIRST layer printed (ADR-028 has this the right way
// round: "the cradle's deep end is printed first"). A band whose hug sat at its deep end would begin life
// as a ledge hanging over the void -- 1.00 mm of it at the +/-X directions, and over 6.00 mm at the arc's
// edges, where the cavity's wall is further from the unit's axis -- which is exactly what ADR-028's ramp
// exists to avoid. A first cut here was that mirror (2026-09-28) and the review caught it on sight.
// Translated, the ramp climbs away from the mouth into the deep end and the band lands on the cavity's
// floor, so its own deepest layer is the plate's surface: nothing hangs, and the unit's back end still
// finds a lead-in bevel exactly like the front band's.
rear_y0       = 48.30;  // its mouth-side face, and the first thing the unit's back end meets: 5.20 mm
                        // short of the unit's own back face (53.50), so the 5.00 mm of hug behind it
                        // sits on the unit's last 5 mm -- the skirt the collar gave (3.20) and more
rear_y_full   = rear_y0 + cradle_hug;               // 53.30: where the hug ends and the ramp starts
rear_y_end    = inner_d;                            // 55.30: the cavity's floor. The ramp runs into it
                        // and is cut off there -- 2.00 mm of rise, r = 29.25 to 30.85 at the +/-X
                        // directions, where it fades out entirely at 54.55 -- so the band's deepest
                        // material is the plate's own face. It is also 17 mm clear of the vent's mouth
                        // on the -X side (y = 29.35 +/- 2.00), which `probe_vent` keeps honest anyway

// --------------------------------------------------------- features: button (lid, upper half)
// A bought 22 mm panel switch (ADR-018) seals against a FLAT land, and the front face is convex:
// so the cutout gets a spot-faced land outside (for the switch gasket) and another inside (for the
// nut), which also keeps the wall between them a uniform 3.3 mm.
btn_sw      = 22.0;     // the switch's own cutout (ADR-018): O22 through its thread
btn_clr     = 0.10;     // clearance in the cutout, the user's call (2026-10-24): 0.05 a side. Under rule
                        // 6's 0.2 tight fit, on purpose -- the switch's own gasket is what seals the
                        // hole, so the plastic only has to let the body through without scraping
btn_cut     = btn_sw + btn_clr;   // 22.10: what the lid is actually cut with. The lands below are NOT
                        // keyed to it: they are set by the switch's gasket and nut, so widening the
                        // hole moves neither, and the land's annulus around the hole widens with it
btn_land    = 25.0;     // outer land diameter: the switch gasket's seat, and now the flange's (ABA)
                        // 2026-10-24, the user's call: 25.00, so the flange drops into a pocket whose
                        // FLOOR is flat at y = btn_land_y. Was 29.00, chosen to be flat "gasket and
                        // enough" and not 31 for the ceiling -- with 25 that margin only grows. What
                        // the 4 mm cost: the annulus left around the 22.10 hole goes 3.50 -> 1.45 mm,
                        // still over rule 3's 1.20. Depth of the pocket at its rim (r = 12.50) is
                        // 0.51 mm, not 1.20: the crown is at y = 0.687 there, so that is how far the
                        // floor sits under the surface at the edge. The floor itself is FLAT, which
                        // is what a flange sits on; only the edge depth varies
btn_land_in = 30.0;     // 76 the inner land tops out at 91 and the cavity's ceiling is at 93, so the
                        // wall above the hole keeps 2 mm of material instead of reaching zero
btn_land_y  = 1.20;     // outer land plane: 1.20 mm into the crown at its apex. A round-over at the
                        // pocket's mouth was tried twice on 2026-10-25 and both were rejected: a torus
                        // tangent to the SEAT cut the face at an angle, and the arc tangent to BOTH
                        // needed the pocket 0.50 deeper (1.70) to have room -- and the user still read
                        // it as a step in the wrong place. Dropped: the mouth keeps its 90 degree edge,
                        // and this stays where ADR-033 left it
btn_land_in_y = 4.50;   // inner land plane: uniform 3.3 mm of wall between the two
// btn_cz is a KNOB, set with case_h at the top of the file; see the block there for its floor and why.

// ------------------------------------------------------------------- helpers

module prism_xz(depth, y0 = 0) {
    // Extrude a 2D shape drawn in (x = width, y = height) along the case's Y (depth).
    translate([0, y0 + depth, 0]) rotate([90, 0, 0]) linear_extrude(height = depth) children();
}

module prism_xy(h, z0 = 0) {
    // Extrude a 2D shape drawn in (x = width, y = depth) along the case's Z (height). The gland's boss
    // is this kind of prism: its own axis is the case's Z, so its cross-section is the case's XY.
    translate([0, 0, z0]) linear_extrude(height = h) children();
}

module outline_outer() {
    // A capsule: semicircle at each end, two straight sides, 30 mm of straight between them.
    union() {
        translate([-r_end, z_btm]) square([case_w, z_top - z_btm]);
        translate([0, z_btm]) circle(r = r_end);
        translate([0, z_top]) circle(r = r_end);
    }
}

module outline_inner() {
    // Same shape, offset inwards by the wall: radius r_end - wall = cav_x (30), same end centres.
    outline_offset(wall);
}

module outline_offset(d) {
    // The capsule offset INWARDS by d -- d negative grows it OUTWARDS -- the ends' radius reduced by
    // d with the same end centres. outline_inner() is this at d = wall. The lap uses it twice: at
    // lap_step, for the lip's inner edge, and at -lap_proud, for the lip's outer surface.
    union() {
        translate([d - r_end, z_btm]) square([2 * (r_end - d), z_top - z_btm]);
        translate([0, z_btm]) circle(r = r_end - d);
        translate([0, z_top]) circle(r = r_end - d);
    }
}

// The capsule's own OUTER surface at a given z: r_end out on the straight band (the flat sides), and the
// end circle's radius where an end curves away -- which end by which half of the case the z falls in.
function face_x(z) = (z > z_btm && z < z_top) ? r_end : sqrt(pow(r_end, 2) - pow(z - (z > z_top ? z_top : z_btm), 2));

// The same for the INNER surface (the cavity's wall), cav_x out on the straight band. It exists because
// a carrier's gusset is tall enough to span both regions: before ADR-034 the M3 pair sat above z_top, in
// the top end's circle, and the wall was a sqrt of a positive number; with the case grown, the pair is
// deep inside the straight band, where the old expression took the sqrt of a negative and the gusset came
// out as nan (it cost fitcheck_pair, fitcheck_joint and probe_carrier to catch it).
function cav_face_x(z) = (z > z_btm && z < z_top) ? cav_x : sqrt(pow(cav_x, 2) - pow(z - (z > z_top ? z_top : z_btm), 2));

module crown_outer() { translate([0, crown_r, -1]) cylinder(r = crown_r, h = case_h + 2); }
module crown_inner() { translate([0, crown_r, -1]) cylinder(r = crown_in, h = case_h + 2); }

// ADR-034, option B: the shell is now the OPENING of the two prisms by a ball of radius front_bezel_r --
// erode both prisms by r, dilate by the same ball. Morphologically that rounds EVERY convex edge of the
// shell by exactly r and leaves every flat face exactly where it was, and it does not care which two
// surfaces meet at the crease. That is why it is the only construction that also takes the crease over
// the two DOMES (73 degrees opening to 90 at each apex): a section-based fillet cannot, and three of them
// were built and rejected -- see docs/decisions.md. Set front_bezel_r = 0 to get the old sharp shell.
front_bezel_r = 2.00;
bezel_fn     = 24;      // facets around the dilating ball. The ball has to REACH the original surface, and
                        // a polyhedral ball falls short of its own radius between vertices: at $fn = 10 the
                        // front's apex came out at y = 0.098 instead of 0.00, i.e. exactly r(1 - cos 18).
                        // 24 puts that error at 0.017 mm and costs nothing: the whole base still renders in
                        // 0.2 s, because the core is one convex intersection and Manifold does it fast

module arete_prisms(r) {
    // the two prisms eroded by r: the capsule's outline in by r, the crown's cylinder smaller by r
    intersection() {
        // the prism is also SHORTENED by r at each end: the offset works on the 2D outline only, so
        // without this the prism would still run 0..case_d and the dilating ball would push the case
        // 1.90 mm deeper at the back (measured: the base came out at 60.602 and +14 070 mm3)
        prism_xz(case_d - 2 * r, r) outline_offset(r);
        translate([0, crown_r, -1]) cylinder(r = crown_r - r, h = case_h + 2);
    }
}

module body() {
    if (front_bezel_r <= 0) {
        intersection() {
            prism_xz(case_d) outline_outer();
            crown_outer();
        }
    } else {
        minkowski() {
            arete_prisms(front_bezel_r);
            sphere(r = front_bezel_r, $fn = bezel_fn);
        }
    }
}

module cavity() {
    intersection() {
        prism_xz(inner_d - cav_y0, cav_y0) outline_inner();
        crown_inner();
    }
}

module keep_above(y0) { translate([-500, y0, -500]) cube([1000, 1000, 1000]); }
module keep_below(y0) { translate([-500, y0 - 1000, -500]) cube([1000, 1000, 1000]); }

module sector_xz(r_in, r_out, a0, a1, cz, y0, h, n = 24) {
    // A wedge of an annulus, drawn in the (x, z) plane around (0, cz) and extruded along Y.
    prism_xz(h, y0) translate([0, cz]) polygon(concat(
        [[r_in * cos(a0), r_in * sin(a0)]],
        [for (i = [0:n]) [r_out * cos(a0 + (a1 - a0) * i / n), r_out * sin(a0 + (a1 - a0) * i / n)]],
        [[r_in * cos(a1), r_in * sin(a1)]]));
}

// ------------------------------------------------- the unit's seat and the grille (lid)

module unit_seat_cut() {
    // Spot-faces the inner face of the front flat, so the unit's grille disc has a plane to sit on.
    // 0.05 mm behind the ghost's face: without it the two surfaces are coplanar and the boolean
    // intersection grows slivers instead of reporting a clean empty.
    translate([0, unit_face_y + 0.05, unit_cz]) rotate([-90, 0, 0])
        cylinder(d = unit_seat_d, h = 20);
}

module grille_hole_cut(d) {
    // Same axes for the cut and for the probe, only the diameter changes: 5x5 cells clipped to a
    // circle, tilted so the outer end is lower than the inner one (ADR-018: water runs out). 10 mm
    // of length, because in front of the seat the wall is up to 6.2 mm thick.
    for (ix = [-4:4], iz = [-4:4])
        if (ix * ix + iz * iz <= 16)
            translate([ix * grille_pitch, -1, unit_cz + iz * grille_pitch])
                rotate([-(90 - grille_tilt), 0, 0]) cylinder(d = d, h = 10);
}

module grille_cut() {
    // The field is a spot-face: it gives the drip lip around it and, when the lid prints lying on its
    // face, a flat area instead of one line of contact.
    translate([0, grille_rec - 25, unit_cz]) rotate([-90, 0, 0]) cylinder(d = grille_od, h = 25);
    grille_hole_cut(grille_hole);
}

module unit_pads() {
    // Three pads, 120 degrees apart, pushing the unit's cover forward onto the seat. They are the only
    // thing holding it now: the front is closed over the unit, so it can no longer come out forward.
    for (a = [0:120:240])
        translate([unit_pad_r * cos(a), inner_d - unit_pad_h, unit_cz + unit_pad_r * sin(a)])
            rotate([-90, 0, 0]) cylinder(d = unit_pad_d, h = unit_pad_h + eps);
}

module unit_cradle_y_slab(y0, y1) {
    // A band's own depth band, and the only place any of it is allowed to live: without this the
    // subtraction below would eat into the base's front wall on its way to the bore.
    prism_xz(y1 - y0, y0) square([200, 200], center = true);
}

module unit_cradle_keepout_slab(y0, y1) {
    // The keep-out's own band: 0.05 proud of the cradle's at both ends. The two bands must NOT be
    // coplanar -- exactly coincident faces are how CGAL hands back a zero-thickness sheet instead of a
    // clean subtraction, and here that showed up as the arc's own corners surviving at r = 28.5.
    prism_xz(y1 - y0 + 0.1, y0 - 0.05) square([200, 200], center = true);
}

module unit_cradle_keepout_front() {
    // What the front cradle must NOT occupy: the unit's cover plus `cradle_clr`, and then the print
    // ramp, which is the same surface lifting away as the depth grows. Subtracting it from the case's
    // own solid means the cradle cannot poke out of the shell, and the ramp costs no extra geometry:
    // the steepest face it leaves is `cradle_slope`, 40 degrees, under the 45 the rules allow.
    intersection() {
        union() {
            // the lead-in: 0.40 wider over its own length, so the bevel is 45 degrees at the mouth
            translate([0, cradle_y0 - 1, unit_cz]) rotate([-90, 0, 0])
                cylinder(r = cradle_r_in + cradle_lead, h = 1 + cradle_lead + eps, $fn = 128);
            // the hug itself: the unit's cover plus the clearance, flat along the arc
            translate([0, cradle_y0 + cradle_lead, unit_cz]) rotate([-90, 0, 0])
                cylinder(r = cradle_r_in, h = cradle_hug - cradle_lead + eps, $fn = 128);
            // the ramp: same axis, from the clearance out to `cradle_ramp_r` at the deep end
            translate([0, cradle_y_full, unit_cz]) rotate([-90, 0, 0])
                cylinder(r1 = cradle_r_in, r2 = cradle_ramp_r,
                         h = cradle_y_end - cradle_y_full + 0.5, $fn = 128);
        }
        unit_cradle_keepout_slab(cradle_y0, cradle_y_end);
    }
}

module unit_cradle_keepout_rear() {
    // The back band's keep-out: the front one's three pieces, translated to the other end of the unit.
    // Everything that faces the unit is built the same way -- the lead-in bevel at the mouth, the hug at
    // the clearance, the ramp behind them -- and only the depth band moves, which is what leaves the
    // band's lowest layer sitting on the cavity's floor instead of hanging over the void.
    intersection() {
        union() {
            // the lead-in: 0.40 wider over its own length, so the bevel is 45 degrees at the mouth
            translate([0, rear_y0 - 1, unit_cz]) rotate([-90, 0, 0])
                cylinder(r = cradle_r_in + cradle_lead, h = 1 + cradle_lead + eps, $fn = 128);
            // the hug itself: the unit's cover plus the clearance, flat along the arc. It runs 0.50 past
            // `rear_y_full`, where the ramp takes over, so the two pieces never meet on a coplanar face
            translate([0, rear_y0 + cradle_lead, unit_cz]) rotate([-90, 0, 0])
                cylinder(r = cradle_r_in, h = cradle_hug - cradle_lead + 0.5, $fn = 128);
            // the ramp: same axis, from the clearance out to `cradle_ramp_r`, running past the floor.
            // The band's own slab cuts it off at the floor, so what the print sees is 2.00 mm of rise
            translate([0, rear_y_full, unit_cz]) rotate([-90, 0, 0])
                cylinder(r1 = cradle_r_in, r2 = cradle_ramp_r,
                         h = 9.5 + 0.5, $fn = 128);
        }
        unit_cradle_keepout_slab(rear_y0, rear_y_end + eps);
    }
}

module unit_cradle_band(y0, y1) {
    // One side of one band. Three clips in a row: the case's own solid (so nothing can stand proud of
    // the shell), minus the unit's room and the band's own ramp -- that is `children(0)`, the band's
    // keep-out -- then the arc, then the depth band. The arc's inner radius sits 0.05 clear of the
    // keep-out, so the surface that actually faces the unit is the keep-out's own cylinder and not the
    // wedge's chord.
    intersection() {
        difference() {
            body();
            children(0);
        }
        sector_xz(cradle_r_in + 0.05, cradle_r_out, -cradle_a, cradle_a, unit_cz, -10, case_d + 20, 32);
        unit_cradle_y_slab(y0, y1);
    }
}

module unit_cradles() {
    // Four arcs: both sides, at both ends of the unit. The pair about X is a mirror, the back pair is the
    // front pair TRANSLATED along the depth (not mirrored: see the band's parameters -- the print decides
    // which way round it goes), and together they are the only thing that touches the unit sideways:
    // `fitcheck` proves the 0.25 mm of clearance round the whole cover, and `fitcheck_joint` with
    // `fc = "cradles"` bites the four arcs on their own.
    unit_cradle_band(cradle_y0, cradle_y_end) unit_cradle_keepout_front();
    mirror([1, 0, 0]) unit_cradle_band(cradle_y0, cradle_y_end) unit_cradle_keepout_front();
    unit_cradle_band(rear_y0, rear_y_end + eps) unit_cradle_keepout_rear();
    mirror([1, 0, 0]) unit_cradle_band(rear_y0, rear_y_end + eps) unit_cradle_keepout_rear();
}

// ---------------------------------------------------------- button land and cutout (lid)

module button_cut_hole(d) {
    translate([0, btn_land_y - 8, btn_cz]) rotate([-90, 0, 0])
        cylinder(d = d, h = 8 + (btn_land_in_y - btn_land_y) + 1);
}

module button_lands_cut() {
    // Two flat spot-faces: the switch gasket -- and now the flange -- seals on the outer one, the nut
    // was meant to clamp on the inner one. MEASURED 2026-10-24, and the second half of that sentence
    // is not true of the part: the cavity's front surface is the crown's INNER surface, which runs
    // 3.00 at the centre to 3.99 at r = 15, so material ends between 1.21 and 3.95 and the Ø30 cut at
    // y = 4.50 removes air. The wall the button hole crosses is 2.35 mm at its rim (ray in +Y at
    // x = 11.10: 1.21 -> 3.56), not the 3.30 between the two land planes, and a nut would land on
    // the arch with ~1.0 mm of sagitta over Ø30. Left as it is (the outer land is what seals); the
    // fix, if it is wanted, is a PAD added out to 4.50 in the annulus Ø22.2..Ø30, not a cut.
    translate([0, btn_land_y - 25, btn_cz]) rotate([-90, 0, 0]) cylinder(d = btn_land, h = 25 + eps);
    translate([0, btn_land_in_y, btn_cz]) rotate([-90, 0, 0]) cylinder(d = btn_land_in, h = 25);
}

// ------------------------------------------------- PROPOSED: the joint and the screws (2026-09-25)
// Not cut yet: this block is the plan, and the render view `screwplan` draws it.
// CORRECTED (2026-09-25), on review: no boss on the back plate's outer face. The head seats on the
// plate's inner face, 3 mm off the wall, which is what "rente" means here. The plate is 3.4 mm now (it
// was 3.0), so a O8 counterbore 1.5 mm deep on the inner face plus a low or button head M4 (2.2 mm
// tall) is the combination that works: 1.9 mm of plate left, 0.7 mm of head in the 1.8 mm gap behind
// the unit. A countersunk M4 (2.35 mm) would leave 1.05 mm of plate -- 0.65 when the plate was 3.0 --
// which is still under rule 3's 1.2, so the counterbore stays the way to go. The numbers come
// from working the case's own clearances backwards, and one of them decides the whole layout.
//
// The joint moves to y = 8 (CUT 2026-09-26). At 27.5 it is 27.5 mm behind the front face: a screw
// through the front wall would need M3 x 30 and 17 mm of plastic to cross. At 8 the front part is a
// shallow cap, the screws are M3 x 12 -- the length the BOM already lists and the one the holes below
// are cut for -- and the unit is carried by the deep back part. Everything already modelled survives
// the move: the seat is at 6.25, the grille field spans 3.0 to 6.25, the button's lands sit at 1.2 and
// 4.5 -- all inside 8 -- and the switch's 30 mm body passes through into the back part's cavity, which
// is open air at (0, 76).
//
// The "lábio": a half-lap, in the form the user asked for, with the LID carrying the lip and the BASE
// the recess it drops into, all the way round the joint's contour. The first proposal here had it the
// other way round -- the base's skirt lapping over the lid's rim -- and that does not work at lap_d
// 3.0: the lap's forward end then lands exactly where the crown's own surface reaches the case's full
// 33 mm radius (x = 33 at y = 5.0), so the lid's shell there thins to a feather between the crown and
// the cut. Carrying the lip on the LID puts the whole lap BEHIND the joint plane, in the straight
// sided part of the case, and the crown is never involved.
//
// A true tongue and groove -- a ring standing out of one face into a groove in the other -- does not
// fit this case. The groove needs two walls, 1.2 + 1.4 + 1.2 = 3.8 mm, against the 3.4 mm shell (and the
// 0.4 that the shell did grow went OUTWARD, on the user's call, to make the lip flush -- see ADR-024), and the
// wall cannot be thickened inwards at the joint because the Ø57.5 unit is 1.25 mm from the cavity at that
// height (ADR-020). The half-lap SPENDS the wall instead of adding to it: 1.5 mm of lip and 1.7 mm of
// rim, 0.2 mm of radial clearance between them (rule 6's tight fit), both above rule 3's 1.2 mm.
//
// The lip sits FLUSH: lap_proud is 0.0, and it was 0.40, which stood the lip 0.40 mm proud of the case
// as a ridge on the outside. The user's call, 2026-09-26 ("fica feio"), and the price is paid by the
// wall: 3.0 to 3.4, so the case grew 0.8 mm across (66.8 x 96.8) and the lip's own outer surface IS the
// case's surface. Nothing protrudes and nothing steps -- the parting line is the only thing to see.
//
// What that gives up is the drip shadow the 0.40 was doing: water now runs straight across the parting
// line instead of falling off an overhang 1.90 mm outboard of the mouth of the gap. What is left to stop
// it is the mouth itself -- 0.20 mm, which water enters by capillary action -- and then the whole
// 3.00 mm of lap to climb and the shoulder at the joint plane, where the gasket ring goes (ADR-017). If
// the film at the mouth ever shows up as a problem in use, a 0.40 mm deep rain groove on the parting
// line buys the break back without a ridge; it is not cut because it was not asked for.
//
// The shoulder is 1.70 mm now -- the wall is 3.4 and the recess spends 1.70 -- and still too narrow to
// groove: a 1.00 mm groove would leave 0.35 mm of wall on each side. So the ring lies flat on it and
// the two screws squeeze it. Drawn as of 2026-09-26 (gasket()): 1.70 mm wide, 1.00 mm of TPU 95A
// printed soft (closed-cell silicone foam until 2026-09-26 -- ADR-024's amendment), squeezed 30 percent
// (ADR-017): the joint's closed gap is 0.70, the lid ends up
// that far forward of the printed plane, and the lip reaches 2.30 into the recess instead of 3.00.
joint_y   = 8.0;        // CUT 2026-09-26: was 27.5, and the M3 x 12 screws already cut assume it
lap_d     = 3.0;        // how far the lip reaches back past the joint plane
lap_step  = 1.5;        // the lip's own thickness: the outer 1.5 mm of the lid's 3.4 mm wall
lap_gap   = 0.2;        // radial clearance: the base's rim keeps the inner 1.7 mm and the lip slides on
lap_proud = 0.0;        // FLUSH: the lip does not stand off the case's surface. Was 0.4 -- see above
gasket_y  = joint_y;    // the gasket ring's shoulder, now the face at the joint plane itself: the lap
                        // moved the sealing face off the dome's brim and onto this 1.70 mm annulus
gasket_od = lap_step + lap_gap;   // 1.70: the ring's outer edge IS the rim's outer edge, so what
                                  // separates it from the lip is the lap's own 0.20 mm
gasket_id = wall;       // 3.40: and its inner edge is the case's inner surface
gasket_t  = 1.00;       // free thickness. PRINTED IN TPU 95A (2026-09-26; closed-cell silicone foam
                        // before that -- ADR-024's amendment). Print it soft (2 walls, 10 to 20 % infill,
                        // 2 top/bottom layers) so the two M3 screws can actually take the 30 % below: a
                        // solid TPU ring would need far more force than they can put into printed ASA.
                        // If solid is wanted, drop this to 0.80 and the squeeze becomes 12 percent
gasket_squash = 30;     // percent of it the two screws take out (ADR-017: about 30 percent)
gasket_gap = gasket_t * (1 - gasket_squash / 100);   // 0.70: the joint's CLOSED gap, i.e. how far the
                        // lid ends up forward of the printed joint plane, with the ring squeezed in
                        // between. Nothing bottoms out for it: the 3.00 mm lip reaches 2.30 into the
                        // base's 3.00 mm recess once closed. That is the price of a flat ring -- and
                        // the reason there is no groove, which ADR-024 answers at 1.70 mm.

// The screws, and why they are NOT spread evenly around the loop:
//  - the ring is 3.4 mm thick (wall) and the case is 66.8 wide, so a screw head needs 6.3 mm: there is
//    nowhere in the ring for a countersink, at any angle;
//  - so a screw has to go through the lid's shell (3.4 mm thick, a 1.65 mm countersink leaves 1.75)
//    into material BEHIND it, and that material can only be a boss standing inward from the wall;
//  - a boss standing inward collides with the unit (O57.5 in a O60 cavity: a 1.25 mm annulus) everywhere
//    the unit is widest, which is the whole lower half. The unit's circle is what sets it: a boss
//    needs ~5 mm of width and the room for it only appears at z >= 47 and, cleanly, above z = 62.2;
//  - the back plate cannot take the joint's screws either: it is mortared against the wall.
// So six M3 in the upper two thirds, and the bottom of the loop holds on the mortar and the lap.
screw_m3 = [[27.5, 48], [-27.5, 48], [24, 66], [-24, 66], [13, 88], [-13, 88]];
screw_m3_d = 3.4;       // clearance hole through the lid, self-tapping pilot in the base's boss
screw_m3_sink = 1.65;   // countersunk head, flush with the dome (ISO 10642 / DIN 7991)

// The base to the wall. These go through the back plate from inside, so their heads must stay out
// of the unit's way: the gap behind the unit is 1.80 mm, so each head sits in a 1.5 mm pocket in
// the plate's inner face.
// WHERE (user's call, 2026-09-26): a quarter of the case's height up from the floor and a quarter
// down from the top, on the centre line. In X they were already there -- the old 26 mm radius at 90
// and 270 degrees lands on x = 0 too -- so only Z moved, from 7/59 to 24.2/72.6. Two things improve and
// one gets slightly worse. Better: the pair is now symmetric about the case's own centre (48.4), so
// the hanging weight reaches the screws as shear instead of loading one of them with a moment -- at
// 7 and 59 their centre sat at 33.4, below the mass. Better again: at 24.2 the screw is 9.2 mm off the
// unit's axis, so its head (O8, reaching 13.2) is nowhere near the bore's wall at 30.0 -- which is what
// retired the collar's O9 windows (ADR-020; the collar itself is out now, ADR-029) -- while still
// landing in the 1.8 mm gap behind the unit, and at 72.6 it is clear
// ABOVE the unit (top edge 62.15) and below the switch's body (y = 31.2), so it is reachable with the
// unit already installed. Worse: 48.4 mm between them instead of 52, a little less leverage against
// tipping -- the price of the symmetry, and a small one.
m4_z = [case_h / 4, case_h - case_h / 4];   // 24.2 and 72.6: the quarter points
m4_x = 0.0;                                 // the centre line
screw_m4_d = 4.5;       // clearance for M4 (nylon plug in the masonry)
pocket_m4  = 1.50;      // REVIEW 2: 1.5 mm deep is what the corrected note says: 1.9 mm left

// ------------------------------------------------- REVIEW 3: socket head screws into brass inserts
// (2026-09-25, third review.) Two changes, both from the user's review of review 2, and together they
// replace the rib:
//   - the fastener is a SOCKET HEAD CAP SCREW (ISO 4762 / DIN 912), stainless A2 into a brass insert
//     (ADR-017), not the countersunk one. Its head is CYLINDRICAL, O5.5 x 3.0, so the lid gets a
//     cylindrical counterbore with the head down inside it: nothing stands proud of the case;
//   - the rib becomes a round PILLAR standing off the back plate, carrying the brass insert that the
//     screw bites. No self-tapping into a rib.
//
// Where the pair goes: the unit's circle (O57.5, centre (0, 33.4)) and the switch's body (O22, centre
// (0, 76)) leave a corridor on either side of the centre line. REVIEW 2 put the screw at (17, 68);
// with a O8.2 boss around it on the lid's inner face the gap to the switch's O30 nut flange drops to
// 0.09 mm, which is contact. The pair moves to (18, 67): 1.4 mm to that flange, 3.0 mm to the unit's
// collar as it stood then (out now: ADR-029), 8.9 mm to the cavity's side wall, and what carries the
// insert there (the pillar then, the gusset now, ADR-031) clears the switch's body by 4.2 mm.
m3b        = [18.0, btn_cz - m3b_dz];   // 70.00: m3b_dz below the button, in the corridor between the
                        // unit and the switch's body, so it rides with the button (ADR-034). At 70.00 the
                        // pair straddles the middle of a 150.00 case: 74.70 against 75.00
m3b_d      = 3.40;      // clearance hole for M3 through the lid's boss
m3b_head_d = 5.70;      // counterbore: the DIN 912 M3 head is O5.5 x 3.0, plus 0.05 a side
m3b_head_h = 4.40;      // counterbore depth (2026-10-25, was 3.20): the head sinks 1.40 below the
                        // crown instead of 0.20, and that 1.40 is the cap's thickness. The wall is
                        // only 3.01 here, so the counterbore broke through it even at 3.20: the seat
                        // is the boss below, not the wall. Floor at 5.86, boss material under it 1.61
                        // (rule 3: 1.20). Ceiling on this knob is 4.81 -- beyond that the boss has
                        // nothing left under the head for it to clamp.
m3b_boss_d = 8.20;      // the lid's internal boss: 1.25 mm of wall around the counterbore (rule 3)
m3b_boss_h = 3.00;      // leaves 1.64 mm of material under the head, which is what the head clamps
m3b_shank  = 12.0;      // M3 x 12 socket head, the length the BOM already lists

// THE CAP (2026-10-25, his ask): once the screws are in, the two counterbores are plugged, so the front
// reads as one surface -- "quero fazer uma tampinha, para aparafusar, e depois fechar o buraco".
//
// The cap is a SLICE OF THE CROWN, not a disc with a flat top. Its top face is cut by the case's own
// front cylinder, so it continues the surface to the thousandth: no step to sand, no spot-face to hide,
// nothing to align -- the only witness is the seam of its own O5.50 circle, and that seam sits in the
// same 1.4 degrees of slope the front already has. Its BOTTOM is flat, and flat does two jobs: it is
// what the cap stands on while printing (on the bed, since the lid prints on its face, the cap's bottom
// is already the -Y side), and it is what stops it -- the bottom lands on the socket head's own top
// face, which sits exactly cap_h below the crown, so pressing it in seats it FLUSH instead of letting
// it sink until it disappears. A cap resting on the screw's head is not a compromise: the head is a
// known 3.00 tall and the counterbore's floor is cut from the crown, so both ends of that stack are
// derived from the same two numbers.
m3b_head_k = 3.00;      // the DIN 912 M3 head's own height: the seat is this far below the head's top
cap_h      = m3b_head_h - m3b_head_k;   // 1.40: from the crown down to the face the cap lands on
cap_d      = 5.50;      // O, against the counterbore's 5.70: 0.10 a side, a press fit by hand. In ASA
                        // a printed O5.70 comes out ~5.65, so this is the loose end of "press"; at
                        // 5.58 it needs a mallet. His call if he wants it tighter.
cap_lead   = 0.40;      // 45 degree chamfer on the leading rim, so it starts square in the hole
// The CARRIER (2026-10-04): what holds the insert no longer climbs from the back plate. It grows from
// the cavity's SIDE WALL, in the same family as the four arcs that cradle the unit (ADR-028): a gusset
// keyed into the wall, with the insert's hole bored straight into its flat top. The pillar it replaced
// was a 47 mm column standing free in the cavity, a 47 mm lever with its insert 47 mm from the mouth;
// the carrier is short and its insert is pressed in 10 mm from the mouth.
//
// It is ONE shape: a ramp, a vertical face and a flat top. No cylinder and no cone, and that is the
// point (ADR-031): a boss standing on the gusset would need its own far end closed by a cone so its
// disk did not appear whole in mid-air, and the ramp's top already IS a flat surface the print lays
// down last, normal to the screw. Boring the hole into that surface is the whole of it.
//
// The print sets all three surfaces, and all three are surfaces the cradles already print:
//   - the ramp, at the cradles' own 0.84 mm out per mm of depth (ADR-028), so it starts as a line on
//     the wall and thickens as the print rises: never a ledge, never a bridged face;
//   - the face, VERTICAL (n_y = 0), as the pillar was;
//   - the top, flat and facing -Y: the first surface the print can lay material on over open air.
m3c_ramp   = 0.84;      // mm out from the wall per mm along the depth: the cradles' own ramp
m3c_face_x = 14.0;      // 14.00: the gusset's inner face. The insert's hole is at 18.00 and O4.00, so
                        // its edge is at 16.00 and this leaves 2.00 of material on that side: the same
                        // wall the O8 pillar used to give it, and rule 3's 1.20 with room to spare
m3c_top_y  = joint_y;   // 8.00: the flat top, ON the joint plane -- the surface the insert is pressed
                        // into, and the last thing the print lays down
m3c_ramp_y0 = 15.0;     // where the face ends and the ramp begins. Above it the ramp runs at
                        // x = m3c_face_x + m3c_ramp * (y - m3c_ramp_y0), so at the hole's own x (18.00)
                        // the material reaches 19.76: 1.76 mm behind the hole's floor at 18.00, and
                        // that floor is not sitting on the ramp's own surface
m3c_wall_x = cav_face_x(m3b[1]);   // 30.00: the cavity's side wall at the screw's own z, which with the
                        // case grown to 164.80 is the straight band itself (it was 29.78 when the pair sat
                        // in the top end's circle). The gusset is 3.50 tall either side of the screw, so
                        // it no longer crosses into a curve and the wall it keys into is flat
m3c_key    = 0.75;      // how far past that wall the gusset runs, into the shell's own material:
                        // added material joins cleanly when it is not coplanar with the face it lands on
// The same two faces again, in the SCREW's own frame (m3_carrier is built there, at x = 0 and z = 0 on
// the screw's axis, and m3_carriers puts the pair in). The carrier is not symmetric about that axis --
// the gusset grows outward -- so these are what the mirror below turns into the other side.
m3c_face_xl = m3c_face_x - m3b[0];                  // -4.00
m3c_wall_xl = m3c_wall_x + m3c_key - m3b[0];        // 12.53
m3c_ramp_y = m3c_ramp_y0
             + (m3c_wall_x + m3c_key - m3c_face_x) / m3c_ramp;   // 34.68: where the ramp reaches the
                        // wall. It is the carrier's deepest material, and the first layer it appears in
m3c_z_h    = 3.50;      // half the gusset's height: 63.50 to 70.50. The hole is O4.00, so that is 1.50
                        // of material above and below it, and 1.35 mm clear of the unit's own top edge
                        // at 62.15
m3b_ins_d  = 4.00;      // blind hole for the insert (BOM: M3 heat-set insert, 4.6 OD x 5 long)
m3b_ins_l  = 5.00;
m3b_ins_h  = 10.0;      // hole depth: 5.0 of insert plus 5.0 of relief for the M3 x 12's tip

// The three numbers the counterbore is built from, all read off the crown at the screw's own x. The
// front face is a cylinder, so its surface is a function of x alone and is the same at any z:
m3b_face_y   = crown_r - sqrt(pow(crown_r, 2) - pow(m3b[0], 2));          // 1.46, the crown itself
m3b_wallin_y = crown_r - sqrt(pow(crown_in, 2) - pow(m3b[0], 2));        // 4.47, its inner face
m3b_seat_y   = m3b_face_y + m3b_head_h;                                    // 4.66, the head's seat
// Worked end to end: the shank runs from m3b_seat_y to 16.66, the insert spans 8.00 to 13.00 (all
// 5 mm of it bitten) and the carrier's blind hole ends at 18.00, 1.34 mm clear of the tip.
//
// The collar on the floor (the "lábio") is GONE as of 2026-09-28 -- ADR-020 is superseded by ADR-029.
// It was the ring of rim that located the unit's back end: bore O57.90 against the unit's O57.50 (0.20
// mm a side), 1.25 mm of wall, 5.00 mm tall, its outer 0.20 mm fused into the cavity's wall. A closed
// 360 degree ring has nothing to give, and 0.20 mm is inside what a printed bore can hold, so the unit
// would not go into the printed base at all. The back band of cradles above does its job now: the front
// band's own geometry, translated along the depth, at 0.25 mm.
m4_head_d = 8.0;        // the M4 head, seated in its pocket on the plate's inner face

// --------------------------------------------- features: microphone ports (base, step 3 of the list)
// The two ports, CUT through the BOTTOM of the base, close behind the unit. This is the third face they
// have been on and the first one that survives the mounting. They started on the front, sharing the
// speaker's grille field -- the direct acoustic coupling ADR-014 exists to prevent. ADR-022 moved them
// to the back plate, which is the one face this case cannot use: the plate is bedded flat on the gate
// post (ADR-010, ADR-021), so a port there breathes mortar, and ADR-022 left exactly that open.
// ADR-014 had the answer from the start: "on the back and low side, facing down where the geometry
// allows".
//
// SHAPE: a thin slot, and the printing rules decide that as much as the water does. The base prints
// lying on its back plate, so the case's depth is the printer's Z: a slot whose long axis runs along
// the depth prints as a VERTICAL slit, same cross section from the first layer to the last, with
// nothing to bridge and nothing to support under it. A round hole through the bottom, or a slot lying
// across the width, is a horizontal tunnel in the print whose ceiling is a BRIDGE over the opening --
// 8.00 mm for the slot here and over 40 for one laid across, which rule 4 forbids. Facing down and
// 1.20 wide, the slot also sheds rain and refuses insects, but the seal is the MEMBRANE, not the
// geometry: capillary pressure holds a film in a 1.20 mm slot against only 12 mm of water head, and the
// material is 4.7 mm thick. NO SEAT: the membrane is an adhesive-backed patch and the bottom is a Ø66.8
// cylinder, so a 9 mm patch follows that curve to within 0.31 mm and needs no flat land cut for it. A
// Ø9 x 1 mm spot face was here and is out (2026-09-26, on review); see the note under the parameters.
// The patch itself is drawn now, as a marker on the curve rather than a flat tile (mic_membrane_marker(),
// 5.00 x 12.00 across and along the slot, 0.30 thick): nothing is cut, which is the point of ADR-023.
//
// WHERE: at the microphones' own x (r = 26.83 at 47.2 degrees in the board's frame -- ADR-018's
// measured numbers), one each side, running along the depth and into the gap behind the unit. Each
// slot's last 0.80 mm opens straight into that 1.80 mm gap (the slot ends at 54.30, the unit's back face
// is at 53.50); the rest opens into the 1.25 mm annulus between the unit and the cavity wall, which now
// reaches that same gap outright -- the collar that used to stand between them, and that each slot cut
// a 1.20 mm notch into, is out (ADR-029), so the whole annulus breathes. The two slots
// are 19.2 mm2 of open area against the 6.3 mm2 of the eight Ø1 holes they feed, so the slots are not
// the restriction in the path (ADR-022's reasoning, unchanged).
mic_slot_x   = mic_port_r * cos(mic_port_a[0]);   // 18.23: the microphones' own x, mirrored below
mic_slot_w   = 1.20;    // across the width. 1.20 and not 0.80: below 0.90 the two lines that form the
                        // slot's walls (0.45 each at a 0.4 nozzle) meet in the middle and it prints shut
mic_slot_l   = 8.00;    // along the depth -- the printer's Z, so it prints as a vertical slit
mic_slot_top = 13.0;    // how far the cut reaches up: the cavity's own inner surface at this x is at
                        // 9.56 (radius 30 against the slot's 18.23), so the slot is a through opening in
                        // the wall and not a pocket in it. It used to have to clear the collar's bore as
                        // well and the number stands: 3.7 mm clear of the cradles' arc, whose lowest
                        // point is z = 16.74
mic_slot_cy  = 50.30;   // the slot's centre along the depth: the slot spans 46.30 to 54.30, so its back
                        // end lands 0.80 mm inside the 1.80 mm gap behind the unit (its back face is at
                        // 53.50). The collar this used to cross, spanning 50.30 to 55.30, is out (ADR-029)
mic_mem_w    = 5.00;    // the stick-on patch over each slot: 2 mm of border all round the 1.20 x 8.00,
mic_mem_l    = 12.00;   // so its corners are the only part that has to follow the bottom's curve at all
mic_mem_t    = 0.30;    // membrane plus its adhesive. Drawn as a marker, exactly like the vent's
// DROPPED (2026-09-26, on review): the Ø9 x 1 mm spot face that ADR-022 had as the membrane's land.
// Two reasons. It bought nothing: the membrane is an adhesive-backed patch and the bottom is a Ø66.8
// cylinder, so a 9 mm patch conforms to that curve (0.31 mm of sag) with nothing to peel its edge --
// nothing slides past the bottom of a case on a post. And it went in WRONG on one side: the seat was a
// cylinder along the surface's own normal and mic_points() mirrors the slot on X without mirroring that
// rotation, so the left seat was cut 67 degrees off its normal and left almost no mark -- which is
// exactly how the review found it, a recess on one port and none on the other. What is cut now is a
// plain prism along the depth, which mirrors by construction.

// ------------------------------------------------------ features: cable gland (base, the top)
// The 5 V entry, and the cable route with it: a PG7 through the TOP of the case. It started on the
// unit's own axis (0, 29.85) -- exactly where the pigtail wants to be, since the unit's USB-C is on that
// axis at its top edge pointing up (its centre in the vendor's frame is (0, -24.60), which in the case's
// own frame is z = 58.30, right at the top of the unit) -- so the cable used to leave the gland and drop
// straight into the port, with no bend inside the cavity. That is the argument for the TOP over the
// bottom: geometry, not looks (ADR-025).
//
// The user has moved it back along +Y twice since, both times for the print rather than for the cable:
// 10.59 mm on 2026-09-29, to bring the teardrop's beginning as low in the print as the part allowed
// (ADR-030), and 3.90 more on 2026-10-04, so that the tail's point lands exactly ON the case's back
// face -- the bed -- and the boss's first layer is printed on the plate instead of 3.90 mm above it
// (ADR-032). The port is still under the hole, so the drop is a flight now, 22.4 degrees off vertical
// rather than a plumb line, and that is the one thing the two moves cost.
//
// Two things make the top awkward, and both are answered here rather than worked around:
//
//  1. The top is the capsule's upper semicircle: a cylinder of radius r_end whose AXIS runs along the
//     case's depth, so it is straight in Y and curved in X (0.9 mm of sag over +-9 mm). Nothing flat
//     lands on it, so the gland gets a raised boss, and the face it stands on is turned square to the
//     case's Z.
//  2. Both parts print lying down, so the case's Z is the printer's Y and this whole feature lies IN the
//     bed plane, horizontally. Three consequences, all handled below: the boss's own back side faces
//     straight down (a 90 degree overhang) and gets a tail -- whose point now lands on the back face,
//     which is the bed, so the boss is started by the plate and not by a tip in the air (ADR-032); the
//     hole's roof would be a 12.50 mm bridge (rule 4 allows 10) and gets a teardrop -- now over the
//     hole's WHOLE length, and
//     where it reaches the flat's own face it is a 45 degree RAMP rather than a flat cap, so every face of
//     the roof is a 45 degree surface from the cavity out to the mouth and the printer bridges none of it,
//     while the gasket's O16 washer still gets its 1.20 mm of land on the flat; and the locknut's seat
//     inside, which has to be a PAD raised on the cavity's curved ceiling rather than a spot-face cut into
//     it -- there is no material over the arch to cut -- gets the same teardrop for the same reason.
gland_cz      = case_h;                 // 96.80: the apex of the top's cylinder, where the boss stands
                                        // gland_cy is set further down, once the tail's own reach is
                                        // known: the tail is what decides where the axis can sit, and
                                        // where it puts the tail's point is the print's own business
                                        // (ADR-032)
gland_proud   = 3.00;                   // how far the boss's flat stands above that apex
gland_flat_z  = gland_cz + gland_proud; // 99.80: the face the gland's gasket lands on
gland_root_z  = case_h - 2.80;          // 100.00 at lift 6.00 (94.00 before): where the boss's prism is
                                        // buried. It rides with the top (ADR-034), and 2.80 is the number
                                        // that was there: at 2.80 below the apex the case's own surface is
                                        // 12.93 mm wide in X, wider than the boss's 11, so
                                        // the base face hides inside the material: the sides simply
                                        // emerge from the shell and no ledge is left around them
gland_boss_d  = 22.00;                  // its diameter. A PG7's sealing washer is about O16, so this
                                        // leaves 3 mm of land -- and 2.16 mm of material between the
                                        // hole's own teardrop (which reaches 8.84) and the flat's edge,
                                        // above rule 3's 1.2
gland_boss_r  = gland_boss_d / 2;       // 11.00
gland_tail    = 50.0;                   // the tail's half-angle, off the case's Y on the +Y (back)
                                        // side. It is the print that sets it: the printer builds this
                                        // run with the case's Y as its vertical, the boss's back side
                                        // faces down, and 50 leaves the worst surface 40 degrees off
                                        // vertical against rule 4's 45. Since ADR-032 those flanks rise
                                        // from the back face itself, so the 5 degrees past the rule is a
                                        // 5.93 mm run out of solid plate and not a knife edge in the
                                        // air; opening it to 45 would bring it back inside the rule and
                                        // widen the tail by 1.20 mm, and that is still the user's call
gland_tail_a  = 90 - gland_tail;        // 40: where the tail's two lines touch the circle, off +Y
gland_tail_reach = gland_boss_r * (cos(gland_tail_a) + sin(gland_tail_a) / tan(gland_tail));
                                        // 14.36: how far the tail's point sits out from the axis
gland_cy      = case_d - gland_tail_reach;
                                        // 44.34: the tail's point landing exactly ON the case's own back
                                        // face, which is the bed -- so the boss's first layer is printed
                                        // on the plate instead of 3.90 mm in the air (ADR-032, the
                                        // user's call, 2026-10-04: "o início dele precisa começar
                                        // exatamente nas costas da base"). Nothing protrudes: the point
                                        // is flush with the back face, so the case still beds flat on
                                        // the post, and in z from 94 to 96.80 -- where the plate is --
                                        // the tail simply merges into it and becomes a buttress. The
                                        // axis is 14.49 mm behind the unit's own (unit_cy = 29.85),
                                        // 3.90 more than the 10.59 of ADR-030, and the cable pays for
                                        // it: the flight from the shell's inner mouth (z = 93.40) to
                                        // the port leans 22.4 degrees off vertical, where it leant
                                        // 16.8. What it does NOT change is the hole: the relief travels
                                        // with it, the roof's faces are the same 45 degree surfaces,
                                        // the tent's beginning is where it was relative to the axis,
                                        // and the O16 washer still has its 1.20 mm of land
gland_tail_y  = gland_cy + gland_tail_reach;
                                        // 58.70 = case_d exactly: the tail's point, flush with the back
                                        // face. Further and it would poke through the plate the case
                                        // beds on; this is now the limit, where ADR-030's was the
                                        // point stopping 0.50 short of the cavity's floor
gland_d       = 12.50;                  // the PG7's thread O.D.: the hole cut through boss and shell
gland_round   = 1.20;                   // how deep, from the flat inwards, the bore is also cut as a plain
                                        // CYLINDER -- a true O12.50 rather than the 48-gon inscribed in
                                        // the teardrop -- so the PG7's thread has round to pass on its
                                        // way in. It is NOT a ceiling any more, and it is not what the
                                        // washer seals against: the washer seats on the FLAT, and the
                                        // roof over this band is the ramp below (2026-09-28, the user's
                                        // call, twice -- this band used to be left round by design, the
                                        // case's one knowing concession to rule 4, and a round ceiling
                                        // 1.20 mm deep over a 12.50 mm chord is a bridge nobody asked for)
gland_tear    = 45.0;                   // from there in, the hole is a teardrop with its sides at this
                                        // angle to the hole's axis, tip pointing -Y (the print's up for
                                        // this run is the case's -Y, so the overhang is on that side).
                                        // 45 is forced, not chosen: the flanks have to pick up the bore
                                        // exactly where the bore's own overhang reaches 45 degrees
gland_cap     = 6.80;                   // where the teardrop's roof stands at the FLAT'S OWN FACE,
                                        // measured from the hole's axis, and the start of the 45 degree
                                        // RAMP that carries the roof in from there: the ramp climbs a
                                        // millimetre per millimetre inward and meets the teardrop's full
                                        // apex (8.84) 2.04 mm in, at z = 97.76. 6.80 is set by the
                                        // gasket: the PG7's O16 washer ends at 8.00, so 6.80 leaves it
                                        // 1.20 mm of land (rule 3's own minimum), and because the ramp is
                                        // at 45 degrees exactly like the tent's flanks, NO face of the
                                        // hole's roof -- the mouth's band included -- is left for the
                                        // printer to bridge (2026-09-28: it was a flat cap there, and it
                                        // was the one thing on the roof that needed support)
gland_nut_d   = 17.00;                  // the locknut's seat inside: O17 across the flats
gland_nut_cut = 1.25;                   // how deep, and it is the ceiling's own curve that sets it: over
                                        // +-8.5 mm the O30 ceiling falls 1.23 mm, so this is within
                                        // 0.02 mm of flat for the whole seat. What is left above it
                                        // runs 2.15 mm at the rim to 3.4 at the centre, and through the
                                        // hole itself the material is 7.65 mm -- the boss's 3, the
                                        // shell's 3.4 and the ceiling's rise, which is what a PG7's
                                        // 6 mm of thread wants
gland_nut_z   = z_top + cav_x - gland_nut_cut;   // 92.15: the seat's plane

// ------------------------------------------------------------- features: vent (base, a side)
// The breathable membrane that equalises pressure, and the reason it exists is ADR-017: the failure mode
// outdoors is not the rain, it is thermal pumping -- the box heats, expels air, cools, and pulls damp air
// back in once a day, forever. The vent removes the differential that drives that cycle. It is NOT
// redundant with the microphone slots: those two 1.20 x 8.00 slots are the ACOUSTIC ports, behind
// hydrophobic membranes whose job is to let sound through, and they are small (19 mm2 of open area
// between them). This is the pressure path, and hanging that duty on the acoustic membranes would spend
// the microphones' own ports on it.
// WHERE (revised 2026-12-19, ADR-036; originally ADR-026: the middle of the side). Four reasons, none
// of them looks. (1) A side and not the back: the back plate beds flat on the post (ADR-021). (2) The
// wall AROUND the hole has to be flat on the INSIDE too: the screwed breather (ADR-033) clamps on a
// nut that bears on the inner face, and a planed wall or a gusset will not seat it (ADR-036).
// (3) On the -X side, where the capsule's straight band runs from z_btm (33.40) to z_top (case_h -
// r_end = 96.60): there both faces are flat planes (x = -33.40 outside, -30.00 inside, a uniform
// 3.40 of wall) and the hole is square to them for its whole length. Out in the ends the surface
// curves away and the wall deepens. (4) In that band, z = 82.00 clears the M3 carrier's gusset
// (ADR-031), which grows off this same wall from z = 66.50 to 73.50 (m3b[1] = 70.00 +- m3c_z_h =
// 3.50) over y = 8.00 to 34.68: the flat seat around the hole is a O16 circle (r = 8.00), whose
// lower edge lands 0.50 above the gusset's top at 73.50. The band's upper tangent at 96.60 leaves
// 9.10 above the O11.00 recess mouth (z = 87.50), so the recess stays on the flat as well.
// The middle of the side (case_h / 2 = 65.00) that ADR-026 chose is inside the gusset now that the
// case grew to 130.00 and the button, the joint screws and their carriers rose with it (ADR-034):
// measured there, the M5 nut bit 48.7 mm3 into the gusset and part of the hole's inner mouth opened
// on the gusset's ramp (x = -26.05), not on the wall.
// The gland is on the TOP and centred, the microphone ports are on the bottom and the button is on
// the front: the -X side is still the one face with nothing else on it.
// The hole is also well behaved in the print: its axis runs along the case's X, which is IN the bed
// plane, so it comes out as a horizontal tunnel whose ceiling is a 4.2 mm bridge -- under rule 4's 10 --
// and, being horizontal through a vertical wall, water cannot run into it: it would have to climb.
vent_side   = -1;       // -1: the case's -X wall. 1 would mirror it, for nothing
vent_z      = m3b[1] + m3c_z_h + 8.50;   // 82.00: 8.50 = the O16 flat seat's radius (8.00) plus 0.50
                        // of clearance over the carrier's gusset top (m3b[1] + m3c_z_h = 73.50). It
                        // rides with the button/carrier if those knobs move. In the flat band
                        // (33.40..96.60): the recess's upper edge is 87.50, 9.10 under the tangent
vent_y      = case_d / 2;   // 29.35: the middle of the depth, so the valve sits centred on the panel
vent_d      = 4.20;     // the hole itself. Rule 6's membranes are stuck over it, not seated in it.
                        // Was 4.00 until 2026-10-24, the user's call (the breather's own body wants the
                        // bigger bore); the bridge over it grows 0.20, still a third of rule 4's 10
vent_recess_d = 11.00;  // the counterbore the patch drops into: 0.50 mm of clearance around a O10.00
                        // patch, so the adhesive seats flat instead of the disc standing proud on the
                        // surface (the user's call, 2026-09-26). A pocket on the OUTSIDE, and this is the
                        // one place that is right: the patch fills it, the finish comes out flush, and
                        // the only thing left in the weather is the membrane's own face.
vent_recess_t = 0.35;   // its depth: the patch's own thickness, so the adhesive lands on the pocket's
                        // floor and the top face finishes level with the wall. Patches are sold 0.30 and
                        // 0.35 thick; a 0.30 one then sits 0.05 below flush, which is if anything better.
vent_face_x = face_x(vent_z);   // 33.40: on the straight band the case's surface is the flat plane, so
                        // the wall is exactly 3.40 from outside to the cavity -- uniform, and square on
vent_mem_d  = 10.00;    // the stick-on membrane patch, drawn as a marker. A flat disc, and here that is
                        // exact rather than a simplification: the surface it lands on IS flat (ADR-023)
vent_mem_t  = 0.35;     // membrane plus its adhesive, and equal to vent_recess_t: the marker ends flush

module screw_markers2() {
    // REVIEW 3, drawn only, nothing cut here: the two screws, their carriers and their inserts. All of
    // them are the SAME solids the fit check below bites into, so what you look at and what the boolean
    // tests cannot drift apart. The CARRIERS' markers come from m3_carriers and not from m3b_points: the
    // gusset is not symmetric about the screw, so a translate would leave the second one floating
    // inboard (which is exactly how that was caught). They go translucent so the brass insert in each
    // top reads through. The cradles are NOT here: they have their own switch (`show_cradles`), since
    // they are cut material like the collar they replaced.
    color("blue", 0.35)  m3_carriers();
    color("gold", 0.95)  m3b_points() m3_insert();
    color("red", 0.95)   m3b_points() m3_screw();
}

fc = "all";             // narrows fitcheck_joint: all | screw | neighbours | cradles | carriers

module fitcheck_joint() {
    // The review-3 joint, by boolean instead of by eye. Four questions, one volume, and `fc` narrows
    // it to one of them when the answer is not empty:
    //  1. "screw": the screw's OWN solid against both printed parts: the counterbore, the shank hole
    //     and the carrier's blind hole all have to swallow it, with the lid's boss in the way and with
    //     the insert sharing the hole it is pressed into;
    //  2. "neighbours": the carriers and the lid's own boss against the unit and the switch's body
    //     behind the panel (its O30 flange is the same obstruction, being what button_lands_cut
    //     spot-faces away);
    //  3. "cradles": the four arcs are cut material now (ADR-028, ADR-029), so their own clearance is a
    //     real question -- 0.25 mm all round the unit, which is what `cradle_clr` is for. It bites the
    //     arcs rather than base(), which they are part of: against base() this check would meet by
    //     construction and say nothing. It is `fitcheck`'s question asked of one feature, and the M4
    //     heads ride along: at 13.2 mm off the unit's axis they are 15.8 mm inside a band at 29.0, so
    //     the check is what keeps them that way if either one moves.
    //  4. "carriers": the carriers against the LID, which is the lap's question asked of them. The
    //     recess that takes the lid's lip is cut from the base AFTER the carriers are in it, so a
    //     gusset that reached into the outer 1.70 of the wall would have its end quietly eaten by that
    //     cut. They stop short of it: 30.53 against the recess's own 30.70 at the gusset's top edge
    //     (0.17 mm, the tightest point in the piece) and 1.18 mm against the lip's inner face. This is
    //     the check that keeps it that way if either the carriers or the lap moves. The joint plane
    //     itself is taken out of it, like fitcheck_pair does: the carrier's front face and the lid's own
    //     cut face both end on y = 8, and a shared plane is a zero-thickness sheet to CGAL, not a
    //     clearance.
    if (fc == "all" || fc == "screw")
        intersection() {
            m3b_points() m3_screw();
            union() { base(); lid(); }
        }
    if (fc == "all" || fc == "neighbours")
        intersection() {
            union() { m3_carriers(); m3b_points() m3_boss(); }
            union() { ghost_unit(); switch_body(); button_lands_cut(); }
        }
    if (fc == "all" || fc == "cradles")
        intersection() {
            unit_cradles();
            union() { ghost_unit(); m4_heads(); }
        }
    if (fc == "all" || fc == "carriers")
        intersection() { m3_carriers(); lid(); keep_above(joint_y + eps); }
}

module screw_markers() {
    // The plan as bare rods along each screw's axis: review 2, two M3 (lid into the base's ribs) and two
    // M4 (base into the wall). Red = lid to base, blue = base to wall. They run the whole depth of the case
    // on purpose -- they are the axis, not the screw -- which is why review_view() draws the screws whole.
    for (s = [m3b, [-m3b[0], m3b[1]]])
        color("red", 0.9) translate([s[0], -3, s[1]]) rotate([-90, 0, 0])
            cylinder(d = screw_m3_d, h = case_d + 6);
    for (z = m4_z)
        color("blue", 0.9) translate([m4_x, -3, z])
            rotate([-90, 0, 0]) cylinder(d = screw_m4_d, h = case_d + 6);
}

// ------------------------------------- REVIEW 3: the joint, CUT (2026-09-25, third review)
// Everything above this point stayed a drawing. These are the cuts and the added material.

module m3b_points() {
    // The pair, mirrored on X. Every feature of the two screws is at both of these.
    for (s = [m3b, [-m3b[0], m3b[1]]]) translate([s[0], 0, s[1]]) children();
}

module m3_boss() {
    // The O8.2 seat boss as a solid: an added volume on the lid's inner face, growing inward from the
    // crown's own inner surface (m3b_wallin_y = 4.50), so it spans 4.50 to 7.50.
    translate([0, m3b_wallin_y, 0]) rotate([-90, 0, 0]) cylinder(d = m3b_boss_d, h = m3b_boss_h);
}

module m3_lid_boss() {
    // The seat for the head, added to the lid. The wall is 3.01 here and the counterbore is 4.40, so
    // the counterbore takes that wall away on its own circle: without this boss there would be
    // nothing under the head for it to clamp, and the two parts would not be held together at all.
    // O8.2 leaves 1.25 mm of wall around the counterbore. It grows INWARD, so the lid still prints
    // lying on its face with no support under it.
    m3b_points() m3_boss();
}

module m3_lid_cuts() {
    // The counterbore and the shank hole, cut from outside in. Both are measured from the crown's own
    // surface at x = m3b[0] (m3b_face_y), not from a plane, because the front is a cylinder: at any
    // other x the surface is somewhere else, so a "3.2 mm deep" pocket cut from y = 0 would come out
    // shallower at one edge of its O5.7 and the head would sit tipped.
    m3b_points() {
        translate([0, m3b_face_y - 1, 0]) rotate([-90, 0, 0])
            cylinder(d = m3b_head_d, h = m3b_head_h + 1 + eps);   // floor at m3b_seat_y
        translate([0, m3b_seat_y - eps, 0]) rotate([-90, 0, 0])
            cylinder(d = m3b_d, h = m3b_boss_h + 2);              // through the boss
    }
}

module cap_solid(sx) {
    // One cap, buildable only HERE and not in a frame of its own: its top is the crown's own surface, and
    // the crown is a function of x only, so the cap's shape and the case's curvature cannot drift apart.
    // The plug is built in the SCREW's frame (x = 0 at the screw), but the crown has to stay in the
    // case's frame -- translating it along with the plug would put its surface at y = 0 on the screw's
    // own axis instead of m3b_face_y, and the cut would then do nothing at all and leave a FLAT top.
    // That is what the first version did: two 64.97 mm3 plain discs, 0.46 short of the crown at the
    // inner edge. So the crown is brought back by -sx * m3b[0] instead.
    translate([sx * m3b[0], 0, m3b[1]])
    difference() {
        intersection() {
            // the plug: from just outside the crown down to the head's top face, where it stops
            translate([0, m3b_face_y - 0.5, 0]) rotate([-90, 0, 0])
                cylinder(d = cap_d, h = cap_h + 0.5);
            translate([-sx * m3b[0], 0, -m3b[1]]) crown_outer();   // the crown, in the case's own frame
                                                             // (both x and z undone -- the crown's prism
                                                             // starts at z = -1, so shifting it by the
                                                             // screw's z cut the cap off at 69.00):
                                                             // that cut IS the cap's top face
        }
        // the lead-in: a 45 degree chamfer on the leading rim, cut as the wedge between the plug and a
        // cone that opens upward -- the bottom face comes out O(cap_d - 2*cap_lead), widening to cap_d
        // one lead above it, so the cap finds the bore before it has to be square to it
        translate([0, m3b_face_y + cap_h + 0.01, 0]) rotate([90, 0, 0])
            difference() {
                cylinder(d = cap_d + 2, h = cap_lead + 0.02);
                cylinder(d1 = cap_d - 2 * cap_lead, d2 = cap_d + 2, h = cap_lead + 0.02);
            }
    }
}

module cap_pair() {
    // Both caps, in the case's own frame -- which is how they are checked against the lid and how the
    // assembly shows them. part = "cap" lays the same pair down for printing (see the dispatch).
    for (sx = [1, -1]) cap_solid(sx);
}

module m3_carrier() {
    // One carrier as a solid, built in the SCREW's own frame -- x = 0 and z = 0 are the screw's axis.
    // m3_carriers below puts the pair in, and m3_carrier_holes bores the insert's hole. Both the render
    // and the fit check use THIS module, so what you look at and what the boolean tests bite cannot
    // drift apart.
    //
    // One profile in (x, y) extruded across z, and nothing else: the ramp from the wall in to the face,
    // the face itself (vertical), and the flat top the hole goes into. Every side face of it is either
    // the ramp (0.84 mm out per mm of depth, facing up in the print), the vertical face, or the flat top
    // at y = 8 -- so none of them can hang, and there is no boss to close and no cone to add (ADR-031).
    translate([0, 0, -m3c_z_h])
        linear_extrude(height = 2 * m3c_z_h)
            polygon(points = [
                [m3c_face_xl,     m3c_top_y],
                [m3c_face_xl,     m3c_ramp_y0],
                [m3c_wall_xl,     m3c_ramp_y],
                [m3c_wall_xl,     m3c_top_y],
            ]);
}

module m3_carriers() {
    // The pair, one per screw, and a MIRROR rather than a translate for the second: the gusset only
    // exists on the outward side of its own screw, so the two are not the same shape slid across. (The
    // screws themselves, the lid's boss and the holes ARE symmetric, so those still go in through
    // m3b_points.) Mirroring also keeps each one's ramp facing up in the print, on both sides.
    translate([m3b[0], 0, m3b[1]]) m3_carrier();
    mirror([1, 0, 0]) translate([m3b[0], 0, m3b[1]]) m3_carrier();
}

module m3_carrier_holes() {
    // The blind hole for the brass insert: O4.0 x 10, bored straight into the carrier's flat top (the
    // test that it lands in solid material is probe_carrier). The 5 mm insert ends flush with that top
    // and the M3 x 12's tip still has 5 mm of relief under it, so the screw cannot bottom out on
    // plastic before it clamps. Bored along Y, it prints as a vertical hole, not a ceiling to bridge.
    m3b_points() translate([0, m3c_top_y - eps, 0]) rotate([-90, 0, 0])
        cylinder(d = m3b_ins_d, h = m3b_ins_h);
}

module carrier_probe() {
    // The carriers' own material, where it has to BE: two rods per side. Unlike every other probe in
    // this file this one is checked by a DIFFERENCE, not an intersection -- "cut these out of the base"
    // must come back empty, which is the opposite question from "these two must not touch". It exists
    // because a carrier built in the wrong frame once passed the fit check by floating clear of
    // everything it was supposed to touch: empty intersections prove nothing about whether the material
    // is in the right place. What it insists on:
    //   - a O6.5 ring around the insert's hole, from 9 to 15: 2.00 mm of material between the hole and
    //     the carrier's face, which is what the O8 pillar used to provide and what rule 3 asks for. It
    //     stops at 15 rather than 17 because the ramp is only at y = 17 by x = 15.68: past that the
    //     ring's own deep edge would be standing in air, which the check would (correctly) call missing
    //     material at the tip of the test;
    //   - a 4.5 x 6 x 6 block through the ramp's middle at 18 to 24, which is the ramp's own zone and
    //     the part of it a mis-built carrier would be missing. (It was 8 deep and reached 26; the
    //     ramp's own line is at 25.12 by x = 22.5, so the block's top corner poked out of it. The probe
    //     is what caught that too -- a rod that pokes out is material the base does not have.)
    for (s = [1, -1]) {
        translate([s * m3b[0], m3c_top_y + 1, m3b[1]]) rotate([-90, 0, 0])
            difference() {
                cylinder(d = 6.50, h = 6);
                cylinder(d = m3b_ins_d + 2 * eps, h = 6 + 1);
            }
        translate([s * 24.75 - 2.25, 18, m3b[1] - 3])
            cube([4.50, 6, 6]);
    }
}

module m4_pockets() {
    // The wall screws' holes and pockets, cut from the plate's INNER face (y = inner_d = 55.30): a
    // O4.50 clearance hole on through the plate -- and on into the masonry behind it, when it is
    // drilled -- with a O8.00 pocket 1.50 deep for the head. The pocket is what keeps the head out of
    // the unit's way: the gap behind the unit is 1.80 mm and the head stands 2.20 (ADR-021), so it
    // seats in the plate and only its top 0.70 reaches the gap. The plate is 3.40 there, so the pocket
    // leaves 1.90 (rule 3). Unlike the locknut of the gland, this pocket faces a FLAT surface -- the
    // back plate's inner face -- so it is a plain counterbore, not a teardrop: both its axis and its
    // floor lie in the bed plane, and nothing about it overhangs.
    m4_points() {
        translate([0, inner_d - eps, 0]) rotate([-90, 0, 0])
            cylinder(d = m4_head_d, h = pocket_m4 + eps);
        translate([0, inner_d - eps, 0]) rotate([-90, 0, 0])
            cylinder(d = screw_m4_d, h = wall + 2 * eps);
    }
}

module m3_insert() {
    // The brass insert as a solid: M3 heat-set, 4.6 OD x 5 long (BOM). Drawn where it ENDS UP in use,
    // i.e. flush with the boss's face, not sticking out as it does before it goes in.
    rotate([-90, 0, 0]) cylinder(d = 4.60, h = m3b_ins_l);
}

module m3_screw() {
    // The screw as a solid, end to end: DIN 912 M3 x 12, its cylindrical head down in the counterbore
    // so nothing stands proud of the crown.
    translate([0, m3b_seat_y - 3.00, 0]) rotate([-90, 0, 0]) cylinder(d = 5.50, h = 3.00);
    translate([0, m3b_seat_y - eps, 0]) rotate([-90, 0, 0]) cylinder(d = 3.00, h = m3b_shank);
}

module switch_body() {
    // What the bought 22 mm switch puts BEHIND the panel: O22, 30 mm deep from the panel face
    // (ADR-018). Nothing is cut with this -- it is a neighbour, to check the carrier and the boss.
    // It is the SWITCH's own 22.00 and not the cutout's 22.10: the gap it leaves the carrier is a
    // clearance, and inflating the ghost with the hole's clearance would flatter it by 0.05.
    translate([0, btn_land_y, btn_cz]) rotate([-90, 0, 0]) cylinder(d = btn_sw, h = 30);
}

// ----------------------------------------------------- the microphone ports (base, step 3)

module mic_points() {
    // Where the two slots are: at the microphones' own x, mirrored on X. Children land on one slot's
    // own axis, in the case's frame, y = 0 being the case's depth origin (the apex of the front face).
    for (s = [mic_slot_x, -mic_slot_x]) translate([s, 0, 0]) children();
}

module mic_slot_cut() {
    // One prism each, cut up through the bottom's wall (and, until ADR-029, through the collar standing
    // on it as well). It runs from 1 mm below the bottom surface (so the cut breaks out clean whatever
    // the wall's own thickness is) up to mic_slot_top, which clears the cavity's inner surface at this
    // x: the slot is a through opening, not a pocket. Along the depth it spans 46.30 to 54.30, 0.80 mm
    // of that inside the gap behind the unit.
    // A prism and nothing else: the Ø9 seat that used to sit on it is gone (see the note above the
    // parameters), so this cut mirrors on X by construction, which the seat's rotated cylinder did not.
    mic_points() translate([-mic_slot_w / 2, mic_slot_cy - mic_slot_l / 2, -1])
        cube([mic_slot_w, mic_slot_l, mic_slot_top + 1]);
}

module mic_membrane_marker() {
    // The two stick-on patches, as markers, and the shape of this marker is the whole argument of the
    // block above: NOTHING is cut and nothing is seated (ADR-023 -- an adhesive-backed membrane follows
    // the bottom's own curve, so the Ø9 x 1 spot face that used to be here is out). It is drawn as a
    // 0.30 mm layer of the case's own surface, clipped to the patch's footprint, so what you see is
    // what the membrane has to conform to and not a flat tile floating on a cylinder.
    intersection() {
        difference() {
            prism_xz(mic_mem_l, mic_slot_cy - mic_mem_l / 2) outline_offset(-mic_mem_t);
            prism_xz(mic_mem_l, mic_slot_cy - mic_mem_l / 2) outline_outer();
        }
        // The clip: the patch's own footprint in x, and in z only down at the bottom -- the capsule's
        // outline passes BOTH below and above a given x, so without the second bound the marker would
        // wrap over the case's top as well. 12 is above the bottom's surface there (3.60 to 7.51) and
        // under anything else.
        mic_points() translate([-mic_mem_w / 2, mic_slot_cy - mic_mem_l, -1])
            cube([mic_mem_w, 2 * mic_mem_l, 12]);
    }
}

module mic_probe() {
    // A rod through the intended opening, narrower and shorter than the cut and long enough to emerge
    // inside the cavity: if its intersection with the base is empty, the slot is open end to end and
    // not a pocket in the wall.
    mic_points() translate([-(mic_slot_w - 0.6) / 2, mic_slot_cy - (mic_slot_l - 2) / 2, -1])
        cube([mic_slot_w - 0.6, mic_slot_l - 2, mic_slot_top - 2]);
}

// ----------------------------------------------------------------- the vent (base, a side), CUT

module vent_cut() {
    // The opening through the case's -X wall, cut from outside in, in two steps: the hole itself, and
    // the counterbore the membrane patch drops into.
    // The hole's axis runs along the case's X, which is IN the bed plane when the base prints: the
    // tunnel is horizontal, its ceiling is the 4.2 mm bridge, and it needs no teardrop -- the 4.20
    // diameter is the whole of it, and rule 4 allows 10.
    // It starts 4 mm outside the surface and ends 6 mm inside it, so the 3.40 of wall is crossed with
    // room to spare at both ends whatever the wall's own thickness turns out to be.
    translate([vent_side * (vent_face_x + 4), vent_y, vent_z]) rotate([0, -90 * vent_side, 0])
        cylinder(d = vent_d, h = 10);
    // The recess, cut from 1 mm outside the surface inward by its own depth plus that 1 mm, so it
    // crosses the face with room to spare the way the hole does. A counterbore in a VERTICAL wall adds
    // no overhang to the print -- every layer is still a 2D cross-section, and the only bridge in this
    // opening is still the 4 mm one over the hole. What it does add is a floor: 3.40 of wall becomes
    // 3.05 under the patch, which is still well over rule 3's 1.20.
    translate([vent_side * (vent_face_x + 1), vent_y, vent_z]) rotate([0, -90 * vent_side, 0])
        cylinder(d = vent_recess_d, h = vent_recess_t + 1);
}

module vent_probe() {
    // One piece per step of the cut, each placed by its own inner end and each 0.50 smaller in diameter
    // than what it spans -- the hole's rod 0.50 under the 4.20, the recess's disc 0.50 under the 11.00.
    // If both intersections with the base are empty then the whole path is open: cavity, 3.05 of wall,
    // recess, out. Neither piece stops short of the band it is here to test, and no face of either sits
    // on a face of the part that is within 0.10 of it.
    translate([vent_side * (vent_face_x - 5), vent_y, vent_z]) rotate([0, 90 * vent_side, 0])
        cylinder(d = vent_d - 0.5, h = 8);
    translate([vent_side * (vent_face_x - vent_recess_t + 0.10), vent_y, vent_z])
        rotate([0, 90 * vent_side, 0]) cylinder(d = vent_recess_d - 0.5, h = 1.25);
}

module vent_marker() {
    // The stick-on membrane, as a marker (nothing is cut for it: it is stuck over the hole, exactly as
    // the two microphone membranes are stuck over their slots -- ADR-023). Flat here, and exact rather
    // than a simplification: the band's wall is a plane, so the disc lands on it with nothing to conform
    // over.
    // It is placed BY ITS OWN INNER FACE, and that face is the recess's FLOOR, not the wall: the disc
    // spans from |x| = vent_face_x - vent_recess_t outward by its own thickness, so with the two equal
    // it finishes flush with the surface, and the adhesive has the floor to sit on rather than the
    // rounded shoulder of a wall. (It used to be translated to vent_face_x + vent_mem_t and the cylinder
    // grew further out from there, floating 0.30 mm off the wall -- the same +axis placement slip as the
    // gland's collar.) Review-only marker, so nothing about the printed part depends on it; what it
    // shows is where the patch lands.
    translate([vent_side * (vent_face_x - vent_recess_t), vent_y, vent_z])
        rotate([0, 90 * vent_side, 0]) cylinder(d = vent_mem_d, h = vent_mem_t);
}

// The bought M5x0.8 breather's nut and its flat seat, PROVISIONAL (ADR-036): the valve is not
// calipered yet, so this is the standard hex nut's envelope -- s = 8.00 across flats, e = 8.00 /
// cos(30) = 9.238 across corners, m = 4.70 tall (ISO 4032 M5; DIN 934 is 4.00, and the nut the
// valve ships with could differ). Its bearing face sits against the inner wall (x = vent_side *
// cav_x = -30.00) and it grows inward. Reference only: used by `probe_vent_nut`, never printed.
vent_nut_af  = 8.00;    // across flats, standard M5
vent_nut_h   = 4.70;    // height (provisional)
vent_nut_d   = vent_nut_af / cos(30);   // 9.238: the circumscribed circle, and $fn = 6's diameter
vent_seat_r  = 8.00;    // the O16 flat seat the check asks for round the hole -- room for the nut
                        // and a washer/flange up to O16; its lower edge lands 0.50 over the gusset
vent_seat_t  = 0.60;    // how far the test disc reaches into the cavity from the inner face

module vent_nut() {
    translate([vent_side * cav_x, vent_y, vent_z]) rotate([0, -90 * vent_side, 0])
        cylinder(d = vent_nut_d, h = vent_nut_h, $fn = 6);
}

module vent_seat_disc() {
    translate([vent_side * cav_x, vent_y, vent_z]) rotate([0, -90 * vent_side, 0])
        cylinder(r = vent_seat_r, h = vent_seat_t, $fn = 64);
}

module vent_nut_probe() {
    // The two solids the nut and a flat seat would occupy, together in one probe: if either meets
    // the printed part (carrier, cradles, wall) the intersection is non-empty. This is the check
    // ADR-036 added after the vent at z = 65.00 was found biting the M3 carrier's gusset.
    vent_nut();
    vent_seat_disc();
}

// --------------------------------------------------------------- the gland (base, top), CUT
// The shapes here are the print's, not the drawing's. A teardrop is a circle with the side that would
// hang replaced by two lines tangent at `tip` degrees; `tip` is 45 because that is rule 4's own limit,
// and a shallower tip (a longer tail) would put the tail's own sides past 45 degrees off vertical.
// Which side hangs is always the +Y one: the parts print with the case's Y as the printer's Z and the
// print rises along -Y, so every surface that faces +Y -- and nothing else -- needs help.

module teardrop_xy(r, tip = 45, n = 48) {
    // A circle of radius r about the origin with a point on the -Y side: the tangent lines leave the
    // circle at ±tip off -Y and meet at r / cos(tip) = 1.414 r. Mirror([0,1,0]) puts the point on +Y.
    polygon(concat(
        [[0, -r / cos(tip)]],
        [for (i = [0:n]) let (a = tip - 90 + (360 - 2 * tip) * i / n) [r * cos(a), r * sin(a)]]));
}

module gland_roof_ramp(shift = 0) {
    // The hole's roof, from the flat inwards: everything on the VOID's side of a plane at 45 degrees in Z
    // -- the hole's own axis, which is horizontal in the print -- and that plane passes through the point
    // where the roof stands `gland_cap` (6.80) over the axis AT THE FLAT'S OWN FACE. Going inward the roof
    // rises a millimetre per millimetre, so it climbs from 6.80 at z = 99.80 to the teardrop's full apex at
    // 8.84 in z = 97.76, 2.04 mm in, and from there on the teardrop is whole again.
    // Why a ramp and not a flat cap (which is what this was, 2026-09-28): a flat roof, wherever it sits,
    // is a bridge -- the printer has to cross the void in one layer -- and the user spotted it on the
    // printed part. A ramp at 45 degrees is the same surface the tent's own flanks have, and it does
    // something the cap could not: as the print rises, this cut only ever REMOVES material (the void grows
    // toward the mouth, a millimetre of Z for every millimetre of height), so no layer of the roof is ever
    // laid over air. The mouth's face still stands at 6.80 over the axis, which is what the O16 washer
    // needs for its 1.20 mm of land. `shift` pushes the plane along its own normal, into the void, so a
    // probe can test the ramp while riding clear of it.
    translate([0, gland_cy - gland_cap + shift * sqrt(2) / 2, gland_flat_z - shift * sqrt(2) / 2])
        rotate([-45, 0, 0]) translate([-60, 0, -60]) cube([120, 120, 120]);
}

module gland_boss_profile() {
    // The boss's cross-section: the O22 circle plus its tail, a triangle whose two lower vertices are
    // exactly where the tail's lines touch the circle. Those lines are tangent by construction
    // (gland_tail_a = 90 - gland_tail), so the union has no corner at the join.
    union() {
        circle(r = gland_boss_r);
        polygon([[gland_boss_r * sin(gland_tail_a), gland_boss_r * cos(gland_tail_a)],
                 [0, gland_boss_r * (cos(gland_tail_a) + sin(gland_tail_a) / tan(gland_tail))],
                 [-gland_boss_r * sin(gland_tail_a), gland_boss_r * cos(gland_tail_a)]]);
    }
}

module gland_boss() {
    // The boss itself: that profile extruded from inside the shell up to the gland's flat. Its base is
    // buried at gland_root_z, so its sides emerge from the case's own surface and no ledge is left.
    translate([0, gland_cy, 0]) prism_xy(gland_flat_z - gland_root_z, gland_root_z) gland_boss_profile();
}

module gland_hole_cut(d = gland_d, round_h = gland_round, tear = gland_tear) {
    // The gland's hole: the plain round O12.50 bore over its whole length (the thread passes it and the
    // washer seats on the flat around it) plus the teardrop that carries the roof, and the teardrop runs
    // the WHOLE hole -- cavity, nut's seat, shell, boss and the mouth's band -- so that no part of the roof
    // is left as a round ceiling for the printer to bridge alone. Where it reaches the flat, the teardrop
    // is not capped flat but RAMPED at 45 degrees (gland_roof_ramp): the mouth's face stands 6.80 over the
    // axis, the washer keeps its 1.20 mm of land, and every face of the roof is a 45 degree surface.
    // Cut as one difference, so between them they are the hole.
    // CAREFUL, AND THIS WAS A REAL BUG (found by the user on 2026-09-26, looking at the part): cylinder()
    // grows toward +Z from its own origin, so a collar that has to run from a point ABOVE the flat down
    // to gland_flat_z - round_h must be placed by its LOWER end. The first version put the origin at
    // gland_flat_z + 1 and cut straight up, outside the case: the hole stopped at 98.60 and the top
    // 1.20 mm -- the gasket's own seat -- stayed solid, with probe_gland passing empty because the probe
    // had the same mistake and never reached that band either.
    translate([0, gland_cy, gland_flat_z - round_h]) cylinder(d = d, h = round_h + 2);
    intersection() {
        translate([0, gland_cy, gland_nut_z - 2])
            prism_xy(gland_flat_z + 2 - gland_nut_z + 2) teardrop_xy(d / 2, tear);
        gland_roof_ramp();
    }
}

module gland_nut_pad() {
    // The locknut's seat, and it has to be ADDED, not cut: the cavity's ceiling is a O30 cylinder
    // arching up over the hole (93.40 at the centre, 92.17 over the seat's rim), so there is nothing to
    // spot-face -- a flat face there means material, a pad that fills the arch and stops at 92.15. It is
    // a teardrop with its point on +Y, for the same reason the boss has its tail there: this pad's own
    // back side would hang. What the nut sees is a seat 2.25 mm wide round the hole, on a pad 1.25 mm
    // thick at its centre, and 7.65 mm of material through the hole. Since ADR-032 the axis sits far
    // enough back that this point (12.02 out from the axis) reaches 56.36 and is buried inside the back
    // plate: the pad's own V ends on the plate's inner face, which is hidden and harmless.
    translate([0, gland_cy, gland_nut_z]) prism_xy(2.00) mirror([0, 1, 0])
        teardrop_xy(gland_nut_d / 2, gland_tear);
}

module gland_probe() {
    // A rod through the intended opening, 1 mm narrower than the cut and 0.5 mm narrower than its
    // teardrop, from above the flat to below the nut's seat: if its intersection with the base is
    // empty, the hole is open end to end -- flat, boss, shell, ceiling and seat -- and no face of the
    // seat swallowed it.
    // ONE PIECE PER STEP OF THE CUT, EACH PLACED BY ITS LOWER END, because cylinder() grows toward +Z:
    // the collar's rod runs 98.40 to 101.80 and the tent's 91.65 to 101.80, so the tent spans the collar
    // band as well and tests the roof there -- the band the cut used to leave round. The tent's piece is
    // 0.5 mm narrower than the cut and is ramped 0.5 mm inside the cut's own ramp, so it stays strictly
    // inside the void it is testing and rides on no face of it. Placing the collar's piece from the flat
    // upward -- which is what this probe used to do -- leaves the collar's own band untested, and an
    // untested band is exactly where a hole that never got cut hides: the probe then reports empty on a
    // closed part (see gland_hole_cut).
    translate([0, gland_cy, gland_flat_z - gland_round - 0.2])
        cylinder(d = gland_d - 1, h = gland_round + 2.2);
    intersection() {
        translate([0, gland_cy, gland_nut_z - 0.5])
            prism_xy(gland_flat_z + 2 - gland_nut_z + 0.5)
                teardrop_xy(gland_d / 2 - 0.5, gland_tear);
        gland_roof_ramp(0.5);
    }
}

module m4_probe() {
    // The wall screws' way through, as a rod 1 mm narrower than the hole: it starts in the cavity, in
    // the air 3.5 mm clear of the pocket's mouth, crosses the pocket's floor and the plate, and ends
    // outside the case. Empty against the base means both cuts are there and line up.
    m4_points() translate([0, inner_d - pocket_m4 - 2, 0]) rotate([-90, 0, 0])
        cylinder(d = screw_m4_d - 1, h = pocket_m4 + wall + 4);
}

module gland_marker() {
    // The bought PG7 and its cable, as markers: what the printed parts have to accept, drawn where it
    // will sit. The thread passes through the hole, the flange's washer lands on the flat, the locknut
    // comes up inside onto the pad's seat, and the cable leaves straight up.
    color("orange", 0.85) {
        translate([0, gland_cy, gland_flat_z]) cylinder(d = 16.0, h = 3.50);         // the body's flange
        translate([0, gland_cy, gland_flat_z]) cylinder(d = 12.0, h = 9.00);         // its thread, outside
        translate([0, gland_cy, gland_flat_z + 9.00]) cylinder(d = 5.00, h = 26.0);  // the cable
    }
    color("gold", 0.85) translate([0, gland_cy, gland_nut_z]) cylinder(d = gland_nut_d, h = 2.40);
}



module joint_lip() {
    // The LID's lip: the lap band as an added ring, its outer surface the case's own (lap_proud is 0.0,
    // so nothing stands proud and nothing steps), its inner surface lap_step in, which makes the ring
    // 1.50 mm thick. Clipped by crown_outer() only as a guard: the crown reaches the case's full radius
    // at y = 5.0 and the whole band is behind that, so the clip never bites unless joint_y is ever moved
    // forward of 5.0.
    intersection() {
        prism_xz(lap_d + eps, joint_y - eps)
            difference() { outline_offset(-lap_proud); outline_offset(lap_step); }
        crown_outer();
    }
}

module joint_recess_cut() {
    // The BASE's side of the lap: the outer lap_step + lap_gap of its wall over the same band. What is
    // left is a 1.70 mm rim that the lip slides over with 0.20 mm of clearance all the way round. A 2D
    // difference extruded in the band, cut from the base: the recess is exactly the material that has
    // to go, and nothing else in the band is touched. The carriers' gussets do reach into the wall, but
    // they stop 0.17 mm short of this cut at the gusset's own top edge (30.53 against 30.70; what keeps
    // that so is fitcheck_joint's "carriers"), and the cradles' own mouth face starts at 11.05, 0.04 mm
    // behind this band -- which is the clearance
    // ADR-028 had to buy after a first cut reached into it and the boolean came back with the ring in
    // place).
    difference() {
        // The band is cut against the rim's offset on its own -- no intersection with body() and no
        // outline_outer() in the way. Both of those put a surface of the cut EXACTLY on the base's own
        // outer surface, and the boolean came back with a 0.03 mm3 skin of the band left behind, in the
        // corner where the recess's end face meets the outer surface (found when ADR-034's stretch moved
        // the cradles and fitcheck_pair stopped being empty). Inside the band the body IS the outline,
        // so the ring this cuts is the same ring, minus the coplanar face.
        prism_xz(lap_d + 2 * eps, joint_y - eps) square([400, 400], center = true);
        prism_xz(case_d, 0) outline_offset(lap_step + lap_gap);
    }
}

module gasket(t = gasket_t, inset = 0) {
    // The gasket ring itself (ADR-017), drawn where it seals: flat on the shoulder the lap leaves -- the
    // base's 1.70 mm rim at the joint plane -- with the two screws squeezing it from 1.00 to the 0.70
    // the joint closes by. It is a SEPARATE part and belongs to neither half: it is PRINTED IN TPU 95A
    // (2026-09-26, ADR-024's amendment) and printed soft, which is why nothing here is unioned into
    // base() or lid(). Its outer edge is the rim's own outer edge and its inner edge the
    // case's inner surface, so it is 1.70 mm wide and clears the lip by exactly the lap's 0.20 mm.
    //   t     -- thickness, from the rim's face forward (the default is the free one; the fit check
    //            asks for the squeezed 0.70, because that is the gap it has to fit in);
    //   inset -- a hair smaller in both directions, for checks whose surfaces would otherwise be
    //            coplanar with the metal they sit on. CGAL returns a zero-thickness sheet for those,
    //            and a sheet is not nothing.
    prism_xz(t, gasket_y - t)
        difference() { outline_offset(gasket_od + inset); outline_offset(gasket_id + inset); }
}

// ------------------------------------------------------------------- the two parts

module base() {
    // Back tray: closed on the wall face -- the one face that cannot carry anything, because the case
    // is bedded flat on the post -- and opened instead through its BOTTOM, where the two microphone
    // slots pierce the wall just behind the unit (step 3 of the feature list), and through its TOP,
    // where the cable gland does (ADR-025). What it carries is the three pads that push the unit forward
    // onto the seat, the two carriers the lid screws into (ADR-031: they key into the side walls now
    // instead of climbing from the back plate), the four arcs that cradle the unit at both
    // ends (ADR-028, ADR-029: the collar that used to hold its back end is out), the recess the lid's
    // lip drops into (the lap), the boss the gland sits on and the pad its locknut bears on.
    // The vent is cut through its side (ADR-026). Nothing is added to the sides: what holds the case is
    // the two M4 through this back plate, whose pockets and holes the cuts below carry (ADR-021, ADR-027).
    difference() {
        union() {
            difference() {
                intersection() { body(); keep_above(joint_y); }
                cavity();
            }
            m3_carriers();
            unit_cradles();
            gland_boss();
            gland_nut_pad();
        }
        m3_carrier_holes();
        mic_slot_cut();
        gland_hole_cut();
        m4_pockets();
        vent_cut();
        joint_recess_cut();
    }
    unit_pads();
}

module lid() {
    // Front shell: the closed grille field over the unit's own grille, the button, the two
    // counterbored holes whose screws pull it down onto the base's carriers (grown off the base's side
    // walls, ADR-031), and the lip -- the outer
    // lap_step of its shell carried lap_d back past the joint plane, flush with the case's own
    // surface. The unit's seat and the grille are both at 6.25 or in front of it, so an 8.0 joint
    // leaves every feature of the front on the lid.
    difference() {
        union() {
            difference() {
                intersection() { body(); keep_below(joint_y); }
                cavity();
            }
            m3_lid_boss();
            joint_lip();
        }
        unit_seat_cut();
        grille_cut();
        button_cut_hole(btn_cut);
        button_lands_cut();
        m3_lid_cuts();
    }
}

// ------------------------------------------------------------------- ghosts (review only)

module ghost_board() {
    // Board standing up, its own +Y (microphones, 2x9 header) pointing down: the microphones
    // end up low and the components face the back plate (ADR-014).
    translate([0, board_cy, board_cz]) rotate([-90, 0, 0])
        cylinder(d = board_dia, h = board_t, center = true);
}

module ghost_speaker() {
    translate([0, spk_cy, spk_cz]) rotate([-90, 0, 0])
        cylinder(d = spk_od, h = spk_d, center = true);
}

module ghost_unit() {
    // The assembled Waveshare, one cylinder in two steps: the grille disc (O52) sits 2.90 mm proud of
    // the body's face, measured in the vendor STEP, and the body below it is the O57.5. Modelling it as
    // a plain O57.5 cylinder overstated the front material by up to 2.9 mm and made the fit check lie.
    translate([0, unit_face_y + 1.45, unit_cz]) rotate([-90, 0, 0])
        cylinder(d = 52.00, h = 2.90, center = true);
    translate([0, unit_face_y + 2.90 + (unit_h - 2.90) / 2, unit_cz]) rotate([-90, 0, 0])
        cylinder(d = unit_dia, h = unit_h - 2.90, center = true);
}

module ghosts(which = "parts") {
    // Internal volumes, drawn almost solid so they read through the translucent shell.
    if (which == "parts" || which == "both") {
        color("green", 0.9) ghost_board();
        color("orange", 0.9) ghost_speaker();
    }
    if (which == "unit" || which == "both") {
        color("gold", 0.9) ghost_unit();
    }
}

module wall() {
    // The shell: the body minus the cavity. Intersecting it with a ghost has to yield NOTHING.
    difference() { body(); cavity(); }
}

module ghosts_pairwise() {
    // Ghost against ghost: the parts must not fight each other either. This pair is what the rejected
    // layout (bare board in front of a bare speaker) had to satisfy; the unit that was actually chosen
    // is one body, so it has nothing to fight.
    intersection() { ghost_board(); ghost_speaker(); }
}

module m4_points() {
    // Where the two wall screws are, and every feature of them: a quarter of the height up, a quarter
    // down, on the centre line. Children land in that frame (y = 0 at the plate's inner face).
    for (z = m4_z) translate([m4_x, 0, z]) children();
}

module m4_heads() {
    // Just the two M4 heads, seated in their pockets on the plate's inner face. The cradles' fit check
    // bites these: at 24.2 the head's centre is 9.2 mm off the unit's axis and its O8 reaches 13.2,
    // against a band that lives at 29.0, so they do not meet -- and that check is what keeps it that way
    // if either one moves. The depth keeps them clear too: the pocket's mouth is at 53.80 and the back
    // band's deep face at 53.30.
    color("darkorange", 0.95)
        m4_points() translate([0, inner_d - pocket_m4, 0])
            rotate([-90, 0, 0]) cylinder(d = m4_head_d, h = pocket_m4);
}

module wall_markers() {
    // The two M4 into the masonry, as screws: a head seated in the 1.5 mm pocket on the plate's inner
    // face and a shank that carries on through the plate and into the wall behind it. The upper one is
    // above the unit, in free air; the lower one sits behind the unit (inside its O57.5 footprint, which
    // is why the pocket has to be shallow: the gap there is 1.80 mm and the head is 1.50).
    m4_heads();
    color("darkorange", 0.95)
        m4_points() translate([0, inner_d, 0])
            rotate([-90, 0, 0]) cylinder(d = screw_m4_d, h = 22);
}

module review_view() {
    // What you see when you open this file, and what part = "review" / "screwplan2" renders: the joint in
    // one piece, with nothing cut away. Everything it draws is switchable from the Customizer -- the
    // show_* block at the top of the file -- and with the switches untouched this is the view exactly as
    // it always was.
    //
    // The shell goes in as a % (background) object, which does not occlude, so the markers -- drawn after
    // it, opaque -- stay visible straight through it. One background object only: --render culls the rest
    // (measured here the hard way). `show_solid` is the way out of that: the same shell drawn opaque, for
    // looking at the outer form and for checking the markers against a real surface.
    // The unit as the ordinary ghost, NOT a % one: --render only carries one background object, and with
    // unit also a % it vanished. Opaque, it still lets the unit's own O57.5 read against the bore it
    // sits in, which is what the lap looks like from the front.
    if (show_lid || show_base) {
        if (show_solid) {
            if (show_base) color("grey", 0.85) base();
            if (show_lid)  color("silver", 0.85) lid();
        } else {
            %union() { if (show_base) base(); if (show_lid) lid(); }
        }
    }
    if (show_unit)   ghosts("unit");
    if (show_screws) screw_markers2();
    if (show_cradles) color("green", 0.85) unit_cradles();
    if (show_m4)     wall_markers();
    if (show_gland)  gland_marker();
    if (show_vent)   color("deepskyblue", 0.85) vent_marker();
    if (show_mic_mem) color("dodgerblue", 0.85) mic_membrane_marker();
    if (show_gasket) color("magenta", 0.85) gasket();
}

module translucent(which) {
    // The shell goes in as a % (background) object, NOT as color(..., alpha). Measured on this very
    // model, a white shell at alpha 0.15 produced zero pixels of the internal colours in the PNG,
    // in preview and with --render; the % modifier with --render keeps all three colours visible
    // (green 4.4 percent of the frame, red 5.3, orange 1.2 in a test rig).
    %union() { base(); lid(); }
    ghosts(which);
}

// ------------------------------------------------------------------- output
//
// One selector, `part`, for everything. A -D does override the file's own assignment (tested with a
// two-line file). What does NOT work is trusting the PNG export to show a translucent shell: without
// --render it renders opaque, the internal volumes vanish, and two views that must differ come out
// byte-identical.

if (part == "base") {
    base();
} else if (part == "lid") {
    lid();
} else if (part == "gasket") {
    // The gasket ring on its own, for printing in TPU: 1.70 mm wide, 1.00 mm thick, and its shape is
    // the case's own contour between the rim's edges.
    gasket();
} else if (part == "cap") {
    // The two caps, laid down for printing: their flat bottom is already the -Y side (the lid prints on
    // its face, so -Y is the bed), so one rotation puts both on the bed and their crowned tops up -- a
    // rise of 0.46 over O5.50, 1.4 degrees from horizontal, which needs nothing under it.
    translate([0, 0, m3b_face_y + cap_h]) rotate([-90, 0, 0]) cap_pair();
} else if (part == "assembly") {
    // Opaque, for the outer form.
    base();
    lid();
    cap_pair();
    ghosts("unit");
} else if (part == "inside") {
    // The review view now: the shell translucent, the assembled unit inside it.
    translucent("unit");
} else if (part == "inside_parts") {
    // The layout that was rejected (bare board, bare speaker, our own chamber), kept as the record.
    translucent("parts");
} else if (part == "screwplan2" || part == "review") {
    // REVIEW 2, whole: the view the file opens with (part = "review"), and the same under its own name so
    // a target can render it. No cutaway.
    review_view();
} else if (part == "screwplan") {
    // The under-review plan: the shell semi-transparent (as the default view), the unit inside, and
    // the two screw sets as rods. Review only: nothing here is cut.
    translucent("unit");
    screw_markers();
} else if (part == "section") {
    // Cutaway. Base, lid and the ghost are all cut at the same plane, so the half that remains
    // shows the real stack. The proposed screws are drawn in, to check them against the unit.
    difference() {
        union() {
            color("grey") base();
            color("silver") lid();
            ghosts("unit");
            screw_markers();
        }
        translate([-200, -60, -60]) cube([200, 400, 400]);   // cut away X > 0
    }
} else if (part == "exploded") {
    // The two printed parts pulled apart, with the unit they hold.
    color("silver") base();
    color("grey") translate([0, -58, 0]) lid();
    ghost_unit();
} else if (part == "cradles") {
    // The four arcs on their own, nothing else: what the fit check bites (fc = "cradles"), and the only
    // way to measure the arcs' own surfaces -- the band that hugs, where the ramp starts and where it
    // fades -- without the shell's own material in the way of the probe.
    unit_cradles();
} else if (part == "fitcheck") {
    // The unit against the PRINTED parts, not against `wall`: wall is the un-cut shell, so it would
    // report the front wall where the lid's seat and window have already taken the material away.
    // The unit spans the split, so both parts are in the test.
    intersection() { union() { base(); lid(); } ghost_unit(); }
} else if (part == "fitcheck_parts") {
    intersection() { wall(); ghosts("parts"); }
} else if (part == "fitcheck_internal") {
    ghosts_pairwise();
} else if (part == "fitcheck_joint") {
    // REVIEW 3: the screw against both printed parts, and the carrier and the boss against their
    // neighbours. Must be empty.
    fitcheck_joint();
} else if (part == "fitcheck_pair") {
    // The two parts against each other, minus the joint plane they legitimately share: must be empty.
    // The plane itself is a contact and not an interference -- the base's shell and the lid's are both
    // cut at joint_y, so CGAL hands back a zero-thickness sheet there (0.000 mm3, 62 mm wide, no depth)
    // -- so one eps either side of it is taken out of the test. What is left is every real overlap:
    // above all the lap, where the lip sits inside the base's recess with 0.20 mm to spare.
    intersection() {
        base();
        lid();
        union() { keep_above(joint_y + eps); keep_below(joint_y - eps); }
    }
} else if (part == "probe_grille") {
    // Against the LID (not against `wall`, which is the un-cut shell): empty means every hole of the
    // field is open through the front wall. The probe is 1.0 mm smaller than the cut, so it does not
    // ride on the hole's wall.
    intersection() { lid(); grille_hole_cut(grille_hole - 1.0); }
} else if (part == "fitcheck_cap") {
    // The caps against the LID, in the case's frame: must be empty. It asks that the cap's O5.50 finds
    // its 5.70 bore and that its crowned top does not stand on the crown it is cut from -- the two ways
    // this little part can be wrong. Both ends of its stack are derived (the bore's floor from the
    // crown, its bottom from the head's 3.00), so what this check bites is a NUMBER that moved.
    intersection() { lid(); cap_pair(); }
} else if (part == "probe_button") {
    intersection() { lid(); button_cut_hole(btn_cut - 1.0); }
} else if (part == "probe_mic") {
    // Against the BASE, like probe_grille is against the lid: empty means both microphone slots are open
    // from outside the case into the cavity, through the wall. The probe is narrower and shorter
    // than the cut and spans the whole depth of the wall, so it proves the opening end to end.
    intersection() { base(); mic_probe(); }
} else if (part == "probe_gland") {
    // Against the BASE as well. Empty means the gland's hole is open end to end -- the boss's flat, the
    // shell, the cavity's ceiling and the locknut's pad -- and that the teardrop, in the round collar,
    // in the pad and in the shell at once, is one continuous opening rather than a pocket in any of them.
    intersection() { base(); gland_probe(); }
} else if (part == "probe_m4") {
    // Against the BASE. Empty means both wall screws have a way through: the head's pocket in the
    // plate's inner face, then the O4.50 clearance hole through the 3.40 of plate and out the back.
    // The rod is 1 mm narrower than the hole and spans the pocket's floor as well, so a pocket cut
    // without its hole -- or a hole without its pocket -- cannot pass this.
    intersection() { base(); m4_probe(); }
} else if (part == "probe_vent") {
    // Against the BASE. Empty means the vent is a hole through the side wall and not a pocket in it:
    // the rod is 1 mm narrower than the O4.20 and spans the wall from inside the cavity to outside.
    intersection() { base(); vent_probe(); }
} else if (part == "probe_vent_nut") {
    // Against the BASE, the LID and the UNIT (ADR-036). Empty means the M5 breather's nut and a O16
    // flat seat round the hole land on clear, flat inner wall -- above the M3 carrier's gusset
    // (which tops out at 73.50) and clear of everything else. The nut's dimensions are the standard
    // M5 envelope, provisional until the bought valve is calipered.
    intersection() { union() { base(); lid(); ghost_unit(); } vent_nut_probe(); }
} else if (part == "probe_carrier") {
    // Against the BASE, and the one probe in the file that is a DIFFERENCE and not an intersection: it
    // asks that the carriers' material IS there (the insert's seat inside the boss's wall, and the
    // gusset's own middle), so it cuts its rods out of the base and must come back empty. The others
    // ask whether two solids touch; this one asks whether a solid exists at all -- and a carrier once
    // built in the wrong frame passed every one of them by floating clear of everything.
    difference() { carrier_probe(); base(); }
} else if (part == "fitcheck_gasket") {
    // The ring against both halves AT THE JOINT'S CLOSED GAP: the lid lifted the 0.70 the ring is
    // squeezed to, because in the dry, printed position that space is simply the lid's own material.
    // Empty then means the seat is real -- the ring lands on the base's rim, clears the lip by the
    // lap's 0.20 mm, and the lip still reaches 2.30 into the recess -- and that the ring is squashed
    // and not crushed. Its own 0.01/0.02 inset is what keeps its surfaces off the ones it sits on:
    // a contact between coplanar faces is a zero-thickness sheet to CGAL, not nothing, which is why
    // fitcheck_pair takes an eps either side of joint_y as well.
    intersection() {
        translate([0, -eps, 0]) gasket(gasket_gap - 2 * eps, eps);
        union() { base(); translate([0, -gasket_gap, 0]) lid(); }
    }
} else {
    // Default, so opening this file shows where the planned screws go. In one piece: a cutaway was not
    // readable.
    review_view();
}
