using UnityEngine;

public class InteractableDoor : MonoBehaviour
{
    [SerializeField] private Transform hinge;
    [SerializeField] private float openAngle = 100f;
    [SerializeField] private float animationSpeed = 3.5f;
    [SerializeField] private bool locked;

    private bool open;
    private Quaternion closedRotation;
    private Quaternion openRotation;

    public bool IsLocked => locked;
    public bool IsOpen => open;

    private void Awake()
    {
        if (hinge == null) hinge = transform;
        closedRotation = hinge.localRotation;
        openRotation = closedRotation * Quaternion.Euler(0f, openAngle, 0f);
    }

    private void Update()
    {
        Quaternion target = open ? openRotation : closedRotation;
        hinge.localRotation = Quaternion.Slerp(
            hinge.localRotation, target, Time.deltaTime * animationSpeed);
    }

    public void Interact()
    {
        if (locked) return;
        open = !open;
    }

    public void SetLocked(bool value) => locked = value;

    public void SetOpen(bool value)
    {
        if (!locked || !value) open = value;
    }
}