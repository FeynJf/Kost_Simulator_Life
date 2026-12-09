using UnityEngine;

namespace KostSim
{
    public class KostManager : MonoBehaviour
    {
        // Biaya upgrade per level (level 1 -> 2 = Rp1.000.000)
        public static readonly long[] UpgradeCost = { 1_000_000, 3_000_000, 8_000_000, 20_000_000, 50_000_000 };

        GameState G => GameState.I;

        public void CreateKost(string name)
        {
            G.Profile.kost = new KostData { name = name };
            G.Profile.kost.rooms.Add(new RoomData { id = 1 });
            G.Save();
            // Spawn prefab "Rumah Kecil" level 1 di sini
        }

        public long NextUpgradeCost() { int l = G.Profile.kost.level - 1; return l < UpgradeCost.Length ? UpgradeCost[l] : -1; }

        public bool TryUpgrade()
        {
            var k = G.Profile.kost; var cost = NextUpgradeCost();
            if (cost < 0 || !G.Spend(cost)) return false;
            k.level++; k.pendingExpandChoice = true;
            k.rooms.Add(new RoomData { id = k.rooms.Count + 1 });
            G.Save(); return true;
        }

        public void ChooseExpand(bool land)
        {
            var k = G.Profile.kost; if (!k.pendingExpandChoice) return;
            if (land) k.landSize++; else k.houseSize++;
            k.pendingExpandChoice = false; G.Save();
            // Ganti prefab rumah / perbesar plot tanah di sini
        }

        public bool PlaceItem(string itemId, Vector3 pos, float rotY)
        {
            if (!G.Profile.ownedItems.Contains(itemId)) return false;
            G.Profile.kost.items.Add(new PlacedItem { itemId = itemId, x = pos.x, y = pos.y, z = pos.z, rotY = rotY });
            G.Save(); return true;
        }
    }
}
