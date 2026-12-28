// New primitives and redefined existing primitives
use <handy.scad>
use <vec3math.scad>

T = true;
F = false;

module rect(width, height, centerX=false, centerY=false, rounding=0) {
  x = centerX ? -width/2 : 0;
  y = centerY ? -height/2 : 0;
  if (rounding>0) {
    dx(x) dy(y) offset(r=rounding) offset(delta=-rounding) square([width, height]);
  } else {
    translate([x,y,0]) square([width, height]);
  }
}

// Generate a cylinder by defining start and end points
// TODO: make end caps better when tube is not equal radius on both ends
module tube(from, to, radius=1, caps=false, r1=undef, r2=undef, end1=0, end2=0) {
  r_from = r1==undef ? radius : r1;
  r_to = r2==undef ? radius : r2;
  v = to-from;
  // Get euler angles
  theta = atan2(v.y, v.x);
  phi = 90-atan2(v.z, norm([v.x,v.y]));
  translate(from) rz(theta) ry(phi) {
    dz(-end1) cylinder(h=norm(v)+end1+end2, r1=r_from, r2=r_to);
    if (caps) {
      dz (-end1) difference() {sphere(r_from); xy();}
      dz(norm(v)+end2) intersection() {sphere(r_to); xy();}
    }
  }
}

// Generate a prism of any profile, between any two points
module arbitrary_tube(from, to) {
  v = to-from;
  theta = atan2(v.y, v.x);
  phi = 90-atan2(v.z, norm([v.x,v.y]));
  translate(from) rz(theta) ry(phi) linear_extrude(norm(v)) children();
}

module cuboid(width, depth, height, centerX=false, centerY=false, centerZ=false, rounding=0) {
  x = centerX ? -width/2 : 0;
  y = centerY ? -depth/2 : 0;
  z = centerZ ? -height/2 : 0;
  translate([x,y,z]) {
    if (rounding>0) {
      dx(rounding) dy(rounding) cube([width-2*rounding,depth-2*rounding,height]);
      dy(rounding) dz(rounding) cube([width,depth-2*rounding,height-2*rounding]);
      dz(rounding) dx(rounding) cube([width-2*rounding,depth,height-2*rounding]);
      for (i=[rounding,width-rounding], j=[rounding,depth-rounding]) {
        tube([i,j,rounding],[i,j,height-rounding], rounding);
      }
      for (i=[rounding,width-rounding], j=[rounding,height-rounding]) {
        tube([i,rounding,j],[i,depth-rounding,j], rounding);
      }
      for (i=[rounding,depth-rounding], j=[rounding,height-rounding]) {
        tube([rounding,i,j],[width-rounding,i,j], rounding, caps=true);
      }
    } else {
      cube([width, depth, height]);
    }
  }
}

module torus(R, r, phi=360, rounded=false, center=false) {
  offset = center ? -phi/2 : 0;
  if (version_num() > 20151231) {
    rz(offset) union() {
      rotate_extrude(convexity=4, angle=phi) {
        difference() {
          dx(R) circle(r);
          projection() mx() yz();
        }
      }
      if (rounded) {
        dx(R) sphere(r);
        rz(phi) dx(R) sphere(r);
      }
    }
  } else {
    echo("Using a deprecated method for torus(); consider updating to OpenSCAD 2016 or newer");
    if (phi <= 180) {
      rz(offset) difference() {
        rotate_extrude(convexity=4) {
          dx(R) circle(r);
        }
        dy(-R-r) cube([3*R+3*r,2*(R+r),3*r], center=true);
        rz(phi-180) dy(-R-r) cube([3*R+3*r,2*(R+r),3*r], center=true);
      }
    } else if (phi <= 360 ) {
      rotate_extrude(convexity=4) {
        dx(R) circle(r);
      }
    } else if (phi < 360) {
      rz(offset) rz(180)
      difference() {
        torus(R,r,360);// full torus
        torus(R,r,360-phi);//partial torus
      }
    }
  }
}