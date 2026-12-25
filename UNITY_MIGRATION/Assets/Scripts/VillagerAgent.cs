using UnityEngine;

namespace Demon.UnityPrototype
{
    public enum VillagerRole { Farmer, Gatherer, Guard }

    /// <summary>Prototype utility AI: needs and role select a simple local goal.</summary>
    public sealed class VillagerAgent : MonoBehaviour
    {
        public VillagerRole Role { get; private set; }
        public float Hunger { get; private set; } = 15f;
        public float Rest { get; private set; } = 90f;
        public int WorkPoints { get; private set; }
        public int SkillLevel { get; private set; } = 1;
        public float SkillExperience { get; private set; }
        public float Morale { get; private set; } = 70f;
        public string CurrentGoal { get; private set; } = "Choose goal";

        private Vector3 farm;
        private Vector3 workshop;
        private Vector3 home;
        private Vector3 goal;
        private float thinkTimer;
        private float workTimer;

        public void Configure(VillagerRole role, Vector3 farmPosition, Vector3 workshopPosition)
        {
            Role = role;
            farm = farmPosition;
            workshop = workshopPosition;
            home = new Vector3(-2 + Random.Range(-1f, 1f), 0, -2 + Random.Range(-1f, 1f));
            goal = home;
        }

        private void Update()
        {
            float dt = Time.deltaTime;
            Hunger = Mathf.Min(100f, Hunger + dt * 0.55f);
            Rest = Mathf.Max(0f, Rest - dt * 0.18f);
            Morale = Mathf.Clamp(Morale + (Hunger < 35f && Rest > 45f ? dt * 0.12f : -dt * (Hunger > 75f || Rest < 15f ? 0.45f : 0.08f)), 0f, 100f);
            thinkTimer -= dt;
            workTimer += dt;

            if (thinkTimer <= 0f)
            {
                thinkTimer = Random.Range(1.5f, 3f);
                SelectGoal();
            }

            Vector3 flatGoal = new Vector3(goal.x, transform.position.y, goal.z);
            Vector3 delta = flatGoal - transform.position;
            if (delta.sqrMagnitude > 0.18f)
            {
                float moraleFactor = Mathf.Lerp(0.65f, 1.15f, Morale / 100f);
                transform.position += delta.normalized * (Role == VillagerRole.Guard ? 1.8f : 1.25f) * moraleFactor * dt;
                transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(delta), dt * 5f);
            }
            else if (workTimer >= 4f)
            {
                if (CurrentGoal == "Eat") Hunger = Mathf.Max(0f, Hunger - 35f);
                else if (CurrentGoal == "Rest") Rest = Mathf.Min(100f, Rest + 35f);
                else
                {
                    WorkPoints += SkillLevel >= 5 ? 2 : 1;
                    SkillExperience += 12f + Morale * 0.04f;
                    if (SkillExperience >= 100f && SkillLevel < 10)
                    {
                        SkillExperience -= 100f;
                        SkillLevel++;
                        Morale = Mathf.Min(100f, Morale + 8f);
                    }
                }
                workTimer = 0f;
            }
        }

        private void SelectGoal()
        {
            if (Hunger > 72f) { CurrentGoal = "Eat"; goal = farm; }
            else if (Rest < 18f) { CurrentGoal = "Rest"; goal = home; }
            else if (Role == VillagerRole.Guard) { CurrentGoal = "Patrol"; goal = transform.position + new Vector3(Random.Range(-4f, 4f), 0, Random.Range(-4f, 4f)); }
            else if (Role == VillagerRole.Farmer) { CurrentGoal = "Farm"; goal = farm; }
            else { CurrentGoal = "Gather"; goal = workshop + new Vector3(Random.Range(-2f, 2f), 0, Random.Range(-2f, 2f)); }
        }

        public VillagerSave ToSave()
        {
            return new VillagerSave { role = Role.ToString(), hunger = Hunger, rest = Rest, workPoints = WorkPoints,
                x = transform.position.x, y = transform.position.y, z = transform.position.z };
        }

        public void ApplySave(VillagerSave data)
        {
            if (data == null) return;
            Hunger = Mathf.Clamp(data.hunger, 0, 100);
            Rest = Mathf.Clamp(data.rest, 0, 100);
            WorkPoints = Mathf.Max(0, data.workPoints);
            transform.position = new Vector3(data.x, data.y, data.z);
        }
    }
}
