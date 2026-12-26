#!/usr/bin/env python3
"""Lists an exported pack and fails if the build without the AI art holds any picture (Michael, Dec 26).

  python3 tools/check_no_art_pack.py export/no_art_windows/NoSaintsAtSundown.pck

It works from an allowed list, so new art can't slip in: every picture in the pack must be named in ALLOWED, wherever it's kept and whatever
it's called. A picture is found by its name, by its contents (so a renamed one is still caught), or as a texture saved inside a scene or resource.
Music is checked against the preset's own list: a generated track the preset leaves out mustn't be in the pack.
"""
import re
import struct
import sys

# Pictures that may ship. Michael's drawing of the map, once he's made it.
ALLOWED = {"assets/plain/town_map.png"}
PICTURE_NAMES = re.compile(r"\.(png|webp|jpe?g|svg|bmp|tga|gif|ico|exr|hdr|dds|ktx2?|ctex|ctexarray|ctex3d|glb|gltf|fbx|obj|blend|mesh|ogv)(\.import|\.remap)?$", re.I)
PICTURE_STARTS = (b"\x89PNG", b"RIFF", b"\xff\xd8\xff", b"GST2", b"GSTL", b"GST3", b"GIF8", b"BM", b"\x00\x00\x01\x00", b"DDS ")
TEXTURES_INSIDE = re.compile(rb"\b(ImageTexture|PortableCompressedTexture2D|CompressedTexture2D|Image)\x00")
LEFT_OUT = re.compile(r"^(assets/art/|assets/ui/|\.godot/imported/(?!town_map\.png-).*\.ctex)|ui/puppets/.*\.(tscn|scn)")
GENERATED_MUSIC = re.compile(r"town_square_[ab]\.ogg")


def read_pack(path):
	"""[(name, first bytes or whole small file)] for every file in a Godot 4 pack."""
	out = []
	with open(path, "rb") as f:
		def u32():
			return struct.unpack("<I", f.read(4))[0]

		def u64():
			return struct.unpack("<Q", f.read(8))[0]
		if f.read(4) != b"GDPC":
			sys.exit("%s isn't a Godot pack" % path)
		version = u32()
		if version not in (2, 3, 4):
			sys.exit("Pack format %d isn't one this check can read" % version)
		f.read(12)
		flags = u32()
		if flags & 1:
			sys.exit("The pack's list is encrypted, so it can't be checked")
		base = u64()
		if version >= 3:
			f.seek(u64())
		else:
			f.read(64)
		entries = []
		for _ in range(u32()):
			name = f.read(u32()).rstrip(b"\x00").decode("utf-8")
			offset, size = u64(), u64()
			f.read(16)
			u32()
			entries.append((name.removeprefix("res://"), base + offset, size))
		for name, offset, size in entries:
			f.seek(offset)
			whole = name.endswith((".scn", ".res", ".tscn", ".tres"))
			out.append((name, size, f.read(size if whole else min(size, 16))))
	return out


def bad_pictures(files):
	bad = []
	allowed_copies = tuple(".godot/imported/%s-" % a.rsplit("/", 1)[1] for a in ALLOWED)
	for name, _size, data in files:
		if name.removesuffix(".import").removesuffix(".remap") in ALLOWED or name.startswith(allowed_copies):
			continue
		sound = name.endswith((".wav", ".sample"))
		if PICTURE_NAMES.search(name) or LEFT_OUT.search(name):
			bad.append((name, "a picture, or from a folder this build leaves out"))
		elif data.startswith(PICTURE_STARTS) and not sound:
			bad.append((name, "its contents are a picture"))
		elif TEXTURES_INSIDE.search(data):
			bad.append((name, "has a texture saved inside it"))
	return bad


def main(argv):
	if len(argv) != 2:
		sys.exit(__doc__)
	files = read_pack(argv[1])
	bad = bad_pictures(files)
	with open("export_presets.cfg", encoding="utf-8") as f:
		block = f.read().split('name="Windows (no art)"', 1)[1]
	if "town_square_*" in re.search(r'exclude_filter="(.*?)"', block).group(1):
		bad += [(n, "generated music the preset leaves out") for n, _s, _d in files if GENERATED_MUSIC.search(n)]
	kinds = {}
	for name, size, _data in files:
		ext = name.rsplit(".", 1)[-1]
		count, total = kinds.get(ext, (0, 0))
		kinds[ext] = (count + 1, total + size)
	print("%d files in the pack" % len(files))
	for ext, (count, total) in sorted(kinds.items(), key=lambda kv: -kv[1][1]):
		print("  %-12s %5d  %9.1f KB" % (ext, count, total / 1024))
	for name, why in bad:
		print("FAIL %s: %s" % (name, why))
	print("FAIL: %d files shouldn't be here" % len(bad) if bad else "OK: no pictures in the pack")
	return 1 if bad or len(files) < 100 else 0


if __name__ == "__main__":
	sys.exit(main(sys.argv))
