using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace KostSim
{
    /// Logika aplikasi HP. UI (uGUI/UI Toolkit) cukup memanggil method publik di bawah.
    public class PhoneApps : MonoBehaviour
    {
        public static readonly string[] StoreApps = { "Shop", "Internet", "Toktok" };
        GameState G => GameState.I;

        // ---------- App Store ----------
        public bool InstallApp(string app)
        {
            if (!System.Array.Exists(StoreApps, a => a == app) || G.Profile.installedApps.Contains(app)) return false;
            G.Profile.installedApps.Add(app); G.Save(); return true;
        }

        // ---------- Shop ----------
        [System.Serializable] public class ShopItem { public string id, label; public long price; public bool outdoor; }
        public List<ShopItem> catalog = new List<ShopItem>
        {
            new ShopItem{id="bed_basic",label="Kasur",price=300000},
            new ShopItem{id="desk",label="Meja Belajar",price=250000},
            new ShopItem{id="plant_in",label="Tanaman Hias",price=75000},
            new ShopItem{id="lamp_neon",label="Lampu Neon",price=150000},
            new ShopItem{id="bench",label="Bangku Taman",price=200000,outdoor=true},
            new ShopItem{id="fence_wood",label="Pagar Kayu",price=120000,outdoor=true},
            new ShopItem{id="tree_sakura",label="Pohon Sakura",price=500000,outdoor=true},
        };
        public bool Buy(string id)
        {
            var it = catalog.Find(x => x.id == id);
            if (it == null || !G.Spend(it.price)) return false;
            G.Profile.ownedItems.Add(id); G.Save(); return true;
        }

        // ---------- Internet ----------
        public const float InstallSeconds = 45f;
        public bool Subscribe(InternetPlan plan)
        {
            var k = G.Profile.kost;
            if (k.internetInstalling || !G.Spend(plan.installFee + plan.pricePerMonth)) return false;
            k.internetInstalling = true; G.Save();
            StartCoroutine(Install(plan)); return true;
        }
        IEnumerator Install(InternetPlan plan)
        {
            // Tampilkan karakter teknisi berjalan ke kost + ikon "WiFi sedang dipasang"
            yield return new WaitForSeconds(InstallSeconds);
            var k = G.Profile.kost;
            k.internetProvider = plan.provider; k.internetMbps = plan.mbps; k.internetInstalling = false;
            G.Save();
        }
        public bool UpgradePlan(InternetPlan plan)    // setelah berlangganan, app berubah jadi mode "kelola"
        {
            var k = G.Profile.kost;
            if (string.IsNullOrEmpty(k.internetProvider) || plan.provider != k.internetProvider || plan.mbps <= k.internetMbps) return false;
            if (!G.Spend(plan.pricePerMonth)) return false;
            k.internetMbps = plan.mbps; G.Save(); return true;
        }

        // ---------- Toktok ----------
        public int PostKost(string caption)
        {
            var k = G.Profile.kost;
            float quality = k.rating * (1 + k.items.Count * 0.05f) * (string.IsNullOrEmpty(k.internetProvider) ? 0.7f : 1.1f);
            int newLikes = Mathf.RoundToInt(Random.Range(5, 30) * quality);
            k.likes += newLikes; G.Save(); return newLikes;
        }

        // ---------- Kost Apply ----------
        public void SetPrice(int roomId, long day, long week, long month)
        {
            var r = G.Profile.kost.rooms.Find(x => x.id == roomId); if (r == null) return;
            r.pricePerDay = day; r.pricePerWeek = week; r.pricePerMonth = month; G.Save();
        }
        public int VacantRooms() => G.Profile.kost.rooms.FindAll(r => !r.occupied).Count;
    }
}
