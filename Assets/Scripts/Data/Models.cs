using System;
using System.Collections.Generic;

namespace KostSim
{
    [Serializable] public class PlacedItem { public string itemId; public float x, y, z, rotY; }

    [Serializable] public class RoomData
    {
        public int id;
        public bool occupied;
        public string tenantName;
        public long pricePerDay = 50000, pricePerWeek = 300000, pricePerMonth = 1000000;
    }

    [Serializable] public class KostData
    {
        public string name;
        public int level = 1;
        public int landSize = 1;
        public int houseSize = 1;
        public bool pendingExpandChoice;      // true setelah upgrade: pilih perluas tanah / rumah
        public List<RoomData> rooms = new List<RoomData>();
        public List<PlacedItem> items = new List<PlacedItem>();
        public float rating = 3f;
        public int likes;
        public string profilePhotoPath;       // foto profil Kost Apply
        public string internetProvider;       // kosong = belum ada wifi
        public int internetMbps;
        public bool internetInstalling;
    }

    [Serializable] public class ChatMessage { public string from; public string text; public string mood; }

    [Serializable] public class PlayerProfile
    {
        public int dataVersion = 1;           // naikkan untuk migrasi data di update berikutnya
        public string username;
        public long money = 500000;
        public KostData kost;
        public List<string> installedApps = new List<string> { "KostApply" };
        public List<string> ownedItems = new List<string>();
        public List<ChatMessage> inbox = new List<ChatMessage>();
    }

    [Serializable] public class Account { public string username, salt, hash; }
    [Serializable] public class AccountDb { public List<Account> accounts = new List<Account>(); }
}

