using System;
using UnityEngine;
using UnityEngine.UI;

namespace KostSim
{
    public class GameUI : MonoBehaviour
    {
        public static GameUI I { get; private set; }
        public World world; public CityCamera cam;
        RectTransform menuRoot, hudRoot, phoneRoot, placeRoot, popupRoot, toastRoot;
        Text infoT, moneyT, upT, badgeT, roofT; GameObject badge; PhoneUI phone; string visitUser; float tick; bool hudVisit;

        GameState G => GameState.I;
        RectTransform Layer(string n) { var r = Ui.Node(canvasT, n); Ui.Stretch(r); return r; }
        Transform canvasT;

        void Awake()
        {
            I = this; var c = Ui.NewCanvas("UI", 0); canvasT = c.transform;
            menuRoot = Layer("menu"); hudRoot = Layer("hud"); phoneRoot = Layer("phone"); placeRoot = Layer("place"); popupRoot = Layer("popup"); toastRoot = Layer("toast");
            var v = toastRoot.gameObject.AddComponent<VerticalLayoutGroup>(); v.childAlignment = TextAnchor.UpperCenter; v.spacing = 8; v.padding = new RectOffset(0, 0, 130, 0);
            v.childControlWidth = false; v.childControlHeight = false; v.childForceExpandWidth = false; v.childForceExpandHeight = false;
        }

        void Start()
        {
            phone = new PhoneUI(this, phoneRoot); G.Changed += OnChanged;
            if (AuthService.HasSession) { G.LoadPersonal(AuthService.CurrentUser); ShowMode(); } else ShowAuth();
        }
        void OnDestroy() { if (G != null) G.Changed -= OnChanged; }
        void OnChanged() { UpdateHud(); }

        void Update()
        {
            tick += Time.unscaledDeltaTime; if (tick < .5f) return; tick = 0; UpdateHud(); if (phone != null && phone.IsOpen) phone.Tick();
        }

        // ================= Util =================
        public void Toast(string msg)
        {
            var img = Ui.Box(toastRoot, new Color(Pal.Ink.r, Pal.Ink.g, Pal.Ink.b, .92f)); img.raycastTarget = false; img.rectTransform.sizeDelta = new Vector2(900, 72);
            var t = Ui.Label(img.transform, msg, 28, Color.white, TextAnchor.MiddleCenter); Ui.Stretch(t.rectTransform, 16, 4, 16, 4); Destroy(img.gameObject, 3.5f);
        }

        void Bg(Color c) { var b = Ui.Box(menuRoot, c, false); Ui.Stretch(b.rectTransform); }
        void Title(string big, string small)
        {
            var t = Ui.Label(menuRoot, big, 96, Pal.Pink, TextAnchor.MiddleCenter); Ui.Place(t.rectTransform, new Vector2(.5f, 1), new Vector2(0, -50), new Vector2(1500, 140)); t.rectTransform.pivot = new Vector2(.5f, 1);
            if (small != null) { var s = Ui.Label(menuRoot, small, 34, Pal.Ink, TextAnchor.MiddleCenter, FontStyle.Normal); Ui.Place(s.rectTransform, new Vector2(.5f, 1), new Vector2(0, -190), new Vector2(1500, 60)); s.rectTransform.pivot = new Vector2(.5f, 1); }
        }
        RectTransform CenterCard(float w, float h, Color c)
        { var b = Ui.Box(menuRoot, c); Ui.Place(b.rectTransform, new Vector2(.5f, .5f), new Vector2(0, -60), new Vector2(w, h)); b.rectTransform.pivot = new Vector2(.5f, .5f); Ui.VStack(b.rectTransform, 36, 18); return b.rectTransform; }
        Text ErrorLabel(Transform p, string e)
        { var t = Ui.Label(p, e ?? "", 28, Pal.Red, TextAnchor.MiddleCenter); Ui.Size(t.gameObject, -1, 44); return t; }
        Button Wide(Transform p, string txt, Color c, Action a, bool dark = false, float h = 90)
        { var b = Ui.Btn(p, txt, c, a, 34, dark); Ui.Size(b.gameObject, -1, h); return b; }

        // ================= Menu 1: Login =================
        void ShowAuth(string err = null, string user = "")
        {
            Ui.Clear(menuRoot); Ui.Clear(hudRoot); Bg(Pal.Bg); Title("Kost Simulator Life", "Bangun kost impianmu dari rumah kecil sampai besar!");
            var card = CenterCard(760, 640, Color.white);
            var l = Ui.Label(card, "Masuk atau Daftar", 40, Pal.Ink, TextAnchor.MiddleCenter); Ui.Size(l.gameObject, -1, 60);
            var u = Ui.Input(card, "Username"); Ui.Size(u.gameObject, -1, 90); u.text = user;
            var p = Ui.Input(card, "Password", true); Ui.Size(p.gameObject, -1, 90);
            ErrorLabel(card, err);
            Wide(card, "Masuk", Pal.Pink, () =>
            {
                if (AuthService.Login(u.text.Trim(), p.text, out var e)) { G.LoadPersonal(u.text.Trim()); ShowMode(); } else ShowAuth(e, u.text);
            });
            Wide(card, "Daftar Akun Baru", Pal.Mint, () =>
            {
                if (AuthService.Register(u.text.Trim(), p.text, out var e)) { G.LoadPersonal(u.text.Trim()); ShowMode(); } else ShowAuth(e, u.text);
            }, true);
        }

        // ================= Menu 2: Pilihan mode =================
        void Card(Transform p, Color c, string title, string desc, string btn, Action a)
        {
            var card = Ui.Box(p, Color.white); Ui.VStack(card.rectTransform, 24, 16);
            var head = Ui.Box(card.transform, c); Ui.Size(head.gameObject, -1, 150);
            var t = Ui.Label(head.transform, title, 44, Color.white, TextAnchor.MiddleCenter); Ui.Stretch(t.rectTransform, 10, 0, 10, 0);
            var d = Ui.Label(card.transform, desc, 30, Pal.Ink, TextAnchor.UpperLeft, FontStyle.Normal); Ui.Size(d.gameObject, -1, 250);
            var b = Ui.Btn(card.transform, btn, c, a, 36, false); Ui.Size(b.gameObject, -1, 100);
        }

        void ShowMode(string err = null)
        {
            Ui.Clear(menuRoot); Ui.Clear(hudRoot); Bg(Pal.Bg); Title("Halo, " + G.Personal.username + "!", "Mau main bagaimana hari ini?");
            var row = Ui.Node(menuRoot, "cards"); Ui.Place(row, new Vector2(.5f, .5f), new Vector2(0, -40), new Vector2(1740, 640)); row.pivot = new Vector2(.5f, .5f); Ui.HStack(row, 0, 30);
            bool has = G.Personal.kost != null;
            Card(row, Pal.Pink, "Buat Kost Sendiri", has ? "Lanjutkan kost \"" + G.Personal.kost.name + "\" (level " + G.Personal.kost.level + ")." : "Mulai dari rumah kecil, kumpulkan uang, lalu upgrade jadi kost besar!", has ? "Lanjutkan" : "Mulai", StartSolo);
            Card(row, Pal.Sky, "Mampir ke Kost Teman", "Lihat dan beri suka kost milik temanmu. Butuh internet dan server online.", "Mampir", ShowVisit);
            Card(row, Pal.Mint, "Co-op Kost", "Kelola dan bangun satu kost bersama teman dengan kode co-op. Butuh server online.", "Co-op", ShowCoop);
            var e = ErrorLabel(menuRoot, err); Ui.Place(e.rectTransform, new Vector2(.5f, 0), new Vector2(0, 130), new Vector2(1400, 50)); e.rectTransform.pivot = new Vector2(.5f, 0);
            var lo = Ui.Btn(menuRoot, "Logout", Pal.PinkSoft, () => { AuthService.Logout(); ShowAuth(); }, 30); Ui.Place(lo.GetComponent<RectTransform>(), new Vector2(.5f, 0), new Vector2(0, 40), new Vector2(260, 76)); lo.GetComponent<RectTransform>().pivot = new Vector2(.5f, 0);
        }

        // ================= Menu 3: nama kost =================
        void ShowName(string title, Action<string> ok)
        {
            Ui.Clear(menuRoot); Bg(Pal.Bg); Title("Beri Nama Kost", "Kost kecilmu akan langsung dibuat otomatis");
            var card = CenterCard(760, 520, Color.white);
            var l = Ui.Label(card, title, 38, Pal.Ink, TextAnchor.MiddleCenter); Ui.Size(l.gameObject, -1, 60);
            var f = Ui.Input(card, "Contoh: Kost Sakura"); Ui.Size(f.gameObject, -1, 90); f.characterLimit = 24;
            Wide(card, "Buat Kost!", Pal.Pink, () => { var n = f.text.Trim(); if (n.Length < 2) { Toast("Nama kost minimal 2 huruf"); return; } ok(n); });
            Wide(card, "Kembali", Pal.PinkSoft, () => ShowMode(), true);
        }

        void StartSolo()
        {
            G.UseSolo();
            if (G.Profile.kost == null) ShowName("Nama kost kamu", n => { KostManager.CreateKost(n); EnterGame(); }); else EnterGame();
        }

        void ShowVisit(string err = null)
        {
            if (!OnlineService.I.Configured) { ShowMode("Fitur online belum aktif: isi Assets/Resources/online_config.json (lihat README)."); return; }
            Ui.Clear(menuRoot); Bg(Pal.Bg); Title("Mampir ke Kost Teman", null);
            var card = CenterCard(760, 520, Color.white);
            var f = Ui.Input(card, "Username temanmu"); Ui.Size(f.gameObject, -1, 90); ErrorLabel(card, err);
            Wide(card, "Kunjungi", Pal.Sky, () =>
            {
                var name = f.text.Trim(); if (name.Length == 0) return;
                OnlineService.I.FetchKost(name, k =>
                {
                    if (k == null) { ShowVisit("Kost milik \"" + name + "\" tidak ditemukan"); return; }
                    visitUser = name; G.Mode = GameMode.Visit; G.Running = false; Ui.Clear(menuRoot); world.Show(k); BuildHud(true, k); cam.Focus(new Vector3(0, 0, -1));
                });
            });
            Wide(card, "Kembali", Pal.PinkSoft, () => ShowMode(), true);
        }

        void ShowCoop(string err = null)
        {
            if (!OnlineService.I.Configured) { ShowMode("Fitur online belum aktif: isi Assets/Resources/online_config.json (lihat README)."); return; }
            Ui.Clear(menuRoot); Bg(Pal.Bg); Title("Co-op Kost", "Bangun kost bersama temanmu");
            var card = CenterCard(760, 660, Color.white);
            Wide(card, "Buat Co-op Baru", Pal.Mint, () => ShowName("Nama kost bersama", n =>
            {
                var code = CoopSync.NewCode(); var k = new KostData { name = n }; k.rooms.Add(new RoomData { id = 1 });
                var st = new CoopState { rev = 1, money = 500000, kost = k };
                OnlineService.I.Put("coop:" + code, JsonUtility.ToJson(st), ok =>
                {
                    if (!ok) { ShowCoop("Gagal terhubung ke server"); return; }
                    G.UseCoop(code, st, true); CoopSync.I.Begin(code, 1); EnterGame(); Toast("Kode co-op: " + code + " (bagikan ke temanmu)");
                });
            }), true);
            var f = Ui.Input(card, "Kode co-op teman"); Ui.Size(f.gameObject, -1, 90); ErrorLabel(card, err);
            Wide(card, "Gabung dengan Kode", Pal.Sky, () =>
            {
                var code = f.text.Trim().ToUpperInvariant(); if (code.Length < 4) return;
                OnlineService.I.Get("coop:" + code, json =>
                {
                    var st = string.IsNullOrEmpty(json) ? null : JsonUtility.FromJson<CoopState>(json);
                    if (st == null || st.kost == null) { ShowCoop("Kode tidak ditemukan"); return; }
                    G.UseCoop(code, st, false); CoopSync.I.Begin(code, st.rev); EnterGame();
                });
            });
            Wide(card, "Kembali", Pal.PinkSoft, () => ShowMode(), true);
        }

        // ================= Masuk game =================
        void EnterGame()
        {
            Ui.Clear(menuRoot); world.Show(G.Profile.kost); G.Running = true; BuildHud(false, G.Profile.kost); cam.Focus(new Vector3(0, 0, -1));
            if (G.Profile.kost.pendingExpandChoice) ShowExpandChoice();
            if (G.Mode == GameMode.Solo) OnlineService.I.PublishNow();
        }

        void ExitToMenu()
        {
            if (Placement.I != null) Placement.I.Cancel(); phone.Close(); ClosePopup();
            if (G.Mode == GameMode.Coop) { G.Save(); CoopSync.I.Flush(); CoopSync.I.End(); } else if (G.Mode == GameMode.Solo) { G.Save(); OnlineService.I.PublishNow(); }
            G.Running = false; world.Clear(); Ui.Clear(hudRoot); G.UseSolo(); ShowMode();
        }

        // ================= HUD =================
        void BuildHud(bool visit, KostData k)
        {
            Ui.Clear(hudRoot); hudVisit = visit; infoT = null; moneyT = null; upT = null;
            var info = Ui.Box(hudRoot, new Color(1, 1, 1, .93f)); Ui.Place(info.rectTransform, new Vector2(0, 1), new Vector2(24, -24), new Vector2(620, 140));
            infoT = Ui.Label(info.transform, "", 30, Pal.Ink, TextAnchor.MiddleLeft); Ui.Stretch(infoT.rectTransform, 22, 8, 12, 8);

            if (visit)
            {
                infoT.text = "Kost " + k.name + "\nmilik " + visitUser + "  |  Level " + k.level + "  |  Suka " + k.likes;
                var like = Ui.Btn(hudRoot, "Beri Suka", Pal.Pink, () => OnlineService.I.LikeKost(visitUser, ok => Toast(ok ? "Kamu memberi suka ke kost " + visitUser + "!" : "Gagal mengirim suka")), 32, false);
                Ui.Place(like.GetComponent<RectTransform>(), new Vector2(0, 0), new Vector2(24, 24), new Vector2(300, 110));
                var back = Ui.Btn(hudRoot, "Kembali", Pal.PinkSoft, () => { world.Clear(); Ui.Clear(hudRoot); G.UseSolo(); ShowMode(); }, 32);
                Ui.Place(back.GetComponent<RectTransform>(), new Vector2(1, 0), new Vector2(-24, 24), new Vector2(300, 110));
                AddRoofToggle(); return;
            }

            var money = Ui.Box(hudRoot, new Color(1, 1, 1, .93f)); Ui.Place(money.rectTransform, new Vector2(1, 1), new Vector2(-24, -24), new Vector2(480, 120));
            moneyT = Ui.Label(money.transform, "", 34, Pal.Ink, TextAnchor.MiddleCenter); Ui.Stretch(moneyT.rectTransform, 10, 6, 10, 6);
            var menu = Ui.Btn(hudRoot, "Menu", Pal.Lilac, ShowGameMenu, 32, false); Ui.Place(menu.GetComponent<RectTransform>(), new Vector2(.5f, 1), new Vector2(0, -24), new Vector2(200, 80));
            var up = Ui.Btn(hudRoot, "", Pal.Sun, OnUpgradeClick, 30); Ui.Place(up.GetComponent<RectTransform>(), new Vector2(0, 0), new Vector2(24, 24), new Vector2(480, 120));
            upT = up.GetComponentInChildren<Text>();
            var ph = Ui.Btn(hudRoot, "HP", Pal.Pink, () => phone.Toggle(), 44, false); Ui.Place(ph.GetComponent<RectTransform>(), new Vector2(1, 0), new Vector2(-24, 24), new Vector2(150, 150));
            badge = Ui.Box(ph.transform, Pal.Red).gameObject; var br = badge.GetComponent<RectTransform>(); Ui.Place(br, new Vector2(1, 1), new Vector2(10, 10), new Vector2(54, 54)); br.pivot = new Vector2(1, 1);
            badge.GetComponent<Image>().raycastTarget = false; badgeT = Ui.Label(badge.transform, "0", 28, Color.white, TextAnchor.MiddleCenter); Ui.Stretch(badgeT.rectTransform);
            AddRoofToggle(); UpdateHud();
        }

        void AddRoofToggle()
        {
            var r = Ui.Btn(hudRoot, "", Pal.Sky, () => { world.RoofOn = !world.RoofOn; roofT.text = world.RoofOn ? "Atap: ON" : "Atap: OFF"; }, 30, false);
            roofT = r.GetComponentInChildren<Text>(); roofT.text = world.RoofOn ? "Atap: ON" : "Atap: OFF";
            Ui.Place(r.GetComponent<RectTransform>(), new Vector2(.5f, 0), new Vector2(0, 24), new Vector2(260, 90));
        }

        void UpdateHud()
        {
            if (hudVisit || infoT == null || G.Profile == null || G.Profile.kost == null || !G.Running) return;
            var k = G.Profile.kost; var p = G.Profile;
            infoT.text = k.name + "  (Level " + k.level + ")" + (G.Mode == GameMode.Coop ? "  [Co-op " + p.coopCode + "]" : "") + "\nRating " + k.rating.ToString("0.0") + "/5  |  Suka " + k.likes + "\nHari " + p.day + "  " + G.Hour.ToString("00") + ":00";
            moneyT.text = Ui.Rp(p.money);
            long c = KostManager.NextCost();
            upT.text = k.pendingExpandChoice ? "Pilih perluasan!" : c < 0 ? "Level Maksimal" : "Upgrade  " + Ui.Rp(c);
            int unread = Mathf.Max(0, p.inbox.Count - p.readCount); badge.SetActive(unread > 0); badgeT.text = unread > 9 ? "9+" : unread.ToString();
        }

        // ================= Popup =================
        public void ClosePopup() { Ui.Clear(popupRoot); }
        RectTransform Popup(float w, float h)
        {
            Ui.Clear(popupRoot); var dim = Ui.Box(popupRoot, new Color(0, 0, 0, .45f), false); Ui.Stretch(dim.rectTransform);
            var card = Ui.Box(popupRoot, Color.white); Ui.Place(card.rectTransform, new Vector2(.5f, .5f), Vector2.zero, new Vector2(w, h)); card.rectTransform.pivot = new Vector2(.5f, .5f);
            Ui.VStack(card.rectTransform, 32, 18); return card.rectTransform;
        }
        void Confirm(string title, string body, Action yes)
        {
            var c = Popup(780, 440); var t = Ui.Label(c, title, 44, Pal.Pink, TextAnchor.MiddleCenter); Ui.Size(t.gameObject, -1, 70);
            var b = Ui.Label(c, body, 32, Pal.Ink, TextAnchor.MiddleCenter, FontStyle.Normal); Ui.Size(b.gameObject, -1, 100);
            var row = Ui.Row(c, 100, 20); Ui.Btn(row, "Batal", Pal.PinkSoft, ClosePopup, 34); Ui.Btn(row, "Ya", Pal.Pink, () => { ClosePopup(); yes(); }, 34, false);
        }

        void OnUpgradeClick()
        {
            var k = G.Profile.kost; if (k.pendingExpandChoice) { ShowExpandChoice(); return; }
            long c = KostManager.NextCost(); if (c < 0) { Toast("Kost sudah level maksimal"); return; }
            Confirm("Upgrade ke Level " + (k.level + 1) + "?", "Biaya " + Ui.Rp(c) + ". Dapat 1 kamar baru, lalu pilih perluas tanah atau rumah.", () =>
            { var e = KostManager.TryUpgrade(); if (e != null) Toast(e); else { Toast("Upgrade berhasil!"); ShowExpandChoice(); } });
        }

        void ShowExpandChoice()
        {
            var c = Popup(900, 560); var t = Ui.Label(c, "Upgrade berhasil! Mau perluas apa?", 42, Pal.Pink, TextAnchor.MiddleCenter); Ui.Size(t.gameObject, -1, 80);
            var d = Ui.Label(c, "Perluas Tanah = lahan makin luas untuk taman dan dekorasi.\nPerluas Rumah = rumah melebar, dapat +2 kamar baru.", 30, Pal.Ink, TextAnchor.MiddleCenter, FontStyle.Normal); Ui.Size(d.gameObject, -1, 120);
            Wide(c, "Perluas Tanah", Pal.Mint, () => { KostManager.ChooseExpand(true); ClosePopup(); Toast("Tanah kost diperluas!"); }, true, 110);
            Wide(c, "Perluas Rumah (+2 kamar)", Pal.Sky, () => { KostManager.ChooseExpand(false); ClosePopup(); Toast("Rumah kost diperluas!"); }, true, 110);
        }

        void ShowGameMenu()
        {
            var c = Popup(700, G.Mode == GameMode.Coop ? 560 : 480); var t = Ui.Label(c, "Menu", 46, Pal.Pink, TextAnchor.MiddleCenter); Ui.Size(t.gameObject, -1, 70);
            if (G.Mode == GameMode.Coop) { var l = Ui.Label(c, "Kode co-op: " + G.Profile.coopCode, 34, Pal.Ink, TextAnchor.MiddleCenter); Ui.Size(l.gameObject, -1, 60); }
            Wide(c, "Lanjut Main", Pal.Mint, ClosePopup, true); Wide(c, "Simpan & Keluar ke Menu", Pal.Sky, () => { ClosePopup(); ExitToMenu(); }, true);
            Wide(c, "Logout", Pal.PinkSoft, () => { ClosePopup(); ExitToMenu(); AuthService.Logout(); ShowAuth(); }, true);
        }

        // ================= Mode pasang dekorasi =================
        public void BeginPlace(string id) { phone.Close(); Placement.I.Begin(id); }
        public void ShowPlaceBar(bool show)
        {
            Ui.Clear(placeRoot); if (!show) return;
            var bar = Ui.Node(placeRoot, "bar"); Ui.Place(bar, new Vector2(.5f, 0), new Vector2(0, 130), new Vector2(820, 110)); bar.pivot = new Vector2(.5f, 0); Ui.HStack(bar, 0, 16);
            Ui.Btn(bar, "Putar", Pal.Sky, () => Placement.I.Rotate(), 34, false); Ui.Btn(bar, "Taruh di sini", Pal.Mint, () => Placement.I.Confirm(), 34); Ui.Btn(bar, "Batal", Pal.Red, () => Placement.I.Cancel(), 34, false);
        }
    }
}
