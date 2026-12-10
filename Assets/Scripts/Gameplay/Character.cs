using UnityEngine;

namespace KostSim
{
    /// Karakter chibi anime dari primitif: mata besar, pipi merah muda, alis & mulut berubah sesuai mood.
    public class Face : MonoBehaviour
    {
        public Transform browL, browR, mouth, eyeL, eyeR, sweat, steam, blushL, blushR;
        Renderer mouthR, blushLR, blushRR;
        public void Init() { mouthR = mouth.GetComponent<Renderer>(); blushLR = blushL.GetComponent<Renderer>(); blushRR = blushR.GetComponent<Renderer>(); }

        /// 0 senang, 1 netral, 2 sedih, 3 marah, 4 kaget
        public void SetMood(int m)
        {
            float brow = 0f, ey = 1f; Vector3 ms = new Vector3(.1f, .025f, .02f); float my = 1.2f; bool sw = false, st = false; var mc = new Color32(190, 60, 80, 255);
            switch (m)
            {
                case 0: ms = new Vector3(.17f, .06f, .02f); my = 1.215f; mc = new Color32(235, 80, 100, 255); break;
                case 2: brow = 20f; ms = new Vector3(.09f, .03f, .02f); my = 1.185f; sw = true; break;
                case 3: brow = -26f; ey = .72f; ms = new Vector3(.15f, .03f, .02f); st = true; mc = new Color32(150, 40, 60, 255); break;
                case 4: ms = new Vector3(.07f, .1f, .02f); ey = 1.3f; my = 1.2f; break;
            }
            browL.localRotation = Quaternion.Euler(0, 0, brow); browR.localRotation = Quaternion.Euler(0, 0, -brow);
            float by = m == 4 ? 1.62f : 1.56f; browL.localPosition = new Vector3(-.13f, by, .29f); browR.localPosition = new Vector3(.13f, by, .29f);
            eyeL.localScale = new Vector3(.17f, .22f * ey, .1f); eyeR.localScale = new Vector3(.17f, .22f * ey, .1f);
            mouth.localScale = ms; mouth.localPosition = new Vector3(0, my, .335f); mouthR.sharedMaterial = World.I.MatOf(mc);
            sweat.gameObject.SetActive(sw); steam.gameObject.SetActive(st);
            var bc = m == 3 ? new Color32(255, 70, 90, 255) : new Color32(255, 150, 175, 255);
            blushLR.sharedMaterial = World.I.MatOf(bc); blushRR.sharedMaterial = World.I.MatOf(bc);
        }
    }

    public class TenantView : MonoBehaviour
    {
        public int mood; public Vector3 home; public bool walker; float t0;
        void Start() { t0 = Random.value * 10f; }
        void Update()
        {
            float t = Time.time + t0;
            if (walker)
            {
                float x = Mathf.PingPong(t * .8f, 3f) - 1.5f; transform.position = home + new Vector3(x, Mathf.Abs(Mathf.Sin(t * 6f)) * .08f, 0);
                transform.rotation = Quaternion.Euler(0, Mathf.Cos(t * .8f) > 0 ? 90 : -90, 0); return;
            }
            float bob = mood == 0 ? Mathf.Abs(Mathf.Sin(t * 4f)) * .12f : mood == 4 ? Mathf.Abs(Mathf.Sin(t * 10f)) * .1f : Mathf.Sin(t * 2f) * .025f;
            float shake = mood == 3 ? Mathf.Sin(t * 40f) * .03f : 0f;
            transform.position = home + new Vector3(shake, bob, 0);
        }
    }

    public static class Character
    {
        static readonly Color32[] Skin = { new Color32(255, 224, 200, 255), new Color32(250, 205, 175, 255), new Color32(235, 180, 145, 255), new Color32(200, 145, 110, 255) };
        static readonly Color32[] Hair = { new Color32(255, 140, 190, 255), new Color32(110, 150, 255, 255), new Color32(170, 120, 255, 255), new Color32(50, 40, 70, 255),
            new Color32(130, 85, 60, 255), new Color32(255, 220, 120, 255), new Color32(120, 225, 190, 255), new Color32(255, 110, 110, 255) };
        static readonly Color32[] Outfit = { new Color32(255, 120, 175, 255), new Color32(125, 195, 255, 255), new Color32(255, 208, 95, 255), new Color32(120, 220, 190, 255),
            new Color32(185, 150, 255, 255), new Color32(255, 160, 100, 255), new Color32(240, 240, 250, 255), new Color32(90, 90, 140, 255) };

        public static GameObject Make(Transform parent, int seed, bool technician = false)
        {
            var w = World.I; var rng = new System.Random(seed);
            Color skin = Skin[rng.Next(Skin.Length)], hair = Hair[rng.Next(Hair.Length)], outfit = technician ? new Color32(255, 150, 40, 255) : Outfit[rng.Next(Outfit.Length)];
            var root = new GameObject(technician ? "Teknisi" : "Tenant"); root.transform.SetParent(parent, false); var t = root.transform;
            w.Prim(PrimitiveType.Capsule, t, new Vector3(0, .6f, 0), new Vector3(.55f, .5f, .42f), outfit);            // badan
            w.Prim(PrimitiveType.Sphere, t, new Vector3(-.14f, .12f, 0), new Vector3(.2f, .2f, .3f), new Color32(70, 55, 95, 255)); // sepatu
            w.Prim(PrimitiveType.Sphere, t, new Vector3(.14f, .12f, 0), new Vector3(.2f, .2f, .3f), new Color32(70, 55, 95, 255));
            w.Prim(PrimitiveType.Sphere, t, new Vector3(-.33f, .62f, 0), Vector3.one * .16f, skin);                    // tangan
            w.Prim(PrimitiveType.Sphere, t, new Vector3(.33f, .62f, 0), Vector3.one * .16f, skin);
            w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.35f, 0), Vector3.one * .75f, skin);                        // kepala
            w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.45f, -.06f), new Vector3(.82f, .72f, .82f), hair);        // rambut
            w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.62f, .2f), new Vector3(.8f, .28f, .35f), hair);           // poni
            if (rng.Next(2) == 0) { w.Prim(PrimitiveType.Sphere, t, new Vector3(-.42f, 1.2f, -.05f), Vector3.one * .22f, hair); w.Prim(PrimitiveType.Sphere, t, new Vector3(.42f, 1.2f, -.05f), Vector3.one * .22f, hair); }
            if (technician) { w.Prim(PrimitiveType.Sphere, t, new Vector3(0, 1.75f, 0), new Vector3(.82f, .4f, .82f), new Color32(255, 220, 60, 255)); }

            var f = root.AddComponent<Face>(); var ink = new Color32(50, 35, 75, 255);
            float[] xs = { -.13f, .13f };
            f.eyeL = w.Prim(PrimitiveType.Sphere, t, new Vector3(xs[0], 1.38f, .31f), new Vector3(.17f, .22f, .1f), Color.white).transform;
            f.eyeR = w.Prim(PrimitiveType.Sphere, t, new Vector3(xs[1], 1.38f, .31f), new Vector3(.17f, .22f, .1f), Color.white).transform;
            foreach (var x in xs)
            {
                w.Prim(PrimitiveType.Sphere, t, new Vector3(x, 1.37f, .355f), new Vector3(.11f, .16f, .05f), ink);
                w.Prim(PrimitiveType.Sphere, t, new Vector3(x + .02f, 1.42f, .385f), Vector3.one * .035f, Color.white);
            }
            f.browL = w.Prim(PrimitiveType.Cube, t, new Vector3(-.13f, 1.56f, .29f), new Vector3(.13f, .025f, .02f), ink).transform;
            f.browR = w.Prim(PrimitiveType.Cube, t, new Vector3(.13f, 1.56f, .29f), new Vector3(.13f, .025f, .02f), ink).transform;
            f.mouth = w.Prim(PrimitiveType.Cube, t, new Vector3(0, 1.2f, .335f), new Vector3(.1f, .025f, .02f), new Color32(190, 60, 80, 255)).transform;
            f.blushL = w.Prim(PrimitiveType.Sphere, t, new Vector3(-.2f, 1.27f, .3f), new Vector3(.1f, .06f, .03f), new Color32(255, 150, 175, 255)).transform;
            f.blushR = w.Prim(PrimitiveType.Sphere, t, new Vector3(.2f, 1.27f, .3f), new Vector3(.1f, .06f, .03f), new Color32(255, 150, 175, 255)).transform;
            f.sweat = w.Prim(PrimitiveType.Sphere, t, new Vector3(.3f, 1.5f, .22f), new Vector3(.08f, .13f, .06f), new Color32(120, 200, 255, 255)).transform;
            f.steam = w.Prim(PrimitiveType.Sphere, t, new Vector3(-.32f, 1.72f, .1f), Vector3.one * .15f, new Color32(255, 235, 235, 255)).transform;
            f.Init(); f.SetMood(1);
            return root;
        }
    }
}
