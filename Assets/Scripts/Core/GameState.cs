using System;
using UnityEngine;

namespace KostSim
{
    public enum GameMode { Solo, Visit, Coop }

    public class GameState : MonoBehaviour
    {
        public static GameState I { get; private set; }
        public const float DayLength = 45f;                 // 1 hari game = 45 detik

        public PlayerProfile Profile { get; private set; }
        public PlayerProfile Personal { get; private set; }
        public GameMode Mode = GameMode.Solo;
        public bool Running, Authority = true, CoopDirty;
        public event Action Changed, NewDay;

        string saveKey; float autosave;
        void Awake() { I = this; }

        public int Hour => Profile == null ? 6 : Mathf.Clamp((int)(Profile.dayT / DayLength * 24f), 0, 23);

        public void LoadPersonal(string user)
        {
            if (!SaveSystem.TryLoad("profile_" + user, out PlayerProfile p)) p = new PlayerProfile { username = user };
            if (p.installedApps == null) p.installedApps = new System.Collections.Generic.List<string>();
            if (p.ownedItems == null) p.ownedItems = new System.Collections.Generic.List<string>();
            if (p.inbox == null) p.inbox = new System.Collections.Generic.List<ChatMessage>();
            p.username = user; p.dataVersion = 2;
            Personal = p; UseSolo();
        }

        public void UseSolo()
        {
            Profile = Personal; Mode = GameMode.Solo; Authority = true; saveKey = "profile_" + Personal.username; Changed?.Invoke();
        }

        public void UseCoop(string code, CoopState st, bool host)
        {
            Profile = new PlayerProfile { username = Personal.username, installedApps = Personal.installedApps, coopCode = code };
            Mode = GameMode.Coop; Authority = host; saveKey = "coop_" + code;
            ApplyCoop(st);
        }

        public void ApplyCoop(CoopState st)
        {
            Profile.kost = st.kost; Profile.money = st.money; Profile.ownedItems = st.ownedItems ?? new System.Collections.Generic.List<string>();
            Profile.inbox = st.inbox ?? new System.Collections.Generic.List<ChatMessage>(); Profile.day = st.day; Profile.dayT = st.dayT;
            Changed?.Invoke();
        }

        public CoopState MakeCoopState(int rev) => new CoopState
        { rev = rev, money = Profile.money, kost = Profile.kost, ownedItems = Profile.ownedItems, inbox = Profile.inbox, day = Profile.day, dayT = Profile.dayT };

        public void Save()
        {
            if (Profile == null || Mode == GameMode.Visit) return;
            SaveSystem.Save(saveKey, Profile);
            if (Mode == GameMode.Coop) { SaveSystem.Save("profile_" + Personal.username, Personal); CoopDirty = true; }
            Changed?.Invoke();
        }

        public bool Spend(long amount) { if (Profile.money < amount) return false; Profile.money -= amount; Save(); return true; }
        public void Earn(long amount) { Profile.money += amount; Save(); }

        void Update()
        {
            if (!Running || Profile == null || Profile.kost == null) return;
            float dt = Time.deltaTime; var k = Profile.kost;
            if (Authority)
            {
                Profile.dayT += dt;
                if (Profile.dayT >= DayLength) { Profile.dayT -= DayLength; Profile.day++; NewDay?.Invoke(); Save(); }
                if (k.internetInstalling)
                {
                    k.installLeft -= dt;
                    if (k.installLeft <= 0)
                    {
                        k.internetInstalling = false; k.internetProvider = k.pendingProvider; k.internetMbps = k.pendingMbps; k.internetMonthly = k.pendingMonthly;
                        Save(); if (GameUI.I != null) GameUI.I.Toast("WiFi " + k.internetProvider + " sudah terpasang!");
                    }
                }
            }
            autosave += dt;
            if (autosave > 10f) { autosave = 0; if (Mode != GameMode.Visit) SaveSystem.Save(saveKey, Profile); }
        }

        void OnApplicationPause(bool p) { if (p && Running) Save(); }
        void OnApplicationQuit() { if (Running) Save(); }
    }
}
