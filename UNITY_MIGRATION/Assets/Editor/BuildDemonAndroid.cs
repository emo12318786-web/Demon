#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace Demon.UnityPrototype.Editor
{
    public static class BuildDemonAndroid
    {
        public static void BuildApk()
        {
            const string output = "Build/Demon-unity-prototype.apk";
            Directory.CreateDirectory("Build");

            // Keep the migration prototype installable alongside the current LibGDX app.
            // Do not change the production application ID until signing compatibility is proven.
            PlayerSettings.companyName = "Demon";
            PlayerSettings.productName = "Demon Unity Prototype";
            PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.demon.realm.unityprototype");
            PlayerSettings.bundleVersion = "0.1.0";
            PlayerSettings.Android.bundleVersionCode = 1;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.runInBackground = true;

            var options = new BuildPlayerOptions
            {
                scenes = Array.Empty<string>(),
                locationPathName = output,
                target = BuildTarget.Android,
                options = BuildOptions.Development
            };

            // The prototype creates its scene from RuntimeInitializeOnLoadMethod,
            // so an empty scene list is intentional.
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new Exception("Unity Android build failed: " + report.summary.result +
                                    " (" + report.summary.totalErrors + " errors).");

            Debug.Log("Demon Unity prototype APK created: " + Path.GetFullPath(output));
        }
    }
}
#endif
