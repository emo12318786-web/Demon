#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Demon.UnityPrototype.Editor
{
    public static class BuildDemonAndroid
    {
        public static void BuildApk()
        {
            const string scenePath = "Assets/Scenes/DemonBootstrap.unity";
            const string output = "Build/Demon-unity-prototype.apk";
            Directory.CreateDirectory("Assets/Scenes");
            Directory.CreateDirectory("Build");

            // Unity player builds need a real scene in the build list.
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            EditorSceneManager.SaveScene(scene, scenePath);

            // Keep this prototype separate until production signing compatibility is proven.
            PlayerSettings.companyName = "Demon";
            PlayerSettings.productName = "Demon Unity Prototype";
            PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.demon.realm.unityprototype");
            PlayerSettings.bundleVersion = "0.1.0";
            PlayerSettings.Android.bundleVersionCode = 1;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.runInBackground = true;

            var options = new BuildPlayerOptions
            {
                scenes = new[] { scenePath },
                locationPathName = output,
                target = BuildTarget.Android,
                options = BuildOptions.Development
            };

            // DemonBootstrap creates the runtime world from RuntimeInitializeOnLoadMethod.
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new Exception("Unity Android build failed: " + report.summary.result +
                                    " (" + report.summary.totalErrors + " errors).");

            Debug.Log("Demon Unity prototype APK created: " + Path.GetFullPath(output));
        }
    }
}
#endif
