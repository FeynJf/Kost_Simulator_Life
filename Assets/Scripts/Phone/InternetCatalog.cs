namespace KostSim
{
    public class InternetPlan { public string provider; public int mbps; public long pricePerMonth; public long installFee; }

    public static class InternetCatalog
    {
        public static readonly int[] Speeds = { 50, 100, 200, 500 };

        // Urutan murah -> mahal: XL One & Indihome, NetKing & SuperNetwork, Starlite
        static readonly (string name, long[] price, long install)[] Providers =
        {
            ("XL One",       new long[]{150000, 250000, 400000,  800000},  100000),
            ("Indihome",     new long[]{160000, 270000, 420000,  850000},  100000),
            ("NetKing",      new long[]{220000, 350000, 550000, 1100000},  150000),
            ("SuperNetwork", new long[]{240000, 380000, 600000, 1200000},  150000),
            ("Starlite",     new long[]{400000, 650000, 1000000,1900000},  500000),
        };

        public static System.Collections.Generic.List<InternetPlan> All()
        {
            var l = new System.Collections.Generic.List<InternetPlan>();
            foreach (var p in Providers)
                for (int i = 0; i < Speeds.Length; i++)
                    l.Add(new InternetPlan { provider = p.name, mbps = Speeds[i], pricePerMonth = p.price[i], installFee = p.install });
            return l;
        }
    }
}

