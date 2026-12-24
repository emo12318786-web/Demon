using UnityEngine;
using System.Collections.Generic;

namespace Demon.UnityPrototype
{
    /// <summary>
    /// Small runtime-generated vertical slice. Intentionally uses primitives so the
    /// migration can be tested before committing to art assets or voxel packages.
    /// </summary>
    public sealed class DemonBootstrap : MonoBehaviour
    {
        private readonly List<VillagerAgent> villagers = new List<VillagerAgent>();
        private Light sun;
        private float clock;
        private Transform player;
        private GUIStyle hudStyle;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
        private static void CreatePrototype()
        {
            if (FindObjectOfType<DemonBootstrap>() != null) return;
            new GameObject("Demon Unity Prototype").AddComponent<DemonBootstrap>();
        }

        private void Awake()
        {
            Application.targetFrameRate = 60;
            BuildWorld();
            RealmSaveSystem.LoadInto(villagers);
        }

        private void BuildWorld()
        {
            RenderSettings.ambientLight = new Color(0.48f, 0.50f, 0.55f);
            var ground = CreatePrimitive(PrimitiveType.Plane, "Grassland", new Vector3(0, -0.15f, 0), new Vector3(12, 1, 12), new Color(0.25f, 0.43f, 0.22f));
            ground.isStatic = true;

            sun = new GameObject("DayNight Sun").AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.15f;
            sun.transform.rotation = Quaternion.Euler(48, -32, 0);

            CreateBlock("Keep", new Vector3(0, 1, 0), new Vector3(3.2f, 2f, 3.2f), new Color(0.48f, 0.46f, 0.42f));
            CreateBlock("Keep tower", new Vector3(0, 2.6f, 0), new Vector3(1.1f, 1.3f, 1.1f), new Color(0.38f, 0.36f, 0.34f));
            CreateBlock("Farm", new Vector3(4, 0.1f, 1), new Vector3(2.4f, 0.2f, 2.2f), new Color(0.48f, 0.34f, 0.16f));
            CreateBlock("Workshop", new Vector3(-4, 0.7f, 1), new Vector3(2f, 1.4f, 2f), new Color(0.42f, 0.31f, 0.22f));

            for (int i = 0; i < 18; i++)
            {
                float angle = i * 2.39996f;
                float radius = 5.2f + (i % 4) * 0.65f;
                Vector3 p = new Vector3(Mathf.Cos(angle) * radius, 0, Mathf.Sin(angle) * radius);
                CreateTree(p);
            }

            for (int i = 0; i < 8; i++)
            {
                Vector3 p = new Vector3(-3.5f + (i % 4) * 1.1f, 0.55f, -3.2f + (i / 4) * 1.4f);
                var villager = CreatePrimitive(PrimitiveType.Capsule, "Villager " + (i + 1), p, Vector3.one * 0.65f, i < 2 ? new Color(0.2f, 0.55f, 0.85f) : new Color(0.82f, 0.68f, 0.42f));
                var agent = villager.gameObject.AddComponent<VillagerAgent>();
                agent.Configure(i < 2 ? VillagerRole.Guard : (i % 2 == 0 ? VillagerRole.Farmer : VillagerRole.Gatherer), new Vector3(4, 0, 1), new Vector3(-4, 0, 1));
                villagers.Add(agent);
            }

            for (int i = 0; i < 3; i++)
            {
                var raider = CreatePrimitive(PrimitiveType.Capsule, "Raider " + (i + 1), new Vector3(9 + i, 0.5f, -4 + i * 2), Vector3.one * 0.72f, new Color(0.65f, 0.12f, 0.12f));
                raider.gameObject.AddComponent<RaiderAgent>();
            }

            var dragon = CreatePrimitive(PrimitiveType.Sphere, "Dragon", new Vector3(0, 3, -6), new Vector3(1.8f, 0.8f, 2.4f), new Color(0.25f, 0.12f, 0.12f));
            dragon.gameObject.AddComponent<DragonAgent>();

            var hero = CreatePrimitive(PrimitiveType.Capsule, "Player Ruler", new Vector3(0, 0.65f, 4), Vector3.one * 0.9f, new Color(0.75f, 0.72f, 0.22f));
            player = hero.transform;
            hero.gameObject.AddComponent<PlayerRulerController>();
            var cameraObject = new GameObject("Prototype Camera");
            var camera = cameraObject.AddComponent<Camera>();
            cameraObject.transform.position = new Vector3(0, 12, 16);
            cameraObject.transform.rotation = Quaternion.Euler(35, 0, 0);
            camera.fieldOfView = 58;
            cameraObject.AddComponent<PrototypeCameraFollow>().Target = player;
        }

        private static GameObject CreatePrimitive(PrimitiveType type, string objectName, Vector3 position, Vector3 scale, Color color)
        {
            var obj = GameObject.CreatePrimitive(type);
            obj.name = objectName;
            obj.transform.position = position;
            obj.transform.localScale = scale;
            var renderer = obj.GetComponent<Renderer>();
            if (renderer != null)
            {
                var material = new Material(Shader.Find("Standard"));
                material.color = color;
                renderer.material = material;
            }
            return obj;
        }

        private static void CreateBlock(string name, Vector3 pos, Vector3 scale, Color color)
        {
            CreatePrimitive(PrimitiveType.Cube, name, pos, scale, color);
        }

        private static void CreateTree(Vector3 pos)
        {
            CreatePrimitive(PrimitiveType.Cylinder, "Tree trunk", pos + Vector3.up * 0.55f, new Vector3(0.22f, 0.65f, 0.22f), new Color(0.30f, 0.20f, 0.12f));
            CreatePrimitive(PrimitiveType.Capsule, "Layered tree crown", pos + Vector3.up * 1.8f, new Vector3(1.05f, 1.15f, 1.05f), new Color(0.12f, 0.31f, 0.15f));
        }

        private void Update()
        {
            clock += Time.deltaTime / 180f;
            float sunAngle = (clock * 360f) - 90f;
            sun.transform.rotation = Quaternion.Euler(sunAngle, -32, 0);
            sun.intensity = Mathf.Lerp(0.12f, 1.15f, Mathf.Clamp01(Mathf.Sin(clock * Mathf.PI * 2f) * 0.5f + 0.5f));
            if (Input.GetKeyDown(KeyCode.F5)) RealmSaveSystem.Save(villagers);
            if (Input.GetKeyDown(KeyCode.F9)) RealmSaveSystem.LoadInto(villagers);
        }

        private void OnGUI()
        {
            if (hudStyle == null) { hudStyle = new GUIStyle(GUI.skin.label); hudStyle.fontSize = 18; hudStyle.normal.textColor = Color.white; }
            GUI.Label(new Rect(16, 14, 700, 30), "DEMON • UNITY MIGRATION TEST", hudStyle);
            GUI.Label(new Rect(16, 42, 900, 30), "Villagers: " + villagers.Count + "   |   WASD/arrow keys or drag to move   |   F5 save / F9 load", hudStyle);
            GUI.Label(new Rect(16, 70, 900, 30), "Prototype only — simulation, visuals and touch UI are not final.", hudStyle);
        }

        private void OnApplicationPause(bool paused)
        {
            if (paused) RealmSaveSystem.Save(villagers);
        }

        private void OnApplicationQuit() => RealmSaveSystem.Save(villagers);
    }

    public sealed class PrototypeCameraFollow : MonoBehaviour
    {
        public Transform Target;
        private void LateUpdate()
        {
            if (Target == null) return;
            transform.position = Target.position + new Vector3(0, 10, 12);
            transform.LookAt(Target.position + Vector3.up * 0.5f);
        }
    }
}
