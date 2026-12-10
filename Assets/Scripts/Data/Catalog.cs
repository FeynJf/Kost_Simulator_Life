using System.Collections.Generic;
using UnityEngine;

namespace KostSim
{
    public class CatItem
    {
        public string id, label; public long price; public bool outdoor;
        public CatItem(string i, string l, long p, bool o) { id = i; label = l; price = p; outdoor = o; }
    }

    public static class Catalog
    {
        public static readonly List<CatItem> All = new List<CatItem>
        {
            new CatItem("bed_basic","Kasur",300000,false), new CatItem("bed_king","Kasur Besar",750000,false),
            new CatItem("desk","Meja Belajar",250000,false), new CatItem("wardrobe","Lemari",400000,false),
            new CatItem("sofa","Sofa",600000,false), new CatItem("tv","TV",900000,false),
            new CatItem("fridge","Kulkas",1200000,false), new CatItem("rug","Karpet Pink",120000,false),
            new CatItem("plant_in","Tanaman Hias",75000,false), new CatItem("lamp_neon","Lampu Neon",150000,false),
            new CatItem("bench","Bangku Taman",200000,true), new CatItem("fence_wood","Pagar Kayu",120000,true),
            new CatItem("tree_sakura","Pohon Sakura",500000,true), new CatItem("flower_bed","Bedeng Bunga",90000,true),
            new CatItem("lamp_post","Lampu Taman",220000,true), new CatItem("mailbox","Kotak Pos",80000,true),
            new CatItem("parasol","Payung Taman",350000,true), new CatItem("fountain","Air Mancur",2500000,true),
        };
        public static CatItem Find(string id) => All.Find(x => x.id == id);

        static Color C(int r, int g, int b) => new Color32((byte)r, (byte)g, (byte)b, 255);

        public static GameObject Build(string id, Transform parent)
        {
            var g = new GameObject(id); g.transform.SetParent(parent, false); var t = g.transform; var w = World.I;
            var wood = C(190, 140, 95); var dark = C(80, 60, 100); var white = Color.white; var green = C(110, 200, 120); var pot = C(200, 110, 90);
            switch (id)
            {
                case "bed_basic": case "bed_king":
                    float bw = id == "bed_king" ? 1.6f : 1.0f; var bc = id == "bed_king" ? Pal.Lilac : Pal.Sky;
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .3f, 0), new Vector3(bw, .3f, 1.9f), bc);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .5f, -.7f), new Vector3(bw * .7f, .12f, .35f), white);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .5f, .3f), new Vector3(bw, .12f, 1.2f), Pal.Pink); break;
                case "desk":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .7f, 0), new Vector3(1.2f, .08f, .6f), wood);
                    foreach (var p in new[] { new Vector2(-.55f, -.25f), new Vector2(.55f, -.25f), new Vector2(-.55f, .25f), new Vector2(.55f, .25f) })
                        w.Prim(PrimitiveType.Cube, t, new Vector3(p.x, .35f, p.y), new Vector3(.07f, .7f, .07f), wood);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .35f, -.7f), new Vector3(.45f, .08f, .45f), Pal.Mint);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .55f, -.9f), new Vector3(.45f, .5f, .06f), Pal.Mint); break;
                case "wardrobe":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .9f, 0), new Vector3(.9f, 1.8f, .5f), wood);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .9f, -.26f), new Vector3(.02f, 1.7f, .02f), dark); break;
                case "sofa":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .25f, 0), new Vector3(1.8f, .4f, .8f), Pal.Mint);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .7f, .3f), new Vector3(1.8f, .5f, .2f), Pal.Mint);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(-.95f, .45f, 0), new Vector3(.15f, .5f, .8f), C(90, 190, 165));
                    w.Prim(PrimitiveType.Cube, t, new Vector3(.95f, .45f, 0), new Vector3(.15f, .5f, .8f), C(90, 190, 165)); break;
                case "tv":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .2f, 0), new Vector3(1.2f, .4f, .4f), wood);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .85f, 0), new Vector3(1.1f, .65f, .06f), dark);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .85f, -.04f), new Vector3(1.0f, .55f, .02f), C(130, 210, 255)); break;
                case "fridge":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .75f, 0), new Vector3(.7f, 1.5f, .7f), C(225, 240, 250));
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, 1.0f, -.36f), new Vector3(.68f, .02f, .02f), dark); break;
                case "rug":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .02f, 0), new Vector3(1.6f, .02f, 1.6f), Pal.PinkSoft); break;
                case "plant_in":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .15f, 0), new Vector3(.3f, .15f, .3f), pot);
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, .6f, 0), new Vector3(.55f, .5f, .55f), green); break;
                case "lamp_neon":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .7f, 0), new Vector3(.06f, .7f, .06f), dark);
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.5f, 0), new Vector3(.3f, .3f, .3f), C(255, 245, 150)); break;
                case "bench":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .45f, 0), new Vector3(1.4f, .1f, .5f), wood);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .8f, .22f), new Vector3(1.4f, .4f, .08f), wood);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(-.6f, .22f, 0), new Vector3(.08f, .45f, .4f), dark);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(.6f, .22f, 0), new Vector3(.08f, .45f, .4f), dark); break;
                case "fence_wood":
                    for (int i = -2; i <= 2; i++) w.Prim(PrimitiveType.Cube, t, new Vector3(i * .5f, .4f, 0), new Vector3(.12f, .8f, .1f), white);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .3f, 0), new Vector3(2.2f, .08f, .06f), Pal.PinkSoft);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .6f, 0), new Vector3(2.2f, .08f, .06f), Pal.PinkSoft); break;
                case "tree_sakura":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .9f, 0), new Vector3(.28f, .9f, .28f), C(120, 85, 70));
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 2.3f, 0), new Vector3(1.9f, 1.5f, 1.9f), C(255, 175, 205));
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(.6f, 2.0f, .3f), new Vector3(1.2f, 1.0f, 1.2f), C(255, 195, 215));
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(-.6f, 2.1f, -.3f), new Vector3(1.2f, 1.0f, 1.2f), C(255, 160, 195)); break;
                case "flower_bed":
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, .12f, 0), new Vector3(1.4f, .24f, .6f), C(150, 105, 80));
                    var fc = new[] { Pal.Pink, Pal.Sun, Pal.Lilac, Color.white };
                    for (int i = 0; i < 6; i++) w.Prim(PrimitiveType.Sphere, t, new Vector3(-.55f + i * .22f, .3f, (i % 2 == 0 ? .1f : -.1f)), Vector3.one * .2f, fc[i % 4]); break;
                case "lamp_post":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, 1.4f, 0), new Vector3(.08f, 1.4f, .08f), dark);
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 2.9f, 0), Vector3.one * .4f, C(255, 240, 150)); break;
                case "mailbox":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .5f, 0), new Vector3(.07f, .5f, .07f), dark);
                    w.Prim(PrimitiveType.Cube, t, new Vector3(0, 1.1f, 0), new Vector3(.5f, .35f, .35f), Pal.Red); break;
                case "parasol":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, 1.1f, 0), new Vector3(.05f, 1.1f, .05f), white);
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 2.2f, 0), new Vector3(2.3f, .55f, 2.3f), Pal.Sun);
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(.9f, .35f, 0), new Vector3(.5f, .35f, .5f), wood); break;
                case "fountain":
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .15f, 0), new Vector3(2.2f, .15f, 2.2f), C(215, 215, 230));
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .32f, 0), new Vector3(1.9f, .05f, 1.9f), Pal.Sky);
                    w.Prim(PrimitiveType.Cylinder, t, new Vector3(0, .7f, 0), new Vector3(.25f, .5f, .25f), C(215, 215, 230));
                    w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.3f, 0), new Vector3(.6f, .35f, .6f), Pal.Sky); break;
                default: w.Prim(PrimitiveType.Cube, t, new Vector3(0, .25f, 0), Vector3.one * .5f, Pal.Grey); break;
            }
            return g;
        }
    }
}
