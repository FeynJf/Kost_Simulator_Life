using System;
using System.Collections;
using System.Collections.Generic;
using System.Text;
using UnityEngine;
using UnityEngine.Networking;

namespace KostSim
{
    /// Backend ringan via Supabase REST (tabel `kosts`, lihat docs/supabase.sql).
    /// Isi Assets/Resources/online_config.json: { "url": "https://xxxx.supabase.co", "key": "anon-key" }
    public class OnlineService : MonoBehaviour
    {
        public static OnlineService I { get; private set; }
        [Serializable] class Cfg { public string url, key; }
        [Serializable] class Row { public string id, data; }
        [Serializable] class Rows { public List<Row> rows; }

        string url, key; float pubT;
        public bool Configured => !string.IsNullOrEmpty(url) && !string.IsNullOrEmpty(key);

        void Awake()
        {
            I = this; var ta = Resources.Load<TextAsset>("online_config");
            if (ta != null) { var c = JsonUtility.FromJson<Cfg>(ta.text); if (c != null && !string.IsNullOrEmpty(c.url)) { url = c.url.TrimEnd('/'); key = c.key; } }
        }

        void Hdr(UnityWebRequest r) { r.SetRequestHeader("apikey", key); r.SetRequestHeader("Authorization", "Bearer " + key); }

        public void Put(string id, string json, Action<bool> done = null) { if (!Configured) { done?.Invoke(false); return; } StartCoroutine(PutCo(id, json, done)); }
        IEnumerator PutCo(string id, string json, Action<bool> done)
        {
            var body = JsonUtility.ToJson(new Row { id = id, data = json });
            using (var req = new UnityWebRequest(url + "/rest/v1/kosts", "POST"))
            {
                req.uploadHandler = new UploadHandlerRaw(Encoding.UTF8.GetBytes(body)); req.downloadHandler = new DownloadHandlerBuffer();
                Hdr(req); req.SetRequestHeader("Content-Type", "application/json"); req.SetRequestHeader("Prefer", "resolution=merge-duplicates,return=minimal");
                yield return req.SendWebRequest(); done?.Invoke(req.result == UnityWebRequest.Result.Success);
            }
        }

        public void Get(string id, Action<string> done) { if (!Configured) { done?.Invoke(null); return; } StartCoroutine(GetCo(id, done)); }
        IEnumerator GetCo(string id, Action<string> done)
        {
            using (var req = UnityWebRequest.Get(url + "/rest/v1/kosts?select=data&id=eq." + UnityWebRequest.EscapeURL(id)))
            {
                Hdr(req); yield return req.SendWebRequest();
                if (req.result != UnityWebRequest.Result.Success) { done?.Invoke(null); yield break; }
                var rows = JsonUtility.FromJson<Rows>("{\"rows\":" + req.downloadHandler.text + "}");
                done?.Invoke(rows != null && rows.rows != null && rows.rows.Count > 0 ? rows.rows[0].data : null);
            }
        }

        // publikasi kost solo agar bisa dikunjungi teman
        void Update()
        {
            var g = GameState.I; if (!Configured || g == null || !g.Running || g.Mode != GameMode.Solo || g.Profile.kost == null) return;
            pubT += Time.unscaledDeltaTime; if (pubT < 30f) return; pubT = 0;
            Put("kost:" + g.Profile.username.ToLowerInvariant(), JsonUtility.ToJson(g.Profile.kost));
        }
        public void PublishNow() { var g = GameState.I; if (Configured && g.Profile.kost != null) Put("kost:" + g.Profile.username.ToLowerInvariant(), JsonUtility.ToJson(g.Profile.kost)); }

        public void FetchKost(string user, Action<KostData> done)
        {
            Get("kost:" + user.Trim().ToLowerInvariant(), json => done(string.IsNullOrEmpty(json) ? null : JsonUtility.FromJson<KostData>(json)));
        }

        public void LikeKost(string user, Action<bool> done)
        {
            FetchKost(user, k => { if (k == null) { done(false); return; } k.likes++; Put("kost:" + user.Trim().ToLowerInvariant(), JsonUtility.ToJson(k), done); });
        }
    }

    /// Sinkronisasi co-op: last-write-wins tiap 3 detik. Host (pembuat) menjalankan simulasi penghuni & waktu.
    public class CoopSync : MonoBehaviour
    {
        public static CoopSync I { get; private set; }
        public string Code; int rev; float t; bool busy;
        void Awake() { I = this; }

        public static string NewCode() { const string c = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"; var sb = new StringBuilder(); for (int i = 0; i < 6; i++) sb.Append(c[UnityEngine.Random.Range(0, c.Length)]); return sb.ToString(); }

        public void Begin(string code, int startRev) { Code = code; rev = startRev; t = 0; busy = false; }
        public void End() { Code = null; }
        public void Flush()
        {
            var g = GameState.I; if (string.IsNullOrEmpty(Code) || g == null || !g.CoopDirty) return;
            rev++; g.CoopDirty = false; OnlineService.I.Put("coop:" + Code, JsonUtility.ToJson(g.MakeCoopState(rev)));
        }

        void Update()
        {
            var g = GameState.I; if (string.IsNullOrEmpty(Code) || g == null || g.Mode != GameMode.Coop || busy) return;
            t += Time.unscaledDeltaTime; if (t < 3f) return; t = 0;
            if (g.CoopDirty)
            {
                busy = true; g.CoopDirty = false; rev++;
                OnlineService.I.Put("coop:" + Code, JsonUtility.ToJson(g.MakeCoopState(rev)), ok => busy = false);
            }
            else
            {
                busy = true;
                OnlineService.I.Get("coop:" + Code, json =>
                {
                    busy = false; if (string.IsNullOrEmpty(json) || g.Mode != GameMode.Coop) return;
                    var st = JsonUtility.FromJson<CoopState>(json);
                    if (st != null && st.rev > rev && !g.CoopDirty) { rev = st.rev; g.ApplyCoop(st); }
                });
            }
        }
    }
}
