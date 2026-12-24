using UnityEngine;

namespace Demon.UnityPrototype
{
    public sealed class RaiderAgent : MonoBehaviour
    {
        private float health = 50f;
        private float attackCooldown;
        private void Update()
        {
            attackCooldown -= Time.deltaTime;
            var guards = FindObjectsOfType<VillagerAgent>();
            VillagerAgent nearest = null;
            float best = 7f;
            foreach (var guard in guards)
            {
                if (guard == null || guard.Role != VillagerRole.Guard) continue;
                float d = Vector3.Distance(transform.position, guard.transform.position);
                if (d < best) { best = d; nearest = guard; }
            }
            if (nearest != null)
            {
                transform.position = Vector3.MoveTowards(transform.position, nearest.transform.position, Time.deltaTime * 0.8f);
                if (best < 1.3f && attackCooldown <= 0f)
                {
                    attackCooldown = 1.4f;
                    health -= 12f;
                    if (health <= 0f) Destroy(gameObject);
                }
            }
        }
    }

    public sealed class DragonAgent : MonoBehaviour
    {
        private Vector3 home;
        private Vector3 target;
        private float retarget;
        private float attackCooldown;

        private void Start()
        {
            home = transform.position;
            ChooseTarget();
        }

        private void Update()
        {
            retarget -= Time.deltaTime;
            attackCooldown -= Time.deltaTime;
            if (retarget <= 0f) ChooseTarget();
            transform.position = Vector3.MoveTowards(transform.position, target, Time.deltaTime * 2.1f);
            transform.position = new Vector3(transform.position.x, 2.6f + Mathf.Sin(Time.time * 2f) * 0.45f, transform.position.z);
            Vector3 direction = target - transform.position;
            if (direction.sqrMagnitude > 0.05f) transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(direction), Time.deltaTime * 2f);

            if (attackCooldown <= 0f)
            {
                var raiders = FindObjectsOfType<RaiderAgent>();
                foreach (var raider in raiders)
                {
                    if (Vector3.Distance(transform.position, raider.transform.position) < 2.2f)
                    {
                        Destroy(raider.gameObject);
                        attackCooldown = 2f;
                        break;
                    }
                }
            }
        }

        private void ChooseTarget()
        {
            retarget = Random.Range(3f, 6f);
            var raiders = FindObjectsOfType<RaiderAgent>();
            if (raiders.Length > 0) target = raiders[Random.Range(0, raiders.Length)].transform.position;
            else target = home + new Vector3(Random.Range(-7f, 7f), 0, Random.Range(-7f, 7f));
        }
    }
}
