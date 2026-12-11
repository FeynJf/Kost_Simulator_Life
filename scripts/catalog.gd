extends RefCounted
## Data statis: barang dekorasi dan paket internet.

const ITEMS := [
	{"id": "bed_basic", "label": "Kasur", "price": 300000, "out": false},
	{"id": "bed_king", "label": "Kasur Besar", "price": 750000, "out": false},
	{"id": "desk", "label": "Meja Belajar", "price": 250000, "out": false},
	{"id": "wardrobe", "label": "Lemari", "price": 400000, "out": false},
	{"id": "sofa", "label": "Sofa", "price": 600000, "out": false},
	{"id": "tv", "label": "TV", "price": 900000, "out": false},
	{"id": "fridge", "label": "Kulkas", "price": 1200000, "out": false},
	{"id": "rug", "label": "Karpet Pink", "price": 120000, "out": false},
	{"id": "plant_in", "label": "Tanaman Hias", "price": 75000, "out": false},
	{"id": "lamp_neon", "label": "Lampu Neon", "price": 150000, "out": false},
	{"id": "bench", "label": "Bangku Taman", "price": 200000, "out": true},
	{"id": "fence_wood", "label": "Pagar Kayu", "price": 120000, "out": true},
	{"id": "tree_sakura", "label": "Pohon Sakura", "price": 500000, "out": true},
	{"id": "flower_bed", "label": "Bedeng Bunga", "price": 90000, "out": true},
	{"id": "lamp_post", "label": "Lampu Taman", "price": 220000, "out": true},
	{"id": "mailbox", "label": "Kotak Pos", "price": 80000, "out": true},
	{"id": "parasol", "label": "Payung Taman", "price": 350000, "out": true},
	{"id": "fountain", "label": "Air Mancur", "price": 2500000, "out": true},
]

static func find(id: String) -> Dictionary:
	for it in ITEMS:
		if it.id == id:
			return it
	return {}

const SPEEDS := [50, 100, 200, 500]
# Urutan murah -> mahal: XL One & Indihome, NetKing & SuperNetwork, Starlite
const PROVIDERS := [
	{"name": "XL One", "price": [150000, 250000, 400000, 800000], "install": 100000},
	{"name": "Indihome", "price": [160000, 270000, 420000, 850000], "install": 100000},
	{"name": "NetKing", "price": [220000, 350000, 550000, 1100000], "install": 150000},
	{"name": "SuperNetwork", "price": [240000, 380000, 600000, 1200000], "install": 150000},
	{"name": "Starlite", "price": [400000, 650000, 1000000, 1900000], "install": 500000},
]

static func plans() -> Array:
	var out := []
	for p in PROVIDERS:
		for i in SPEEDS.size():
			out.append({"provider": p.name, "mbps": SPEEDS[i], "monthly": p.price[i], "install": p.install})
	return out

const UPGRADE_COST := [1000000, 3000000, 8000000, 20000000, 50000000, 120000000]
