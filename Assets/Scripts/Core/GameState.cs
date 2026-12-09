using System;
using UnityEngine;

namespace KostSim
{
    public enum GameMode { Solo, VisitFriend, Coop }

    public class GameState : MonoBehaviour
    {
        public static GameState I { get; private set; }
        public PlayerProfile Profile { get; private set; }
        public GameMode Mode { get; set; } = GameMode.Solo;
        public event Action OnChanged;

        void Awake()
        {
            if (I != null) { Destroy(gameObject); return; }
            I = this; DontDestroyOnLoad(gameObject);
        }

        public void LoadProfile(string user)
        {
            if (!SaveSystem.TryLoad("profile_" + user, out PlayerProfile p)) p = new PlayerProfile { username = user };
            Migrate(p); Profile = p; OnChanged?.Invoke();
        }

        static void Migrate(PlayerProfile p)
        {
            // if (p.dataVersion < 2) { ...; p.dataVersion = 2; }
        }

        public void Save() { if (Profile != null) SaveSystem.Save("profile_" + Profile.username, Profile); OnChanged?.Invoke(); }
        void OnApplicationPause(bool paused) { if (paused) Save(); }
        void OnApplicationQuit() => Save();

        public bool Spend(long amount)
        {
            if (Profile.money < amount) return false;
            Profile.money -= amount; Save(); return true;
        }
        public void Earn(long amount) { Profile.money += amount; Save(); }
    }
}
