using UnityEngine;
using UnityEngine.SceneManagement;

namespace KostSim
{
    /// Alur: Login -> Pilih Mode -> (Solo) Nama Kost -> Game.
    /// Sambungkan tombol UI ke method-method ini.
    public class MainMenuController : MonoBehaviour
    {
        public GameObject loginPanel, modePanel, namePanel;

        void Start()
        {
            if (AuthService.HasSession) { GameState.I.LoadProfile(AuthService.CurrentUser); Show(modePanel); }  // tanpa login ulang
            else Show(loginPanel);
        }

        void Show(GameObject p) { loginPanel.SetActive(p == loginPanel); modePanel.SetActive(p == modePanel); namePanel.SetActive(p == namePanel); }

        public string LastError { get; private set; }
        public bool Login(string u, string p) { if (!AuthService.Login(u, p, out var e)) { LastError = e; return false; } GameState.I.LoadProfile(u); Show(modePanel); return true; }
        public bool Register(string u, string p) { if (!AuthService.Register(u, p, out var e)) { LastError = e; return false; } GameState.I.LoadProfile(u); Show(modePanel); return true; }

        public void PickSolo()
        {
            GameState.I.Mode = GameMode.Solo;
            if (GameState.I.Profile.kost == null) Show(namePanel); else StartGame();   // lanjut kost lama
        }
        public void PickVisit() { GameState.I.Mode = GameMode.VisitFriend; /* daftar teman -> butuh backend online */ }
        public void PickCoop()  { GameState.I.Mode = GameMode.Coop;        /* lobby co-op -> butuh backend online */ }

        public void ConfirmKostName(string kostName)
        {
            if (string.IsNullOrWhiteSpace(kostName)) return;
            FindFirstObjectByType<KostManager>().CreateKost(kostName.Trim());
            StartGame();
        }

        void StartGame() => SceneManager.LoadScene("Game");
        public void Logout() { AuthService.Logout(); Show(loginPanel); }
    }
}
