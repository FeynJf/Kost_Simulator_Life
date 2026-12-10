using System;
using UnityEngine;
using UnityEngine.UI;

namespace KostSim
{
    /// Handphone bergaya anime: Home, App Store, Shop, Internet, Toktok, Kost Apply.
    public class PhoneUI
    {
        readonly GameUI ui; readonly RectTransform root;
        RectTransform hdr, body; Text timeT, wifiT; string app = "home", tab = "in", sig = ""; bool open;
        GameState G => GameState.I;
        public bool IsOpen => open;

        static readonly string[] MoodName = { "Senang", "Netral", "Sedih", "Marah", "Kaget" };
        static readonly Color[] MoodCol = { Pal.Mint, Pal.Grey, Pal.Sky, Pal.Red, Pal.Sun };

        public PhoneUI(GameUI ui, RectTransform root) { this.ui = ui; this.root = root; }
        public void Toggle() { if (open) Close(); else Open(); }
        public void Open() { open = true; app = "home"; Build(); }
        public void Close() { open = false; Ui.Clear(root); }

        void Build()
        {
            Ui.Clear(root);
            var dim = Ui.Box(root, new Color(0, 0, 0, .4f), false); Ui.Stretch(dim.rectTransform); var db = dim.gameObject.AddComponent<Button>(); db.targetGraphic = dim; db.onClick.AddListener(Close);
            var frame = Ui.Box(root, Pal.Ink); Ui.Place(frame.rectTransform, new Vector2(.5f, .5f), Vector2.zero, new Vector2(560, 990)); frame.rectTransform.pivot = new Vector2(.5f, .5f);
            var screen = Ui.Box(frame.transform, Pal.Bg); Ui.Stretch(screen.rectTransform, 16, 16, 16, 16);
            var sb = Ui.Node(screen.transform, "status"); sb.anchorMin = new Vector2(0, 1); sb.anchorMax = new Vector2(1, 1); sb.pivot = new Vector2(.5f, 1); sb.sizeDelta = new Vector2(0, 56); sb.anchoredPosition = Vector2.zero;
            timeT = Ui.Label(sb, "", 26, Pal.Ink, TextAnchor.MiddleLeft); Ui.Stretch(timeT.rectTransform, 24, 0, 0, 0);
            wifiT = Ui.Label(sb, "", 24, Pal.Pink, TextAnchor.MiddleRight); Ui.Stretch(wifiT.rectTransform, 0, 0, 24, 0);
            hdr = Ui.Node(screen.transform, "hdr"); hdr.anchorMin = new Vector2(0, 1); hdr.anchorMax = new Vector2(1, 1); hdr.pivot = new Vector2(.5f, 1); hdr.sizeDelta = new Vector2(0, 100); hdr.anchoredPosition = new Vector2(0, -56);
            body = Ui.Node(screen.transform, "body"); Ui.Stretch(body, 0, 0, 0, 156);
            Render();
        }

        public void Tick()
        {
            if (timeT == null) return; Status();
            var k = G.Profile.kost; string s = k.internetInstalling + (k.internetProvider ?? "") + k.internetMbps;
            if (app == "internet" && s != sig) { sig = s; Render(); }
        }

        void Status()
        {
            var k = G.Profile.kost; timeT.text = "Hari " + G.Profile.day + "  " + G.Hour.ToString("00") + ":00";
            wifiT.text = k.internetInstalling ? "WiFi: memasang..." : TenantBrain.HasNet(k) ? "WiFi " + k.internetMbps + " Mbps" : "Tanpa WiFi";
        }

        void Go(string a, string t = null) { app = a; if (t != null) tab = t; Render(); }

        void Header(string title)
        {
            Ui.Clear(hdr);
            var b = Ui.Btn(hdr, app == "home" ? "Tutup" : "<", Pal.PinkSoft, () => { if (app == "home") Close(); else Go("home"); }, 28);
            var br = b.GetComponent<RectTransform>(); Ui.Place(br, new Vector2(0, .5f), new Vector2(16, 0), new Vector2(app == "home" ? 120 : 80, 64)); br.pivot = new Vector2(0, .5f);
            var t = Ui.Label(hdr, title, 40, Pal.Pink, TextAnchor.MiddleCenter); Ui.Stretch(t.rectTransform, 140, 0, 140, 0);
        }

        void Render()
        {
            Ui.Clear(body); Status(); var k = G.Profile.kost;
            switch (app)
            {
                case "store": Header("App Store"); RenderStore(); break;
                case "shop": Header("Shop"); RenderShop(); break;
                case "internet": Header("Internet"); sig = k.internetInstalling + (k.internetProvider ?? "") + k.internetMbps; RenderInternet(); break;
                case "toktok": Header("Toktok"); RenderToktok(); break;
                case "apply": Header("Kost Apply"); RenderApply(); break;
                default: Header("Handphone"); RenderHome(); break;
            }
        }

        // ---------- helpers ----------
        RectTransform List() { var l = Ui.Scroll(body); return l; }
        Text Note(Transform p, string s, int size = 28, Color? c = null) { var t = Ui.Label(p, s, size, c ?? Pal.Ink, TextAnchor.UpperLeft, FontStyle.Normal); return t; }
        RectTransform Card(Transform p, float h) { var b = Ui.Box(p, Color.white); Ui.Size(b.gameObject, -1, h); Ui.HStack(b.rectTransform, 14, 10); return b.rectTransform; }
        Text Flex(Transform p, string s, int size = 26) { var t = Ui.Label(p, s, size, Pal.Ink, TextAnchor.MiddleLeft); Ui.Size(t.gameObject, -1, -1).flexibleWidth = 1; return t; }
        Button Act(Transform p, string s, Color c, Action a, float w = 150) { var b = Ui.Btn(p, s, c, a, 26, c != Pal.Pink && c != Pal.Red); var le = Ui.Size(b.gameObject, w, -1); le.flexibleWidth = 0; return b; }
        void Tabs(Transform list, string[] ids, string[] names)
        {
            var row = Ui.Row(list, 70, 8);
            for (int i = 0; i < ids.Length; i++) { string id = ids[i]; Ui.Btn(row, names[i], tab == id ? Pal.Pink : Pal.PinkSoft, () => Go(app, id), 24, tab != id); }
        }

        // ---------- Home ----------
        void RenderHome()
        {
            var grid = Ui.Node(body, "grid"); Ui.Stretch(grid, 24, 0, 24, 20); var gl = grid.gameObject.AddComponent<GridLayoutGroup>();
            gl.cellSize = new Vector2(152, 200); gl.spacing = new Vector2(22, 22); gl.childAlignment = TextAnchor.UpperCenter; gl.constraint = GridLayoutGroup.Constraint.FixedColumnCount; gl.constraintCount = 3;
            var apps = G.Profile.installedApps;
            Icon(grid, "store", "App Store", "A", Pal.Sky, false);
            if (apps.Contains("Shop")) Icon(grid, "shop", "Shop", "S", Pal.Sun, false);
            if (apps.Contains("Internet")) Icon(grid, "internet", "Internet", "Wi", Pal.Mint, false);
            if (apps.Contains("Toktok")) Icon(grid, "toktok", "Toktok", "T", Pal.Ink, true);
            Icon(grid, "apply", "Kost Apply", "K", Pal.Pink, true);
        }
        void Icon(Transform grid, string id, string name, string glyph, Color c, bool white)
        {
            var cell = Ui.Node(grid, "cell"); Ui.VStack(cell, 0, 6);
            var b = Ui.Btn(cell, glyph, c, () => Go(id, id == "shop" ? "in" : "info"), 64, !white); Ui.Size(b.gameObject, -1, 152);
            var l = Ui.Label(cell, name, 24, Pal.Ink, TextAnchor.UpperCenter); Ui.Size(l.gameObject, -1, 36);
        }

        // ---------- App Store ----------
        void RenderStore()
        {
            var list = List(); string[] desc = { "Beli bahan dekorasi kost", "Pasang WiFi di kost", "Promosikan kostmu" };
            for (int i = 0; i < Services.StoreApps.Length; i++)
            {
                string a = Services.StoreApps[i]; bool inst = G.Profile.installedApps.Contains(a); var row = Card(list, 120);
                Flex(row, a + "\n" + desc[i], 26);
                Act(row, inst ? "Terpasang" : "Pasang", inst ? Pal.Grey : Pal.Mint, () => { if (inst) return; G.Profile.installedApps.Add(a); G.Save(); ui.Toast(a + " terpasang di HP"); Render(); });
            }
        }

        // ---------- Shop ----------
        void RenderShop()
        {
            var list = List(); Note(list, "Saldo: " + Ui.Rp(G.Profile.money), 30, Pal.Pink);
            Tabs(list, new[] { "in", "out", "inv" }, new[] { "Dalam", "Luar", "Punya" });
            if (tab == "inv")
            {
                var counts = new System.Collections.Generic.Dictionary<string, int>();
                foreach (var id in G.Profile.ownedItems) counts[id] = counts.ContainsKey(id) ? counts[id] + 1 : 1;
                if (counts.Count == 0) Note(list, "Belum punya barang. Beli dulu di tab Dalam / Luar.");
                foreach (var kv in counts) { string id = kv.Key; var it = Catalog.Find(id); var row = Card(list, 100); Flex(row, it.label + "  x" + kv.Value); Act(row, "Pasang", Pal.Sky, () => ui.BeginPlace(id)); }
                return;
            }
            foreach (var it in Catalog.All)
            {
                if (it.outdoor != (tab == "out")) continue; var c = it; var row = Card(list, 100);
                Flex(row, c.label + "\n" + Ui.Rp(c.price), 26);
                bool can = G.Profile.money >= c.price;
                Act(row, "Beli", can ? Pal.Mint : Pal.Grey, () => { var e = Services.Buy(c.id); ui.Toast(e ?? c.label + " dibeli! Pasang lewat tab Punya"); Render(); });
            }
        }

        // ---------- Internet ----------
        void RenderInternet()
        {
            var list = List(); var k = G.Profile.kost; var plans = InternetCatalog.All();
            if (k.internetInstalling)
            {
                Note(list, "Teknisi " + k.pendingProvider + " sedang memasang WiFi " + k.pendingMbps + " Mbps di kostmu...", 30, Pal.Pink);
                Note(list, "Lihat teknisi yang datang di halaman kost. Sisa waktu: " + Mathf.CeilToInt(k.installLeft) + " detik (tutup dan buka lagi HP untuk memperbarui).");
                return;
            }
            if (!TenantBrain.HasNet(k))
            {
                Note(list, "Kost kamu belum punya WiFi. Pilih provider dan kecepatan:", 28); string last = "";
                foreach (var p in plans)
                {
                    if (p.provider != last) { last = p.provider; var h = Ui.Label(list, p.provider, 34, Pal.Pink, TextAnchor.MiddleLeft); Ui.Size(h.gameObject, -1, 54); }
                    var pl = p; var row = Card(list, 100);
                    Flex(row, pl.mbps + " Mbps\n" + Ui.Rp(pl.pricePerMonth) + "/bln + pasang " + Ui.Rp(pl.installFee), 22);
                    Act(row, "Daftar", Pal.Mint, () => { var e = Services.Subscribe(pl); ui.Toast(e ?? "Teknisi " + pl.provider + " dalam perjalanan!"); Render(); }, 140);
                }
                return;
            }
            // mode kelola setelah berlangganan
            Note(list, "Terhubung ke " + k.internetProvider, 36, Pal.Pink); Note(list, "Kecepatan: " + k.internetMbps + " Mbps\nTagihan: " + Ui.Rp(k.internetMonthly) + " tiap 30 hari (otomatis dari saldo)", 28);
            var lb = Ui.Label(list, "Upgrade kecepatan", 32, Pal.Ink, TextAnchor.MiddleLeft); Ui.Size(lb.gameObject, -1, 54); bool any = false;
            foreach (var p in plans)
            {
                if (p.provider != k.internetProvider || p.mbps <= k.internetMbps) continue; any = true; var pl = p; var row = Card(list, 100);
                Flex(row, pl.mbps + " Mbps\n" + Ui.Rp(pl.pricePerMonth) + "/bln", 24);
                Act(row, "Upgrade", Pal.Sky, () => { var e = Services.UpgradeSpeed(pl); ui.Toast(e ?? "Kecepatan naik ke " + pl.mbps + " Mbps"); Render(); }, 150);
            }
            if (!any) Note(list, "Sudah paket tertinggi!");
        }

        // ---------- Toktok ----------
        void RenderToktok()
        {
            var list = List(); var k = G.Profile.kost; Note(list, "Total suka kost: " + k.likes + "\nPosting kostmu supaya makin banyak yang mau ngekos!", 28, Pal.Pink);
            bool done = k.lastPostDay >= G.Profile.day; string[] names = { "Tur kamar kost", "Promo diskon sewa", "Halaman kost cantik" };
            if (done) Note(list, "Kamu sudah posting hari ini. Tunggu hari berikutnya ya.", 26);
            for (int i = 0; i < 3; i++)
            {
                int kind = i; var row = Card(list, 96); Flex(row, names[i]);
                Act(row, "Posting", done ? Pal.Grey : Pal.Pink, () => { int n = Services.Post(kind); ui.Toast(n < 0 ? "Sudah posting hari ini" : "Postinganmu viral! +" + n + " suka"); Render(); }, 150);
            }
            var h = Ui.Label(list, "Postingan kamu", 32, Pal.Ink, TextAnchor.MiddleLeft); Ui.Size(h.gameObject, -1, 54);
            if (k.posts.Count == 0) Note(list, "Belum ada postingan.");
            foreach (var p in k.posts) { var row = Card(list, 90); Flex(row, p, 24); }
        }

        // ---------- Kost Apply ----------
        static readonly Color[] AvatarCol = { Pal.Pink, Pal.Sky, Pal.Mint, Pal.Sun, Pal.Lilac, Pal.Red };
        void RenderApply()
        {
            var list = List(); var k = G.Profile.kost;
            var top = Card(list, 150); var av = Ui.Box(top, AvatarCol[k.avatar % AvatarCol.Length]); Ui.Size(av.gameObject, 110, 110).flexibleWidth = 0;
            var g = Ui.Label(av.transform, k.name.Substring(0, 1).ToUpper(), 56, Color.white, TextAnchor.MiddleCenter); Ui.Stretch(g.rectTransform);
            Flex(top, k.name + "\nLevel " + k.level, 28); Act(top, "Ganti Foto", Pal.PinkSoft, () => { k.avatar = (k.avatar + 1) % AvatarCol.Length; G.Save(); Render(); }, 150);
            Tabs(list, new[] { "info", "price", "msg" }, new[] { "Ringkasan", "Harga", "Pesan" });
            if (tab == "info")
            {
                int vac = k.rooms.FindAll(r => !r.occupied).Count;
                Note(list, "Kamar kosong: " + vac + " dari " + k.rooms.Count + "\nSuka: " + k.likes + "\nRating: " + k.rating.ToString("0.0") + " / 5\nWiFi: " + (TenantBrain.HasNet(k) ? k.internetProvider + " " + k.internetMbps + " Mbps" : "belum ada") + "\nHarga wajar per bulan: " + Ui.Rp(TenantBrain.FairMonthly(k)), 30);
            }
            else if (tab == "price")
            {
                foreach (var r in k.rooms)
                {
                    var room = r; Note(list, "Kamar " + r.id + (r.occupied ? " - dihuni " + r.tenantName : " - kosong"), 28, Pal.Pink);
                    PriceRow(list, "Per hari", () => room.pricePerDay, v => room.pricePerDay = v, 5000);
                    PriceRow(list, "Per minggu", () => room.pricePerWeek, v => room.pricePerWeek = v, 25000);
                    PriceRow(list, "Per bulan", () => room.pricePerMonth, v => room.pricePerMonth = v, 100000);
                }
            }
            else
            {
                G.Profile.readCount = G.Profile.inbox.Count; G.Save();
                if (G.Profile.inbox.Count == 0) Note(list, "Belum ada pesan. Penghuni akan mengirim saran dan komentar di sini.");
                for (int i = G.Profile.inbox.Count - 1; i >= 0; i--)
                {
                    var m = G.Profile.inbox[i]; int mi = Mathf.Clamp(m.mood, 0, 4); var row = Ui.Box(list, Color.white); Ui.VStack(row.rectTransform, 14, 4);
                    var h = Ui.Label(row.transform, m.from + "  (hari " + m.day + ")  [" + MoodName[mi] + "]", 24, MoodCol[mi] == Pal.Grey ? Pal.Ink : MoodCol[mi], TextAnchor.MiddleLeft); Ui.Size(h.gameObject, -1, 34);
                    Ui.Label(row.transform, m.text, 26, Pal.Ink, TextAnchor.UpperLeft, FontStyle.Normal);
                }
            }
        }

        void PriceRow(Transform list, string label, Func<long> get, Action<long> set, long step)
        {
            var row = Card(list, 84); Flex(row, label, 24); Text val = null;
            Act(row, "-", Pal.PinkSoft, () => { set(Math.Max(step, get() - step)); val.text = Ui.Rp(get()); G.Save(); }, 64);
            val = Ui.Label(row, Ui.Rp(get()), 22, Pal.Ink, TextAnchor.MiddleCenter); Ui.Size(val.gameObject, 190, -1).flexibleWidth = 0;
            Act(row, "+", Pal.Mint, () => { set(get() + step); val.text = Ui.Rp(get()); G.Save(); }, 64);
        }
    }
}
