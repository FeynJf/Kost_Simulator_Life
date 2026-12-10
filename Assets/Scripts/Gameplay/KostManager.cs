namespace KostSim
{
    public static class KostManager
    {
        public static readonly long[] UpgradeCost = { 1_000_000, 3_000_000, 8_000_000, 20_000_000, 50_000_000, 120_000_000 };
        static GameState G => GameState.I;

        public static void CreateKost(string name)
        {
            var k = new KostData { name = name };
            k.rooms.Add(new RoomData { id = 1 });
            G.Profile.kost = k; G.Save();
        }

        public static long NextCost() { int l = G.Profile.kost.level - 1; return l < UpgradeCost.Length ? UpgradeCost[l] : -1; }

        public static string TryUpgrade()
        {
            var k = G.Profile.kost; long c = NextCost();
            if (c < 0) return "Kost sudah level maksimal";
            if (k.pendingExpandChoice) return "Pilih dulu: perluas tanah atau rumah";
            if (!G.Spend(c)) return "Uang belum cukup (butuh " + Ui.Rp(c) + ")";
            k.level++; k.pendingExpandChoice = true;
            k.rooms.Add(new RoomData { id = k.rooms.Count + 1 });
            G.Save(); return null;
        }

        public static void ChooseExpand(bool land)
        {
            var k = G.Profile.kost; if (!k.pendingExpandChoice) return;
            if (land) k.landSize++;
            else { k.houseSize++; for (int i = 0; i < 2; i++) k.rooms.Add(new RoomData { id = k.rooms.Count + 1 }); }
            k.pendingExpandChoice = false; G.Save();
        }
    }
}
