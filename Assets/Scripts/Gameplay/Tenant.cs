using System.Collections.Generic;
using UnityEngine;

namespace KostSim
{
    public enum Mood { Happy, Neutral, Sad, Angry, Surprised }

    /// Pasang ke karakter anime. Hubungkan OnMoodChanged ke Animator / blendshape wajah.
    public class Tenant : MonoBehaviour
    {
        public string tenantName = "Penghuni";
        public Mood mood = Mood.Neutral;
        public Animator animator;

        public void SetMood(Mood m)
        {
            mood = m;
            if (animator) animator.SetInteger("Mood", (int)m);   // 0 Happy 1 Neutral 2 Sad 3 Angry 4 Surprised
        }

        /// Menilai kost, mengubah mood, dan mengirim chat saran ke pemain.
        public void Evaluate(KostData k, RoomData room)
        {
            var issues = new List<string>();
            if (string.IsNullOrEmpty(k.internetProvider)) issues.Add("WiFi-nya belum ada, aku butuh internet buat kerja/kuliah!");
            else if (k.internetMbps < 100) issues.Add("WiFi-nya lemot, tolong upgrade speed-nya dong.");
            if (room.pricePerMonth > 1500000 + k.level * 500000) issues.Add("Harga sewanya kemahalan buat fasilitas segini.");
            if (k.items.Count < 3 * k.level) issues.Add("Kostnya masih kosong, tambahin dekorasi dan furnitur ya.");

            float score = 5f - issues.Count * 1.2f;
            k.rating = Mathf.Lerp(k.rating, Mathf.Clamp(score, 1f, 5f), 0.25f);
            SetMood(issues.Count == 0 ? Mood.Happy : issues.Count == 1 ? Mood.Neutral : issues.Count == 2 ? Mood.Sad : Mood.Angry);

            var g = GameState.I;
            if (issues.Count == 0) g.Profile.inbox.Add(new ChatMessage { from = tenantName, text = "Kostnya nyaman banget, betah di sini! 5 bintang.", mood = mood.ToString() });
            foreach (var s in issues) g.Profile.inbox.Add(new ChatMessage { from = tenantName, text = s, mood = mood.ToString() });
            g.Save();
        }
    }
}
