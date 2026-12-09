using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;

public static class BuildScript
{
    // Dipanggil GitHub Actions: -executeMethod BuildScript.Prepare
    public static void Prepare()
    {
        PlayerSettings.companyName = "KostSim";
        PlayerSettings.productName = "Kost Simulator Life";
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "com.kostsim.kostsimulatorlife");
        var icon = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Icon/icon.png");
        if (icon != null)
        {
            PlayerSettings.SetIcons(NamedBuildTarget.Unknown, new[] { icon }, IconKind.Any);
            PlayerSettings.SetIcons(NamedBuildTarget.Android, new[] { icon }, IconKind.Any);
        }
        EditorBuildSettings.scenes = EditorBuildSettings.scenes.Where(s => s.enabled).ToArray();
    }
}
