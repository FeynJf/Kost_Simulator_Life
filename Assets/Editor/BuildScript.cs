using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;

/// Dipanggil GitHub Actions (game-ci) lewat:  buildMethod: BuildScript.Build
/// Menyiapkan setting, membuat scene Boot otomatis, lalu BENAR-BENAR membangun APK / EXE.
public static class BuildScript
{
    static string Arg(string name, string def)
    {
        var a = Environment.GetCommandLineArgs();
        for (int i = 0; i < a.Length - 1; i++) if (a[i] == name) return a[i + 1];
        return def;
    }

    static void Configure(string target)
    {
        PlayerSettings.companyName = "KostSim";
        PlayerSettings.productName = "Kost Simulator Life";
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "com.kostsim.kostsimulatorlife");
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Standalone, "com.kostsim.kostsimulatorlife");
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.AutoRotation;
        PlayerSettings.allowedAutorotateToPortrait = false; PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;
        PlayerSettings.allowedAutorotateToLandscapeLeft = true; PlayerSettings.allowedAutorotateToLandscapeRight = true;
        PlayerSettings.bundleVersion = "1.0." + Arg("-buildNumber", "0");

        if (target == "Android")
        {
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARMv7 | AndroidArchitecture.ARM64;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel24;
            if (int.TryParse(Arg("-androidVersionCode", "1"), out int code)) PlayerSettings.Android.bundleVersionCode = Math.Max(1, code);
            EditorUserBuildSettings.buildAppBundle = false;
        }

        try
        {
            var icon = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Icon/icon.png");
            if (icon != null)
            {
                PlayerSettings.SetIcons(NamedBuildTarget.Unknown, new[] { icon }, IconKind.Any);
                PlayerSettings.SetIcons(NamedBuildTarget.Android, new[] { icon }, IconKind.Any);
            }
        }
        catch (Exception e) { Debug.LogWarning("Ikon dilewati: " + e.Message); }
    }

    static string EnsureScene()
    {
        const string path = "Assets/Scenes/Boot.unity";
        Directory.CreateDirectory("Assets/Scenes");
        if (!File.Exists(path))
        {
            var s = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            EditorSceneManager.SaveScene(s, path);
        }
        AssetDatabase.Refresh();
        return path;
    }

    public static void Build()
    {
        string target = Arg("-customBuildTarget", Arg("-buildTarget", "Android"));
        string dir = Arg("-customBuildPath", "build/" + target);
        string name = Arg("-customBuildName", "KostSimulatorLife");
        bool android = target == "Android";
        Configure(target);

        var scene = EnsureScene();
        EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(scene, true) };
        // jika dir sudah berisi nama file (berakhiran .apk/.exe), pakai apa adanya
        string output = dir.EndsWith(".apk") || dir.EndsWith(".exe") ? dir : Path.Combine(dir, name + (android ? ".apk" : ".exe"));
        Directory.CreateDirectory(Path.GetDirectoryName(output));

        var opts = new BuildPlayerOptions
        {
            scenes = new[] { scene },
            locationPathName = output,
            target = android ? BuildTarget.Android : BuildTarget.StandaloneWindows64,
            targetGroup = android ? BuildTargetGroup.Android : BuildTargetGroup.Standalone,
            options = BuildOptions.None
        };
        Debug.Log("Membangun ke " + output);
        var report = BuildPipeline.BuildPlayer(opts);
        Debug.Log("Hasil build: " + report.summary.result + ", ukuran " + report.summary.totalSize + " byte");
        EditorApplication.Exit(report.summary.result == BuildResult.Succeeded ? 0 : 1);
    }
}
