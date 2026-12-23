"""Everything about Agnes that was done by eye: outlines, stacking, and the numbers the scripts use.

The outline format is described in outline.py; edda.py explains each setting. All positions are pixels
in the portrait. "left" and "right" in layer names are the viewer's.

Her talking mouths are pictures Michael supplied, used as they are (SUPPLIED). Each mouth has its
own smile crease, so the portrait's crease is part of mouth_0, not the face. The bun swings from the gold rings. The curl at her temple bends, and the earring and pendant sway. Neck and
clothes never move apart, so they're one layer.
"""

from outline import load

S = """
bun|hair|9|hair_bun|205,373! 225,366! 250,355! 300,355! 340,365! 380,362! 420,365! 440,410! 485,440! 485,580! 445,581! 425,588! 402,600.5! 340,611! 230,606! 140,560! 140,440! 150,390!
hair|hair|9|hair|150,0! 850,0! 850,110! 800,190! 776,203! 762,187 748,196! 700,150! 640,160! 560,330! 520,390! 480,410! 410,398! 396,384! 390,382.5 370,381! 374.5,387! 373,391 362,394 340,389 325,379.8! 300,380 275,377.5 260,371.5! 258,373.5! 240,376 225,371.5! 190,373! 150,300!
curl|hair|5|hair_curl|798,595! 792,585 795,572 807,560 812,547 807,535 792,522 787,507 787,492 797,480 815,465 822,450 820,435 807,422 795,410 788,395 790,377 797,360 807,340 806,325 799,305 782,285! 772,270 767,255! 740,250! 735,190! 748,180! 762,187 776,203! 792,215 802,235 804,250 800,266! 820,287 832,310 835,325 830,342 820,362 810,382 810,397 822,412 837,430 840,447 830,467 815,482 801,495 800,507 810,522 819,537 819,552 807,567 796,576 794,585!
clothes|coral|9|clothes|30,1536! 30,760! 180,660! 290,630! 330,616! 400,602! 462,586! 480,600! 640,600! 652,557! 700,557 720,561 745,574 765,605! 860,620! 1010,800! 1010,1536!
neck|skin|7|clothes|463,425! 463,520! 462,600! 500,680! 640,640! 649,600! 650,570 654,546 660,537! 685,515! 560,460! 510,410!
pendant|gold|5|pendant|O318,921.7,51.5,54.8,15
drop|gold|4|left_earring|472.5,434! 476,446! 487.5,462.5 496,480 498.7,492.5 495,507.5 485,517.5 472.5,520.7 460,516 451,505 448.7,490 452.5,475 461,460 469,446!
eye_l|white|4|left_eye|622,282! 700,282! 700,322! 622,322!
iris_l|iris|2|left_iris|O682.5,298.5,9.6,17,0
eye_r|white|4|right_eye|733,282! 768.5,282! 768.5,319! 733,319!
iris_r|iris|2|right_iris|O761.8,299,6.2,15.5,0
face|skin|9|face|690,139.5! 705,144 717.5,154 732.5,172.5 744,192.5 752.5,210 761,220! 764.5,235 766.5,250 767.5,265 768,279! 769.5,291! 769.5,310! 768.6,313.6 768,323.6! 777,345 782,368 782,382 778,400 770,426 762,450 754,474! 753.6,500 750,514 742,528 730,537 714,542.4 700,543.4 680,541 658,538 640,532 610,524 580,514 550,501 532,489 520,478 510,462.5 502.5,442.5 496,414! 492,429 486,437! 461,440! 450,435.5 430,422.5 412,407 402,402 395,380 393,362 394,355! 412,350.5 450,347 472,346! 485,360! 492,366 505,370 517,366 530,355 540,332 547,312 550,304! 560,280 564,267! 580,259 597,240 612,202 617,180 625,157! 635,145 655,140!|627.9,306.4! 636.4,310.7 649.3,314.7 663.6,316.1 680.7,315.3 689.5,311! 692.3,302 692,295 690.7,288.2! 675,287.7 660.7,291.8 643.6,299.8!|737.4,302.9! 739.3,307.9 742.9,311.4 750.7,313.6 760.7,314.3 767,313.4! 767.8,300.7 767.8,290.7! 756.4,288.4 746.4,293.4!
stud|gold|4|face|O472.6,433.6,12.2,12.2,0
lash_l|lash|2|left_lash|589,304.3! 601,305.4 610.7,305 622,302 632,295 646.4,287 663.6,280.7 683.6,278.3 695,280 702,278.3! 700.7,283.3 695,287.6 689.3,287.9 673.6,287.6 660.7,291.9 643.6,300 627.9,306.4 616.4,307.9 600,306.6!
lash_r|lash|2|right_lash|736.9,302.9! 742,293.6 750.7,284.3 760.7,280.3 766.4,280 772,281.4 780,280.7! 776.4,287 769.3,291! 756.4,288.6 746.4,293.6!
brow_l|brow|3|left_brow|597.9,270.7! 610.7,255 629.3,237 646.4,224.3 663.6,216.4 682,211.4 693.6,210.3 700.7,210! 702.9,216.4 704.3,222 702,227.9! 683.6,229.3 663.6,233.3 643.6,241.4 622,252 607.9,262!
brow_r|brow|3|right_brow|740.3,210.7! 743.6,216.4! 746.4,212.9 752,212.9 760.7,217 764.3,226.4 765.4,237! 760.7,231.4 752,228.9 743.6,228.6! 740.7,220.7!
crease|crease|3|mouth|704,368! 698,378 688,390 674,400 658,406 644,409 636,414 633,423 637,436 645,450! 648,449! 643,438 639.6,426 642,417 652,413 668,408 682,401 694,390 701,378!
lips|lip|3|mouth|654,429.8! 655,424.5 659,422 668,421.2! 664,425 676,431 696,433 720,430 738,427.4 750,430 762.4,425.6! 759,436 756.4,442 756,452 748,458 736,459 720,455 700,446 678,434 662,426.8 657,428!
"""

P = load(S)

# --- cutting (cut.py)
SMOOTH = ("hair", "clothes")
CRUMBS = ("clothes",)
TIDY = ("hair",)
TUCK = ()
PAD = ()
CURLS = None
TRACED = ("eye_l", "iris_l", "glint_l", "eye_r", "iris_r", "glint_r")
FADE = {"clothes": 60, "hair": 25}
FINE = {
    "clothes": 1.4,
    "left_iris": 1.6,
    "right_iris": 1.6,
    "left_lash": 1.0,
    "right_lash": 1.0,
    "left_brow": 1.6,
    "right_brow": 1.6,
    "mouth_0": 1.2,
}
EDGE_FIXES = [
    ("face", ("neck", "clothes"), 4, (480, 405, 760, 550)),
    ("lash_l", ("face",), 18, (601, 305, 616, 308)),
]
GRAIN = (650, 470, 50)
NAMES = {"face": "face_base", "mouth": "mouth_0"}
REPAINT = {
    "left_eye": [(("iris_l",), 5), (("lash_l",), 4)],
    "right_eye": [(("iris_r",), 5), (("lash_r",), 3)],
    "face_base": [(("brow",), 5), (("lips", "crease"), 7), (("lash",), 6), (("iris",), 3)],
    "clothes": [(("drop",), 3), (("pendant",), 2)],
    "hair": [(("neck",), 4)],
    "hair_curl": [(("lash_r",), 4)],
    "hair_bun": [(("drop", "neck"), 5)],
}
FLAT = ("left_eye", "right_eye")

# --- new parts (parts.py); the lids are from lids.py
LIDS = {
    "left_lid": dict(
        canvas=(579, 246, 134, 116),
        line=[(591, 305), (607, 306), (622, 305), (638, 297), (653, 290), (669, 284), (684, 283), (700, 282)],
        opening=('face', 1),
        colour=(214, 130, 76),
        lash="left_lash",
        corners=(590, 703),
        skew=1.9,
        drop=41,
    ),
    "right_lid": dict(
        canvas=(726, 247, 65, 96),
        line=[(739, 300), (744, 293), (750, 288), (756, 285), (761, 284), (767, 285), (772, 286), (778, 283)],
        opening=('face', 2),
        colour=(211, 124, 70),
        lash="right_lash",
        corners=(737, 790),
        skew=0.85,
        drop=30,
    ),
}
MOUTH = None
SUPPLIED = {
    n: f"tools/art/papercraft/supplied/agnes/{n}.png"
    for n in ("mouth_1", "mouth_2", "mouth_3", "mouth_4")
}
# Her smile crease is redder in those four than in the portrait, so it changed colour as she spoke. This shifts
# only the crease's colour, to match the portrait (Michael, Dec 23: "All in, recoloured"). The files are untouched.
MATCH = {"mouth_": "crease"}

# --- the rig (pack.py)
RIG = dict(
    head_pivot=(555, 575),
    body=("clothes", "pendant"),
    pivots={
        "hair_bun": (318, 372),
        "hair_curl": (762, 200),
        "left_earring": (472.6, 440),
        "pendant": (340, 868),
    },
    bend={"hair_curl": 2},
    sway={"hair_bun": (1.2, 4.5), "left_earring": (4, 2.6), "pendant": (1.2, 3.4)},
    gaze={"left_iris": (-24, 1), "right_iris": (-8, 1)},
    lids_above={"left_lid": "left_iris", "right_lid": "right_iris"},
)
