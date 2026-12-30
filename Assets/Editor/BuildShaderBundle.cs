using UnityEditor;
using UnityEngine;
using System.IO;

public static class BuildShaderBundle
{
    public static void Build()
    {
        string outDir = Path.Combine(Directory.GetCurrentDirectory(), "BuildOutput");
        Directory.CreateDirectory(outDir);

        var shader = Shader.Find("SilksongStyleMeter/JceSlash");
        if (shader == null)
        {
            Debug.LogError("[BUILD] Shader not found!");
            EditorApplication.Exit(1);
            return;
        }

        var mat = new Material(shader);
        mat.name = "JceSlashMaterial";

        string matPath = "Assets/JceSlashMaterial.mat";
        AssetDatabase.CreateAsset(mat, matPath);
        AssetDatabase.SaveAssets();

        var bundleBuild = new AssetBundleBuild
        {
            assetBundleName = "jce_shader",
            assetNames = new[] { matPath, "Assets/JceSlash.shader" }
        };

        var manifest = BuildPipeline.BuildAssetBundles(
            outDir,
            new[] { bundleBuild },
            BuildAssetBundleOptions.None,
            BuildTarget.StandaloneWindows64);

        if (manifest == null)
        {
            Debug.LogError("[BUILD] Bundle build failed");
            EditorApplication.Exit(1);
            return;
        }

        Debug.Log("[BUILD] Bundle built successfully: " + outDir);
        EditorApplication.Exit(0);
    }
}
