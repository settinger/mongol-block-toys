import json, subprocess

blocks =[("a","ISOLATE"),
    ("a","INITIAL"),
    ("a","MEDIAL"),
    ("a","FINAL"),
    ("aα","ISOLATE"),
    ("e","INITIAL"),
    ("aα","MEDIAL"),
    ("aα","FINAL"),
    ("ζaα","ISOLATE"),
    ("é","ISOLATE"),
    ("é","INITIAL"),
    ("é","MEDIAL"),
    ("é","FINAL"),
    ("i","ISOLATE"),
    ("i","INITIAL"),
    ("i","MEDIAL"),
    ("i","FINAL"),
    ("j","INITIAL"),
    ("iα","MEDIAL"),
    ("ii","MEDIAL"),
    ("o","ISOLATE"),
    ("o","INITIAL"),
    ("o","MEDIAL"),
    ("o","FINAL"),
    ("oα","MEDIAL"),
    ("oα","FINAL"),
    ("ζu","ISOLATE"),
    ("ζu","INITIAL"),
    ("ö","ISOLATE"),
    ("ö","INITIAL"),
    ("oiβ","MEDIAL"),
    ("üα","FINAL"),
    ("aoiβ","MEDIAL"),
    ("eu","ISOLATE"),
    ("n","INITIAL", [[[-27,-13],[-16,-14.3]]]),
    ("nα","MEDIAL", [[[-27,-4],[-16,-3.6]]]),
    ("ŋ","MEDIAL"),
    ("ŋ","FINAL"),
    ("b","INITIAL"),
    ("b","MEDIAL"),
    ("b","FINAL"),
    ("p","INITIAL"),
    ("p","MEDIAL"),
    ("p","FINAL"),
    ("gα","INITIAL"),
    ("gα","FINAL"),
    ("h","INITIAL"),
    ("gγ","MEDIAL"),
    ("hα","INITIAL", [[[-39,-20],[-16,-11]]]),
    ("hα","MEDIAL", [[[-30,-21],[-16,-18.5]], [[-30,-7.2],[-16,-4.7]]]),
    ("gβ","FINAL"),
    ("hα","FINAL", [[[-30,-29],[-16,-22]], [[-25,-15],[-16,-22]]]),
    ("m","INITIAL"),
    ("m","MEDIAL"),
    ("m","FINAL"),
    ("l","INITIAL"),
    ("l","MEDIAL"),
    ("l","FINAL"),
    ("s","INITIAL"),
    ("s","MEDIAL"),
    ("s","FINAL"),
    ("ś","INITIAL", [[[25,-24],[18,-19]],[[29,-15.5],[18,-19]]]),
    ("ś","MEDIAL", [[[32,-11.5],[19,-13]],[[28,-20],[19,-13]]]),
    ("ś","FINAL", [[[32,-11.5],[19,-13]],[[28,-20],[19,-13]]]),
    ("t","INITIAL"),
    ("t","MEDIAL"),
    ("t","FINAL"),
    ("d","MEDIAL"),
    ("d","FINAL"),
    ("dα","INITIAL"),
    ("dα","FINAL"),
    ("ć","INITIAL"),
    ("ć","MEDIAL"),
    ("ć","FINAL"),
    ("j","MEDIAL"),
    ("j","FINAL"),
    ("y","INITIAL"),
    ("y","INITIAL"),
    ("r","INITIAL"),
    ("r","MEDIAL"),
    ("r","FINAL"),
    ("w","INITIAL"),
    ("w","MEDIAL"),
    ("w","FINAL"),
    ("f","INITIAL"),
    ("f","MEDIAL"),
    ("f","FINAL"),
    ("ḳ","INITIAL"),
    ("ḳ","MEDIAL"),
    ("ḳ","FINAL"),
    ("k","INITIAL"),
    ("k","MEDIAL"),
    ("k","FINAL"),
    ("c","INITIAL"),
    ("c","MEDIAL"),
    ("c","FINAL"),
    ("z","INITIAL"),
    ("z","MEDIAL"),
    ("z","FINAL"),
    ("ħ","INITIAL"),
    ("ħ","MEDIAL"),
    ("ħ","FINAL"),
    ("ř","INITIAL"),
    ("ř","MEDIAL"),
    ("ř","FINAL"),
    ("ł","INITIAL"),
    ("ł","FINAL"),
    ("ž","INITIAL"),
    ("ž","FINAL"),
    ("č","INITIAL")]

# Character replacements because MeshLab doesn't like all unicode characters in filenames
nameReplace = {
    "ζ": "-",
    "α": "1",
    "β": "2",
    "γ": "3",
    "δ": "4",
    "μ": "_",
    "ν": "-",
    "χ": "X",
    "ḳ": "k'",
    "ś": "sh",
    "ř": "rh",
    "ħ": "hr",
    "ć": "ch",
    "č": "cr",
    "ž": "zr",
    "ł": "lh",
    "ŋ": "ng",
}

mode="MAGNET"

mapping = str.maketrans(nameReplace)

scad = r"C:/Program Files/OpenSCAD/nightly/openscad.com"
cmd = r"C:\Windows\System32\cmd.exe"

#cmd = ["&", scad, "--enable", "unicode-identifiers", "--enable", "object-function"]

rawcmd = f'"{scad}" --enable unicode-identifiers --enable object-function'

for block in blocks:
    rawcmd = f'"{scad}" --enable unicode-identifiers --enable object-function'
    seq = block[0]
    pos = block[1]
    bridges = block[2] if len(block) > 2 else []

    outputName = seq.translate(mapping)

    if pos == "ISOLATE":
        rawcmd += f' -D "mode={mode}" -D "sequence=mn(\\"{seq}\\")" -D "pos={pos}"'
        if len(bridges)>0:
            rawcmd += f' -D "bridges={bridges}"'
        rawcmd += f' -o "out/{outputName}.{pos}.stl" mongol_cli_magnet.scad'
        #print(rawcmd)
        subprocess.run(rawcmd, shell=True, executable=cmd)
    else:
        # Run get_ends version of command line, export nothing.stl and geom.json
        rawcmd = f'"{scad}" --enable unicode-identifiers --enable object-function -D "mode=GET_ENDS" -D "sequence=mn(\\"{seq}\\")" -D "pos={pos}" -o "nothing.stl" --summary all --summary-file geom.json mongol_cli_magnet.scad'
        subprocess.run(rawcmd, shell=True, executable=cmd)
        # load geom.json, retrieve data["geometry"]["bounding_box"]["max"][1] and data["geometry"]["bounding_box"]["min"][1]
        with open("geom.json", "r") as file:
            data = json.load(file)
        minY = data["geometry"]["bounding_box"]["min"][1]
        maxY = data["geometry"]["bounding_box"]["max"][1]

        # if INIT: run and include ball
        # if MEDIAL: run and include ball and socket
        # if FINAL: run and include socket
        # in all cases, save file with name [sequence].[position].stl
        rawcmd = f'"{scad}" --enable unicode-identifiers --enable object-function  -D "mode={mode}" -D "sequence=mn(\\"{seq}\\")" -D "pos={pos}"'
        if len(bridges) > 0:
            rawcmd += f' -D "bridges={bridges}"'
        if pos == "INITIAL" or pos == "MEDIAL":
            rawcmd += f' -D "ball={minY}"'
        if pos == "MEDIAL" or pos == "FINAL":
            rawcmd += f' -D "socket={maxY}"'
        rawcmd += f' -o "out/{outputName}.{pos}.stl" mongol_cli_magnet.scad'
        subprocess.run(rawcmd, shell=True, executable=cmd)
