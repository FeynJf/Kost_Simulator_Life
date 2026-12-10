using UnityEngine;

namespace KostSim
{
    public static class Services
    {
        static GameState G => GameState.I;
        public const float InstallSeconds = 45f;
        public static readonly string[] StoreApps = { "Shop", "Internet", "Toktok" };

        public static string Buy(string id)
        {
            var it = Catalog.Find(id); if (it == null) return "Item tidak ditemukan";
            if (!G.Spend(it.price)) return "Uang tidak cukup"; G.Profile.ownedItems.Add(id); G.Save(); return null;
        }

        public static string Subscribe(InternetPlan p)
        {
            var k = G.Profile.kost; if (k.internetInstalling) return "Teknisi sedang bekerja";
            if (!G.Spend(p.installFee + p.pricePerMonth)) return "Uang tidak cukup (biaya pasang + bulan pertama)";
            k.internetInstalling = true; k.pendingProvider = p.provider; k.pendingMbps = p.mbps; k.pendingMonthly = p.pricePerMonth; k.installLeft = InstallSeconds;
            G.Save(); return null;
        }

        public static string UpgradeSpeed(InternetPlan p)
        {
            var k = G.Profile.kost;
            if (p.provider != k.internetProvider || p.mbps <= k.internetMbps) return "Paket tidak valid";
            if (!G.Spend(p.pricePerMonth)) return "Uang tidak cukup";
            k.internetMbps = p.mbps; k.internetMonthly = p.pricePerMonth; G.Save(); return null;
        }

        public static bool TakeFromInventory(string id) { bool ok = G.Profile.ownedItems.Remove(id); if (ok) G.Save(); return ok; }

        public static int Post(int kind)
        {
            var k = G.Profile.kost; if (k.lastPostDay >= G.Profile.day) return -1;
            float q = k.rating * (1f + TenantBrain.DecorValue(k) / 2000000f) * (TenantBrain.HasNet(k) ? 1.1f : 0.8f);
            float boost = kind == 1 ? 1.4f : 1f;
            int n = Mathf.Max(3, Mathf.RoundToInt(Random.Range(8, 30) * q * boost));
            string[] cap = { "Tur kamar kost", "Promo diskon sewa!", "Halaman kost cantik" };
            k.likes += n; k.lastPostDay = G.Profile.day;
            k.posts.Insert(0, "Hari " + G.Profile.day + " - " + cap[kind] + "  (+" + n + " suka)");
            if (k.posts.Count > 20) k.posts.RemoveAt(k.posts.Count - 1);
            G.Save(); return n;
        }

        public static void SetPrice(RoomData r, long day, long week, long month)
        { r.pricePerDay = Mathf.Max(10000, (int)day); r.pricePerWeek = Mathf.Max(50000, (int)week); r.pricePerMonth = Mathf.Max(100000, (int)month); G.Save(); }
    }
}
