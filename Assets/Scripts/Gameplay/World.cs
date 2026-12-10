using System.Collections.Generic;
using UnityEngine;

namespace KostSim
{
    /// Membangun kost 3D (rumah boneka tanpa dinding depan) dari data KostData.
    public class World : MonoBehaviour
    {
        public static World I { get; private set; }
        public const float Cell = 3f, Depth = 4f, FloorH = 2.4f;

        Material baseMat; readonly Dictionary<Color, Material> mats = new Dictionary<Color, Material>();
        Transform root, roof; KostData shown; string sig = ""; bool roofOn = true;
        public bool RoofOn { get => roofOn; set { roofOn = value; if (roof) roof.gameObject.SetActive(value); } }

        void Awake()
        {
            I = this;
            var t = GameObject.CreatePrimitive(PrimitiveType.Cube); baseMat = t.GetComponent<Renderer>().sharedMaterial; Destroy(t);
        }

        public Material MatOf(Color c) { if (!mats.TryGetValue(c, out var m)) { m = new Material(baseMat) { color = c }; mats[c] = m; } return m; }

        public GameObject Prim(PrimitiveType type, Transform p, Vector3 pos, Vector3 scale, Color c, Vector3? euler = null)
        {
            var g = GameObject.CreatePrimitive(type); var col = g.GetComponent<Collider>(); if (col) Destroy(col);
            g.transform.SetParent(p, false); g.transform.localPosition = pos; g.transform.localScale = scale;
            if (euler.HasValue) g.transform.localRotation = Quaternion.Euler(euler.Value);
            g.GetComponent<Renderer>().sharedMaterial = MatOf(c); return g;
        }

        TextMesh Text3D(Transform p, string s, Vector3 pos, float size, Color c)
        {
            var go = new GameObject("lbl"); go.transform.SetParent(p, false); go.transform.localPosition = pos;
            var tm = go.AddComponent<TextMesh>(); tm.font = Ui.Font; tm.text = s; tm.fontSize = 64; tm.characterSize = size; tm.anchor = TextAnchor.MiddleCenter; tm.color = c;
            go.GetComponent<MeshRenderer>().sharedMaterial = Ui.Font.material; return tm;
        }

        public void Show(KostData k) { shown = k; sig = ""; Refresh(); }
        public void Clear() { shown = null; sig = ""; if (root) Destroy(root.gameObject); }
        public void Refresh()
        {
            if (shown == null) return; var s = Sig(shown); if (s == sig) return; sig = s; Rebuild();
        }

        string Sig(KostData k)
        {
            var sb = new System.Text.StringBuilder();
            sb.Append(k.name).Append('|').Append(k.level).Append(k.landSize).Append(k.houseSize).Append('|').Append(k.items.Count).Append('|').Append(k.internetProvider).Append(k.internetInstalling);
            foreach (var r in k.rooms) sb.Append('|').Append(r.occupied ? r.tenantSeed : -1).Append(r.mood);
            return sb.ToString();
        }

        public Vector3 HouseCenter => new Vector3(0, 0, 2);
        public float LandHalf(KostData k) => (14 + k.landSize * 6) / 2f;

        void Rebuild()
        {
            if (root) Destroy(root.gameObject);
            root = new GameObject("KostRoot").transform; var k = shown;
            float G = 14 + k.landSize * 6;
            Color wall = new Color32(255, 246, 232, 255);
            var walls = new Color32[] { new Color32(255, 246, 232, 255), new Color32(255, 222, 234, 255), new Color32(220, 246, 236, 255), new Color32(222, 238, 255, 255), new Color32(238, 228, 255, 255) };
            var roofs = new Color32[] { new Color32(235, 90, 90, 255), new Color32(250, 120, 170, 255), new Color32(70, 190, 160, 255), new Color32(90, 150, 240, 255), new Color32(150, 110, 235, 255) };
            wall = walls[(k.level - 1) % walls.Length]; var roofC = roofs[(k.level - 1) % roofs.Length];

            // tanah & sekitar
            Prim(PrimitiveType.Cube, root, new Vector3(0, -.55f, 0), new Vector3(240, .5f, 240), new Color32(210, 222, 240, 255));
            Prim(PrimitiveType.Cube, root, new Vector3(0, -.25f, (16 - G) / 2f), new Vector3(G, .5f, G), new Color32(150, 222, 140, 255));
            Prim(PrimitiveType.Cube, root, new Vector3(0, .01f, -(G - 8) / 2f - .5f), new Vector3(2.2f, .03f, G - 7), new Color32(255, 236, 205, 255));
            float zf = -(G - 8), zb = 8; Color fc = Color.white;
            Prim(PrimitiveType.Cube, root, new Vector3(0, .25f, zb), new Vector3(G, .5f, .12f), fc);
            Prim(PrimitiveType.Cube, root, new Vector3(-G / 2f, .25f, (zf + zb) / 2f), new Vector3(.12f, .5f, G), fc);
            Prim(PrimitiveType.Cube, root, new Vector3(G / 2f, .25f, (zf + zb) / 2f), new Vector3(.12f, .5f, G), fc);
            Prim(PrimitiveType.Cube, root, new Vector3(-G / 4f - .8f, .25f, zf), new Vector3(G / 2f - 1.6f, .5f, .12f), fc);
            Prim(PrimitiveType.Cube, root, new Vector3(G / 4f + .8f, .25f, zf), new Vector3(G / 2f - 1.6f, .5f, .12f), fc);

            // rumah
            int cells = 1 + k.houseSize; int floors = Mathf.Clamp(Mathf.CeilToInt(k.rooms.Count / (float)cells), 1, 8); float W = cells * Cell;
            for (int f = 0; f < floors; f++)
            {
                float y = f * FloorH;
                Prim(PrimitiveType.Cube, root, new Vector3(0, y + .075f, 2), new Vector3(W, .15f, Depth), new Color32(214, 190, 170, 255));
                Prim(PrimitiveType.Cube, root, new Vector3(0, y + 1.3f, 3.925f), new Vector3(W, 2.3f, .15f), wall);
                Prim(PrimitiveType.Cube, root, new Vector3(-W / 2f + .075f, y + 1.3f, 2), new Vector3(.15f, 2.3f, Depth), wall);
                Prim(PrimitiveType.Cube, root, new Vector3(W / 2f - .075f, y + 1.3f, 2), new Vector3(.15f, 2.3f, Depth), wall);
                for (int c = 1; c < cells; c++) Prim(PrimitiveType.Cube, root, new Vector3(-W / 2f + c * Cell, y + 1.3f, 2), new Vector3(.1f, 2.3f, Depth), wall);
                for (int c = 0; c < cells; c++)
                {
                    int i = f * cells + c; float cx = -W / 2f + Cell / 2f + c * Cell; bool has = i < k.rooms.Count; var r = has ? k.rooms[i] : null;
                    Prim(PrimitiveType.Cube, root, new Vector3(cx, y + .17f, 2), new Vector3(Cell - .15f, .03f, Depth - .15f), has && r.occupied ? (Color)new Color32(255, 238, 190, 255) : new Color32(238, 226, 244, 255));
                    if (!has) continue;
                    Prim(PrimitiveType.Cube, root, new Vector3(cx, y + 1.5f, 3.82f), new Vector3(1.0f, .7f, .04f), new Color32(170, 220, 255, 255));  // jendela
                    var bed = Catalog.Build("bed_basic", root); bed.transform.localPosition = new Vector3(cx - .8f, y + .15f, 2.85f);
                    var desk = Catalog.Build("desk", root); desk.transform.localPosition = new Vector3(cx + .85f, y + .15f, 3.4f); desk.transform.localRotation = Quaternion.Euler(0, 180, 0);
                    Text3D(root, "Kamar " + r.id, new Vector3(cx, y + 2.05f, .02f), .045f, Pal.Ink);
                    if (r.occupied)
                    {
                        var ch = Character.Make(root, r.tenantSeed); ch.transform.rotation = Quaternion.Euler(0, 180, 0);
                        var tv = ch.AddComponent<TenantView>(); tv.home = new Vector3(cx + .2f, y + .17f, 1.4f); tv.mood = r.mood; ch.transform.position = tv.home;
                        ch.GetComponent<Face>().SetMood(r.mood);
                        Text3D(root, r.tenantName, new Vector3(cx + .2f, y + 2.0f, 1.4f), .035f, Pal.Pink);
                    }
                }
            }

            // atap
            roof = new GameObject("Roof").transform; roof.SetParent(root, false); roof.localPosition = new Vector3(0, floors * FloorH, 0);
            Prim(PrimitiveType.Cube, roof, new Vector3(0, .6f, .85f), new Vector3(W + .8f, .15f, 2.9f), roofC, new Vector3(-25, 0, 0));
            Prim(PrimitiveType.Cube, roof, new Vector3(0, .6f, 3.15f), new Vector3(W + .8f, .15f, 2.9f), roofC, new Vector3(25, 0, 0));
            Prim(PrimitiveType.Cube, roof, new Vector3(0, 1.05f, 2f), new Vector3(W + .9f, .12f, .25f), new Color32(255, 255, 255, 255));
            roof.gameObject.SetActive(roofOn);

            // papan nama kost & info wifi
            float sx = W / 2f + 1.8f;
            Prim(PrimitiveType.Cylinder, root, new Vector3(sx, .7f, -1.5f), new Vector3(.1f, .7f, .1f), new Color32(120, 85, 70, 255));
            Prim(PrimitiveType.Cube, root, new Vector3(sx, 1.7f, -1.5f), new Vector3(2.8f, .9f, .1f), Pal.PinkSoft);
            Text3D(root, k.name, new Vector3(sx, 1.78f, -1.58f), .06f, Pal.Ink);
            Text3D(root, TenantBrain.HasNet(k) ? "WiFi " + k.internetProvider + " " + k.internetMbps + " Mbps" : "Belum ada WiFi", new Vector3(sx, 1.45f, -1.58f), .035f, Pal.Pink);

            // dekorasi
            foreach (var it in k.items)
            {
                var o = Catalog.Build(it.itemId, root); o.transform.localPosition = new Vector3(it.x, it.y, it.z); o.transform.localRotation = Quaternion.Euler(0, it.rotY, 0);
            }

            // teknisi wifi
            if (k.internetInstalling)
            {
                var tech = Character.Make(root, 7, true); tech.GetComponent<Face>().SetMood(0);
                var v = tech.AddComponent<TenantView>(); v.walker = true; v.home = new Vector3(sx - 4f, 0, -2.5f);
                Text3D(tech.transform, "Memasang WiFi...", new Vector3(0, 2.3f, 0), .04f, Pal.Sky);
            }
        }

        public bool InsideHouse(Vector3 p, KostData k) { float W = (1 + k.houseSize) * Cell; return Mathf.Abs(p.x) < W / 2f && p.z > 0 && p.z < Depth; }
    }
}
