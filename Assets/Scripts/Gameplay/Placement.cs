using UnityEngine;

namespace KostSim
{
    /// Mode pasang dekorasi: ghost mengikuti kursor/jari, tombol Taruh/Putar/Batal ada di GameUI.
    public class Placement : MonoBehaviour
    {
        public static Placement I { get; private set; }
        public bool Active => ghost != null;
        string itemId; GameObject ghost; float rot; Vector3 pos; Camera cam;
        void Awake() { I = this; cam = Camera.main; }

        public void Begin(string id)
        {
            Cancel(); itemId = id; rot = 0; ghost = Catalog.Build(id, null); CityCamera.Block = true;
            GameUI.I.ShowPlaceBar(true); pos = Vector3.zero; Move(new Vector2(Screen.width / 2f, Screen.height / 2f));
        }

        public void Rotate() { rot = (rot + 45f) % 360f; }
        public void Cancel() { if (ghost) Destroy(ghost); ghost = null; CityCamera.Block = false; if (GameUI.I) GameUI.I.ShowPlaceBar(false); }

        public void Confirm()
        {
            if (!ghost) return; var g = GameState.I; var k = g.Profile.kost;
            if (!Services.TakeFromInventory(itemId)) { Cancel(); return; }
            k.items.Add(new PlacedItem { itemId = itemId, x = pos.x, y = pos.y, z = pos.z, rotY = rot });
            g.Save(); bool more = g.Profile.ownedItems.Contains(itemId); string id = itemId; Cancel();
            if (more) Begin(id);
        }

        void Move(Vector2 screen)
        {
            if (cam == null) cam = Camera.main; var plane = new Plane(Vector3.up, Vector3.zero); var ray = cam.ScreenPointToRay(screen);
            if (!plane.Raycast(ray, out float d)) return;
            var p = ray.GetPoint(d); var k = GameState.I.Profile.kost; float half = World.I.LandHalf(k) - .4f; float zmax = 7.6f, zmin = -(half * 2 - 8) + .4f;
            p.x = Mathf.Clamp(Mathf.Round(p.x * 2f) / 2f, -half, half); p.z = Mathf.Clamp(Mathf.Round(p.z * 2f) / 2f, zmin, zmax);
            p.y = World.I.InsideHouse(p, k) ? .17f : 0f; pos = p;
        }

        void Update()
        {
            if (!ghost) return;
            Vector2 sp = Input.touchCount > 0 ? Input.GetTouch(0).position : (Vector2)Input.mousePosition;
            if (!Ui.PointerOverUI() && (Input.touchCount > 0 || Input.mousePresent)) Move(sp);
            ghost.transform.position = pos + Vector3.up * (.05f + Mathf.Abs(Mathf.Sin(Time.time * 4f)) * .08f); ghost.transform.rotation = Quaternion.Euler(0, rot, 0);
            if (Input.GetKeyDown(KeyCode.R)) Rotate(); if (Input.GetKeyDown(KeyCode.Escape)) Cancel();
            if (Input.GetKeyDown(KeyCode.Return)) Confirm();
        }
    }
}
