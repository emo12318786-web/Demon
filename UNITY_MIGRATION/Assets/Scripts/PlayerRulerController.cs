using System;
using System.Collections.Generic;
using UnityEngine;

namespace Demon.UnityPrototype
{
    public sealed class PlayerRulerController : MonoBehaviour
    {
        [SerializeField] private float moveSpeed = 4.2f;
        private Vector2 touchStart;
        private Vector2 touchCurrent;
        private bool dragging;

        private void Update()
        {
            Vector3 move = new Vector3(Input.GetAxisRaw("Horizontal"), 0, Input.GetAxisRaw("Vertical"));
            if (move.sqrMagnitude > 1f) move.Normalize();

            if (Input.touchCount > 0)
            {
                Touch t = Input.GetTouch(0);
                if (t.phase == TouchPhase.Began) { touchStart = t.position; touchCurrent = t.position; dragging = true; }
                else if (t.phase == TouchPhase.Moved || t.phase == TouchPhase.Stationary) touchCurrent = t.position;
                else if (t.phase == TouchPhase.Ended || t.phase == TouchPhase.Canceled) dragging = false;

                if (dragging && t.phase != TouchPhase.Began)
                {
                    Vector2 drag = touchCurrent - touchStart;
                    if (drag.magnitude > 24f) move = new Vector3(drag.x, 0, drag.y).normalized;
                }
            }

            if (move.sqrMagnitude > 0.01f)
            {
                transform.position += move.normalized * moveSpeed * Time.deltaTime;
                transform.position = new Vector3(Mathf.Clamp(transform.position.x, -14f, 14f), 0.65f, Mathf.Clamp(transform.position.z, -14f, 14f));
            }
        }
    }

    [Serializable]
    public sealed class VillagerSave
    {
        public string role;
        public float hunger;
        public float rest;
        public int workPoints;
        public float x, y, z;
    }

    [Serializable]
    public sealed class RealmSave
    {
        public int schemaVersion = 1;
        public List<VillagerSave> villagers = new List<VillagerSave>();
    }

    public static class RealmSaveSystem
    {
        private const string Key = "demon.unity.prototype.save.v1";

        public static void Save(List<VillagerAgent> agents)
        {
            if (agents == null) return;
            var payload = new RealmSave();
            foreach (var agent in agents) if (agent != null) payload.villagers.Add(agent.ToSave());
            PlayerPrefs.SetString(Key, JsonUtility.ToJson(payload));
            PlayerPrefs.Save();
        }

        public static void LoadInto(List<VillagerAgent> agents)
        {
            if (agents == null || !PlayerPrefs.HasKey(Key)) return;
            try
            {
                var payload = JsonUtility.FromJson<RealmSave>(PlayerPrefs.GetString(Key));
                if (payload == null || payload.schemaVersion != 1 || payload.villagers == null) return;
                int count = Mathf.Min(agents.Count, payload.villagers.Count);
                for (int i = 0; i < count; i++) agents[i].ApplySave(payload.villagers[i]);
            }
            catch (Exception ex) { Debug.LogWarning("Demon prototype save ignored: " + ex.Message); }
        }
    }
}
