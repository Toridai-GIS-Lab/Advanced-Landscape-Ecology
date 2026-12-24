# 講義資料の図（clip.png, merge.png, resampling.png）を作るスクリプト（講師用）
# 入力の GeoJSON は、data/work の FlatGeobuf を gdal vector convert / filter / clip で書き出したもの（/tmp/fig/ に置く）
# 実行：python3 tools/make_figs.py（matplotlib と Noto Sans CJK JP フォントが必要）
import json, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.collections import PolyCollection
from matplotlib.patches import Rectangle, FancyArrowPatch
plt.rcParams["font.family"] = "Noto Sans CJK JP"
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "assets", "fig") + "/"
COL = {"0100":"#f2d65e","0200":"#d9c48a","0500":"#2f7d32","0600":"#b5b58a","0700":"#d9473b",
       "0901":"#888888","0902":"#555555","1000":"#c49bc9","1100":"#3d7fd6","1500":"#1f3d80","1600":"#9fd99a"}

def polys(fc, key=None):
    P, C = [], []
    for f in fc["features"]:
        g = f["geometry"]; cs = g["coordinates"] if g["type"]=="MultiPolygon" else [g["coordinates"]]
        for poly in cs:
            P.append(poly[0]); C.append(COL.get(f["properties"].get("lu_code",""),"#ccc") if key else "none")
    return P, C

def draw(ax, fc, lw=0, ec="none", fill=True):
    P, C = polys(fc, key=fill)
    ax.add_collection(PolyCollection(P, facecolors=C if fill else "none", edgecolors=ec, linewidths=lw))

ld = lambda n: json.load(open(f"/tmp/fig/{n}.geojson"))

# ---- clip ----
lu, kurayoshi, lukurayoshi = ld("lu"), ld("kurayoshi"), ld("lu_kurayoshi")
fig, axs = plt.subplots(1, 2, figsize=(10, 5.0))
draw(axs[0], lu); draw(axs[0], kurayoshi, lw=2, ec="red", fill=False)
axs[0].set_title("切り抜く前：県全体の土地利用（赤枠＝倉吉市）", fontsize=11)
draw(axs[1], lukurayoshi); draw(axs[1], kurayoshi, lw=1.5, ec="red", fill=False)
axs[1].set_title("切り抜いた後：倉吉市の範囲だけ", fontsize=11)
for ax in axs: ax.autoscale(); ax.set_aspect("equal"); ax.axis("off")
fig.text(0.5, 0.5, "→", fontsize=40, ha="center", va="center", color="#555")
from matplotlib.patches import Patch
NAMES={"0100":"田","0200":"その他農用地","0500":"森林","0600":"荒地","0700":"建物用地","0901":"道路","0902":"鉄道","1000":"その他の用地","1100":"河川地及び湖沼","1600":"ゴルフ場"}
fig.legend(handles=[Patch(color=COL[k],label=v) for k,v in NAMES.items()], loc="lower center", ncol=10, fontsize=8, frameon=False)
fig.tight_layout(rect=(0,0.06,1,0.95)); fig.savefig(OUT+"clip.png", dpi=110); plt.close(fig)

# ---- merge ----
fig, axs = plt.subplots(1, 2, figsize=(10, 4.2), gridspec_kw={"width_ratios":[1,1.2]})
ax = axs[0]; ax.set_title("ラスタ：3枚のタイル → 1枚のモザイク", fontsize=11)
cols = ["#bcbddc","#9ecae1","#a1d99b"]; names = ["N35E132","N35E133","N35E134"]
for i,(c,n) in enumerate(zip(cols,names)):
    ax.add_patch(Rectangle((i*0.62, 0.5), 0.56, 0.56, fc=c, ec="k")); ax.text(i*0.62+0.28, 0.78, n, ha="center", va="center", fontsize=7)
ax.annotate("", xy=(2.25,0.78), xytext=(1.9,0.78), arrowprops=dict(arrowstyle="-|>", lw=2, color="#555"))
for i,c in enumerate(cols):
    ax.add_patch(Rectangle((2.4+i*0.56, 0.5), 0.56, 0.56, fc=c, ec="none"))
ax.add_patch(Rectangle((2.4, 0.5), 1.68, 0.56, fc="none", ec="k", lw=1.5)); ax.text(3.24, 0.3, "dem_mosaic", ha="center", fontsize=9)
ax.set_xlim(-0.1, 4.2); ax.set_ylim(-0.3, 1.8); ax.set_aspect("equal"); ax.axis("off")
ax = axs[1]; ax.set_title("ベクタ：米子市 ＋ 倉吉市 → 1つのファイル", fontsize=11)
k, s = ld("lu_米子市"), ld("lu_倉吉市")
P1,_ = polys(k); P2,_ = polys(s)
ax.add_collection(PolyCollection(P1, facecolors="#fdae6b", edgecolors="none"))
ax.add_collection(PolyCollection(P2, facecolors="#6baed6", edgecolors="none"))
ax.autoscale(); ax.set_aspect("equal"); ax.axis("off")
fig.text(0.50, 0.20, "■ lu_yonago.fgb（米子市）", color="#e6862f", fontsize=9)
fig.text(0.50, 0.15, "■ lu_kurayoshi.fgb（倉吉市）", color="#3a83c2", fontsize=9)
fig.text(0.50, 0.10, "→ lu_2cities.fgb にまとめる", fontsize=9)
fig.tight_layout(); fig.savefig(OUT+"merge.png", dpi=110); plt.close(fig)

# ---- resampling ----
import numpy as np
vals = np.array([[120,130,150],[110,140,170],[100,135,160]])
cats = np.array([["田","田","森林"],["田","森林","森林"],["建物","田","森林"]])
catcol = {"田":"#f2d65e","森林":"#2f7d32","建物":"#d9473b"}
px, py = 1.3, 1.65   # 新しいマス目の中心（元のマス目の座標系で）
fig, axs = plt.subplots(1, 2, figsize=(10, 4.8))
for ax, mode in zip(axs, ["nearest","bilinear"]):
    for r in range(3):
        for c in range(3):
            y = 2-r
            ax.add_patch(Rectangle((c, y), 1, 1, fc="#f7f7f7", ec="#999"))
            ax.text(c+0.5, y+0.5, f"{vals[r,c]} m", ha="center", va="center", fontsize=11)
            ax.plot(c+0.5, y+0.5, ".", color="#999")
    ax.plot(px, py, "o", color="red", ms=10, zorder=5); ax.text(px+0.05, py+0.12, "新しいマス目の中心", color="red", fontsize=9)
    if mode=="nearest":
        ax.add_patch(Rectangle((1, 1), 1, 1, fc="none", ec="red", lw=3))
        ax.set_title("nearest（最近隣法）\n一番近いマス目の値をそのまま使う → 140 m", fontsize=11)
    else:
        for (cx, cy) in [(0.5,1.5),(1.5,1.5),(0.5,2.5),(1.5,2.5)]:
            ax.plot([px,cx],[py,cy],"-",color="blue",lw=1.5)
            ax.add_patch(Rectangle((cx-0.5, cy-0.5), 1, 1, fc="none", ec="blue", lw=2.5))
        # bilinear value
        fx, fy = px-0.5, py-1.5
        v = (110*(1-fx)*(1-fy) + 140*fx*(1-fy) + 120*(1-fx)*fy + 130*fx*fy)
        ax.set_title(f"bilinear（共一次内挿法）\nまわり4つの値を、近さに応じて平均 → {v:.0f} m", fontsize=11)
    ax.set_xlim(-0.1, 3.1); ax.set_ylim(-0.1, 3.1); ax.set_aspect("equal"); ax.axis("off")
fig.tight_layout(); fig.savefig(OUT+"resampling.png", dpi=110); plt.close(fig)
print("ok")
