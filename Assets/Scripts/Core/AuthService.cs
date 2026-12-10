using System;
using System.Security.Cryptography;
using System.Text;
using UnityEngine;

namespace KostSim
{
    /// Login lokal (offline) + auto-login. Untuk Mampir & Co-op online, ganti ke backend
    /// (mis. Unity Gaming Services Authentication + Cloud Save) di interface yang sama.
    public static class AuthService
    {
        const string SessionKey = "session_user";
        static AccountDb db;

        static void Load() { if (db == null && !SaveSystem.TryLoad("accounts", out db)) db = new AccountDb(); }

        static string Hash(string pass, string salt)
        {
            using var sha = SHA256.Create();
            return Convert.ToBase64String(sha.ComputeHash(Encoding.UTF8.GetBytes(salt + pass)));
        }

        public static string CurrentUser => PlayerPrefs.GetString(SessionKey, "");
        public static bool HasSession => !string.IsNullOrEmpty(CurrentUser);

        public static bool Register(string user, string pass, out string error)
        {
            Load(); error = null;
            if (user.Length < 3 || pass.Length < 4) { error = "Username min 3, password min 4 karakter"; return false; }
            if (db.accounts.Exists(a => a.username == user)) { error = "Username sudah dipakai"; return false; }
            var salt = Guid.NewGuid().ToString("N");
            db.accounts.Add(new Account { username = user, salt = salt, hash = Hash(pass, salt) });
            SaveSystem.Save("accounts", db);
            PlayerPrefs.SetString(SessionKey, user); PlayerPrefs.Save();
            return true;
        }

        public static bool Login(string user, string pass, out string error)
        {
            Load(); error = null;
            var a = db.accounts.Find(x => x.username == user);
            if (a == null || a.hash != Hash(pass, a.salt)) { error = "Username atau password salah"; return false; }
            PlayerPrefs.SetString(SessionKey, user); PlayerPrefs.Save();
            return true;
        }

        public static void Logout() { PlayerPrefs.DeleteKey(SessionKey); PlayerPrefs.Save(); }
    }
}
