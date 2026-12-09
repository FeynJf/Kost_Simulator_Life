using System.IO;
using UnityEngine;

namespace KostSim
{
    /// Disimpan di persistentDataPath -> TIDAK terhapus saat game di-update.
    public static class SaveSystem
    {
        static string PathOf(string n) => Path.Combine(Application.persistentDataPath, n + ".json");

        public static void Save<T>(string name, T data)
        {
            var tmp = PathOf(name) + ".tmp";
            File.WriteAllText(tmp, JsonUtility.ToJson(data, true));
            if (File.Exists(PathOf(name))) File.Delete(PathOf(name));
            File.Move(tmp, PathOf(name));
        }

        public static bool TryLoad<T>(string name, out T data)
        {
            data = default;
            if (!File.Exists(PathOf(name))) return false;
            data = JsonUtility.FromJson<T>(File.ReadAllText(PathOf(name)));
            return data != null;
        }
    }
}
