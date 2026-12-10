using System.Collections.Generic;
using UnityEngine;

namespace KostSim
{
    public static class TenantBrain
    {
        static readonly string[] Names = { "Rina", "Budi", "Sari", "Andi", "Mika", "Dewi", "Raka", "Nadia", "Fajar", "Putri", "Yuki", "Hana", "Dimas", "Lia", "Bayu", "Citra" };
        public static string RandomName() => Names[Random.Range(0, Names.Length)];

        public static long DecorValue(KostData k)
        { long s = 0; foreach (var it in k.items) { var c = Catalog.Find(it.itemId); if (c != null) s += c.price; } return s; }
        public static long FairMonthly(KostData k) => 600000 + k.level * 350000L + DecorValue(k) / 15;
        public static bool HasNet(KostData k) => !string.IsNullOrEmpty(k.internetProvider);

        public static float Attractiveness(KostData k)
        {
            float a = Mathf.Clamp(k.rating, 1f, 5f) / 3f; a *= 1f + k.likes / 300f; a *= HasNet(k) ? 1.25f : 0.7f;
            return a * Mathf.Clamp(DecorValue(k) / (k.level * 600000f + 1f), 0.6f, 1.6f);
        }

        public static int Evaluate(KostData k, RoomData r, List<string> issues)
        {
            if (!HasNet(k)) issues.Add("Belum ada WiFi, aku butuh internet buat kerja dan kuliah!");
            else if (k.internetMbps < 100 && k.level >= 3) issues.Add("WiFi-nya lemot buat kost segede ini, tolong upgrade speed-nya.");
            if (r.pricePerMonth > FairMonthly(k) * 1.4f) issues.Add("Harga sewanya kemahalan buat fasilitas segini.");
            if (DecorValue(k) < k.level * 400000L) issues.Add("Kostnya masih sepi dekorasi, tambahin furnitur dan tanaman dong.");
            int outdoor = 0; foreach (var it in k.items) { var c = Catalog.Find(it.itemId); if (c != null && c.outdoor) outdoor++; }
            if (k.level >= 2 && outdoor < 2) issues.Add("Halaman depan gersang, kasih taman atau lampu ya.");
            return issues.Count == 0 ? 0 : issues.Count == 1 ? 1 : issues.Count == 2 ? 2 : 3;
        }
    }

    public class TenantSystem : MonoBehaviour
    {
        void Start() { GameState.I.NewDay += OnNewDay; }
        void OnDestroy() { if (GameState.I != null) GameState.I.NewDay -= OnNewDay; }
        static long Price(RoomData r, int period) => period == 1 ? r.pricePerDay : period == 7 ? r.pricePerWeek : r.pricePerMonth;

        public static void Chat(string from, string text, int mood)
        {
            var inbox = GameState.I.Profile.inbox;
            for (int i = Mathf.Max(0, inbox.Count - 15); i < inbox.Count; i++) if (inbox[i].from == from && inbox[i].text == text) return;
            inbox.Add(new ChatMessage { from = from, text = text, mood = mood, day = GameState.I.Profile.day });
            if (inbox.Count > 60) inbox.RemoveAt(0);
        }

        void OnNewDay()
        {
            var g = GameState.I; if (g == null || !g.Authority || g.Mode == GameMode.Visit || g.Profile.kost == null) return;
            var k = g.Profile.kost; int day = g.Profile.day;

            if (TenantBrain.HasNet(k) && day % 30 == 0)
            {
                if (g.Spend(k.internetMonthly)) GameUI.I?.Toast("Tagihan WiFi dibayar " + Ui.Rp(k.internetMonthly));
                else { k.internetProvider = ""; k.internetMbps = 0; Chat("Sistem", "WiFi diputus karena saldo tidak cukup untuk bayar tagihan.", 2); GameUI.I?.Toast("WiFi diputus! Saldo kurang."); }
            }

            foreach (var r in k.rooms)
            {
                if (!r.occupied) continue;
                r.daysLeft--; r.sinceEval++;
                if (r.sinceEval >= 3) { r.sinceEval = 0; Evaluate(k, r); }
                if (r.daysLeft <= 0)
                {
                    if (r.mood <= 1 && Random.value < 0.6f) { long pay = Price(r, r.period); g.Earn(pay); r.daysLeft = r.period; GameUI.I?.Toast(r.tenantName + " perpanjang sewa +" + Ui.Rp(pay)); }
                    else { string nm = r.tenantName; Chat(nm, "Terima kasih sudah jadi tempat tinggalku selama ini!", r.mood); r.occupied = false; r.tenantName = ""; GameUI.I?.Toast(nm + " pindah kost"); }
                }
            }

            float attract = TenantBrain.Attractiveness(k); float fair = TenantBrain.FairMonthly(k);
            foreach (var r in k.rooms)
            {
                if (r.occupied) continue;
                float p = Mathf.Clamp01(0.12f * attract);
                if (r.pricePerMonth > fair * 1.6f) p *= 0.2f; else if (r.pricePerMonth < fair * 0.7f) p *= 1.4f;
                if (Random.value < p) NewTenant(g, r);
            }
            g.Save();
        }

        void NewTenant(GameState g, RoomData r)
        {
            float v = Random.value; r.period = v < 0.4f ? 1 : v < 0.7f ? 7 : 30;
            r.occupied = true; r.tenantName = TenantBrain.RandomName(); r.tenantSeed = Random.Range(0, 9999);
            r.mood = 4; r.daysLeft = r.period; r.sinceEval = 0;
            long pay = Price(r, r.period); g.Earn(pay);
            string per = r.period == 1 ? "harian" : r.period == 7 ? "mingguan" : "bulanan";
            GameUI.I?.Toast(r.tenantName + " sewa Kamar " + r.id + " (" + per + ") +" + Ui.Rp(pay));
            Chat(r.tenantName, "Halo! Aku baru pindah ke Kamar " + r.id + ". Mohon bantuannya ya!", 4);
        }

        void Evaluate(KostData k, RoomData r)
        {
            var issues = new List<string>(); r.mood = TenantBrain.Evaluate(k, r, issues);
            float target = Mathf.Clamp(5f - issues.Count * 1.1f, 1f, 5f); k.rating = Mathf.Lerp(k.rating, target, 0.3f);
            int sent = 0; foreach (var s in issues) { if (sent++ >= 2) break; Chat(r.tenantName, s, r.mood); }
            if (issues.Count == 0 && Random.value < 0.6f) { Chat(r.tenantName, "Kostnya nyaman banget, betah di sini! Bintang 5!", 0); k.likes += 2; }
        }
    }
}
