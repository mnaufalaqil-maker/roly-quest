extends TileMapLayer

# Peta teks: satu string = satu baris ubin, 60 karakter.
# Titik (.) berarti kosong.
@export var level_map: Array[String] = [
	"............................................................", # baris 0
	"............................................................", # baris 1
	"............................................................", # baris 2
	"............................................................", # baris 3
	"............................................................", # baris 4
	"............................................................", # baris 5
	"............................................................", # baris 6
	"............................................................", # baris 7
	"....................LGGR....................................", # baris 8
	"............LGR...............LGR...........................", # baris 9
	"LGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGR", # baris 10
	"DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD", # baris 11
]

# Huruf -> source_id di TileSet.
const SOURCES := {
	"G": 0,
	"L": 1,
	"R": 2,
	"D": 3,
}

func _ready() -> void:
	# Bangun ubin dari peta saat scene dimulai.
	for row in range(level_map.size()):
		var line: String = level_map[row]
		if line.length() != 60:
			push_warning("Baris %d punya %d karakter (harus 60)." % [row, line.length()])
		for col in range(line.length()):
			var ch := line[col]
			if ch == ".":
				continue
			if SOURCES.has(ch):
				set_cell(Vector2i(col, row), SOURCES[ch], Vector2i(0, 0), 0)
