class_name TerrainCell
# This is used within a SplineTerrain object to partition it.

var edges_inside: PackedInt32Array
	
func add_edge(edge_index: int):
	edges_inside.append(edge_index)
