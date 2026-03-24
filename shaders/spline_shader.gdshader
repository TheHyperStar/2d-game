shader_type canvas_item;

uniform sampler2D texture_sheet;

const int FILL = 0;
const int GROUND = 1;
const int LEFT_WALL = 2;
const int RIGHT_WALL = 3;
const int CEILING = 4;

const int OUTER_TOP_RIGHT_CORNER = 5;
const int OUTER_TOP_LEFT_CORNER = 6;
const int OUTER_BOTTOM_RIGHT_CORNER = 7;
const int OUTER_BOTTOM_LEFT_CORNER = 8;

const int INNER_TOP_RIGHT_CORNER = 9;
const int INNER_TOP_LEFT_CORNER = 10;
const int INNER_BOTTOM_RIGHT_CORNER = 11;
const int INNER_BOTTOM_LEFT_CORNER = 12;

// OPTIONAL ground protrusions off the edges.
const int GROUND_END_PROTRUSION_LEFT = 13;
const int GROUND_END_PROTRUSION_RIGHT = 14;


uniform vec4[14] image_array; // The array containing all the texture bounds, indexed with the CONSTS above.
uniform bool protrude_ground_ends = false; // If True, there will be protrusions from the ends of the ground.

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	
	// Determine image region from the RED map of the face.  There are 14 possible.
	// Exponent will always be 123 (^-4)
	uint uv_fraction = floatBitsToUint(fract(VERTEX.r));
	// Sample the image region using the FIRST UV of the mesh.  UV(0,0) is top left, (1,1) is bottom right.
	COLOR = 
}	

//void light() {
	// Called for every pixel for every light affecting the material.
	// Uncomment to replace the default light processing function with this one.
//}
