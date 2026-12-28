// Mongolian script joinable toy blocks
// Sam Ettinger <ettingersam@gmail.com>
// October 2026

// This is meant to be run in the command line, not the GUI

include <handy.scad>
include <primitives.scad>
include <mongol_unicode_points.scad>

$fn = $preview ? 32 : 128;

// Important geometry
sideWallThickness = 0.6; // millimeters
bottomWallThickness = 0.4; // millimeters
topWallThickness = 1.0;
stemWidth = 7.2;     // millimeters
blockHeight = 7.2;
bridgeHeight = 3.0;
bridgeWidth = 1.8;

magnetDiameter = 5.0;
magnetThickness = 1.6;

// At default font size 10, Mongolian Baiti font, the stem is approx 1.234mm wide beginning around 4.93
// To get it to 8mm width, we must use font size 64.830
// We also move it left by 31.96mm if using the default alignment
leftOffset = 31.96/8*stemWidth;
textScale = 64.830/8*stemWidth;

MB = "Mongolian Baiti";
INITIAL = "Initial";
MEDIAL = "Medial";
FINAL = "Final";
ISOLATE = "Isolate";

// Modes that we can operate in:
//   GET_ENDS: find the min/max y values for the glyph's stem so we know where to place the magnet or joint
//   MAGNET: add a lil box inside the block to embed a lil neodymium magnet
//   SNAP: add a socket at the top and/or a ball joint at the bottom of the glyph
//   NONE: just make the block without anything else
GET_ENDS = "Get ends";
MAGNET =   "Magnet";
SNAP =     "Snap";
NONE =     "None";

// Subtractive socket part of the ball-socket joint; must be cut away from wall
module socketSub() {
  union() {
    cuboid(3, 3*wallThickness, 2.3, T, T, F);
    dz(2.3) rx(90) cylinder(h=3*wallThickness,r=2, center=T);
  }
}

// Additive part of the ball in the ball-socket joint
module ballAdd() {
  rx(90) difference() {
    union() {
      dz(-.01) cuboid(3, 2, wallThickness+0.01, T, F, F);
      dz(-.01) dy(2) cylinder(h=wallThickness+0.01,r=2);
      dz(1) cuboid(3.8, 2, wallThickness, T, F, F);
      dz(1) dy(2) cylinder(h=wallThickness,r=2.4);
    }
    rz(180) cuboid(20, 10, 10, T, F, F);
  }
}

module ballSub() {
  intersection() {
    dz(2) rx(90) cylinder(h=5,r=2.4, center=T);
    cuboid(1, 5, 4.8, T, T, F);
  }
}

// Chamber to hold magnet at the bottom (ball) end of the glyph
// Meant for 5mm diameter, 1.6mm thick magnets
module bottomMagnet() {
  difference() {
    cuboid(stemWidth, 2*sideWallThickness+magnetThickness+0.12, blockHeight, T, F, F);
    dz(bottomWallThickness) dy(sideWallThickness) cuboid(stemWidth-2*sideWallThickness, magnetThickness+0.12, blockHeight-topWallThickness-bottomWallThickness, T, F, F);
  }
}

// Chamber to hold magnet at the top (socket) end of the glyph
// Meant for 5mm diameter, 1.6mm thick magnets
module topMagnet() {
  rz(180) bottomMagnet();
}

// Generate the 2d outline of the character we want, lined up the way we want
module make2DChar(hex, form=INITIAL) {
  if (form == INITIAL) {
    rz(-90) dy(-leftOffset) dy(-stemWidth/2) text(chr([each hex,ZWJ]), font=MB, language="mn", script="mongolian", size=textScale);
  } else if (form == MEDIAL) {
    rz(-90) dy(-leftOffset) dy(-stemWidth/2) text(chr([ZWJ,each hex,ZWJ]), font=MB, language="mn", script="mongolian", size=textScale);
  } else if (form == FINAL) {
    rz(-90) dy(-leftOffset) dy(-stemWidth/2) text(chr([ZWJ,each hex,ZWNJ]), font=MB, language="mn", script="mongolian", size=textScale);
  } else {
    rz(-90) dy(-leftOffset) dy(-stemWidth/2) text(chr([each hex,ZWNJ]), font=MB, language="mn", script="mongolian", size=textScale);
  }
}

// To turn 2d char into block, we need to manually add the vertical distance measures
// the "mode" param can be MAGNET, SNAP, NONE, or GET_ENDS
// "socket" is the y-axis position of the top of the glyph stem; either a snap-hole or a magnet box goes there if this value is defined
// "ball" is the y-axis position of the bottom of the glyph stem; either a ball joint thing or a magnet box goes there if this value is defined
// If the character has islands, we can add joiner sticks by listing them as pairs of 2d coordinates (orrr we'll be hacky and throw them in some other way, unsure yet)
module makeBlock(hex=0x1820, form=INITIAL, mode=NONE, socket=undef, ball=undef, bridges=[]) {
  union() {
    difference() {
      union() {
        // Add main body of glyph
        linear_extrude(blockHeight,convexity=3) { make2DChar(hex, form); }
        
        // Add bridges, if there are any
        for (bridge=bridges) {
          scalee = stemWidth/8;
          linear_extrude(3) projection() {
            tube([bridge.x.x*scalee, bridge.x.y*scalee, 0],[bridge.y.x*scalee, bridge.y.y*scalee, 0],radius=bridgeWidth/2);}
          }
          
        // Add bottom ball if ball defined AND mode == SNAP
        if(!is_undef(ball) && mode==SNAP) {dy(ball) ballAdd();}
        }
        
      // Subtract the inset
      linear_extrude(blockHeight-topWallThickness,convexity=3) {offset(r=-sideWallThickness/2) offset(delta=-sideWallThickness/2) make2DChar(hex, form);}
      
      // Subtract bottom ball split if ball defined AND mode == SNAP
      if (!is_undef(ball) && mode==SNAP) {dy(ball) ballSub();}
      
      // Subtract top socket if socket defined AND mode == SNAP
      if (!is_undef(socket) && mode==SNAP) {dy(socket) socketSub();}
    }
    
    // Add top block if socket defined AND mode==MAGNET
    if (!is_undef(socket) && mode==MAGNET) {dy(socket) topMagnet();}
    
    // Add bottom block if ball defined AND mode == MAGNET
    if (!is_undef(ball) && mode==MAGNET) {dy(ball) bottomMagnet();}
  }
}

// A vastly simplified version of makeBlock() for the case where we're just trying to measure how long the stem is
module getStemLength(hex=0x1820, form=INITIAL) {
  intersection() {
    linear_extrude(blockHeight,convexity=3) { make2DChar(hex, form); }
    cuboid(stemWidth/4, 10e3, 10e3, T, T, T);
  }
}

// Anticipate arguments being passed from CLI
//   mode: GET_ENDS, MAGNET, SNAP, or NONE 
//   sequence: single hex value or array of hex values for Mongolian letters
//   pos: ISOLATE, INITIAL, MEDIAL, FINAL
//   bridges: array of pairs of 2d points
//   ball:
//   socket
///////////////WHAT TO DO IF NOT ALL VALUES ARE DEFINED?

if (!is_undef(mode) && mode == GET_ENDS) {
  getStemLength(sequence, pos);
} else {
  makeBlock(sequence, pos, mode, socket, ball, bridges);
}