using UnityEngine;

namespace KostSim
{
    /// Membangun seluruh game dari kode (tanpa prefab/scene manual). Berjalan otomatis saat game mulai.
    public static class Bootstrap
    {
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void Init()
        {
            if (Object.FindFirstObjectByType<GameState>() != null) return;
            Application.targetFrameRate = 60; Screen.sleepTimeout = SleepTimeout.NeverSleep;
            var root = new GameObject("KostSim");
            var gs = root.AddComponent<GameState>(); root.AddComponent<OnlineService>(); root.AddComponent<CoopSync>(); root.AddComponent<TenantSystem>();

            var cam = Camera.main;
            if (cam == null) { var cg = new GameObject("Main Camera") { tag = "MainCamera" }; cam = cg.AddComponent<Camera>(); cg.AddComponent<AudioListener>(); }
            cam.clearFlags = CameraClearFlags.SolidColor; cam.backgroundColor = new Color32(255, 226, 238, 255); cam.fieldOfView = 35; cam.farClippingPlane = 600;
            var pivot = new GameObject("Pivot").transform; pivot.position = new Vector3(0, 0, -1);
            var cc = root.AddComponent<CityCamera>(); cc.pivot = pivot; cc.cam = cam;

            var sun = new GameObject("Sun"); sun.transform.rotation = Quaternion.Euler(52, -32, 0);
            var l = sun.AddComponent<Light>(); l.type = LightType.Directional; l.color = new Color(1f, .96f, .9f); l.intensity = 1.15f; l.shadows = LightShadows.Soft;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat; RenderSettings.ambientLight = new Color(.78f, .74f, .84f);
            RenderSettings.fog = true; RenderSettings.fogMode = FogMode.Linear; RenderSettings.fogColor = new Color32(255, 226, 238, 255); RenderSettings.fogStartDistance = 70; RenderSettings.fogEndDistance = 200;

            var world = root.AddComponent<World>(); root.AddComponent<Placement>();
            var ui = root.AddComponent<GameUI>(); ui.world = world; ui.cam = cc;
            gs.Changed += world.Refresh;
        }
    }
}
