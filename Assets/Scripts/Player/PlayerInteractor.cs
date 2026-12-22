using UnityEngine;

public class PlayerInteractor : MonoBehaviour
{
    [SerializeField] private Camera viewCamera;
    [SerializeField] private float interactionDistance = 2.8f;
    [SerializeField] private LayerMask interactionMask = ~0;

    private void Awake()
    {
        if (viewCamera == null) viewCamera = GetComponentInChildren<Camera>();
    }

    private void Update()
    {
        if (Input.GetKeyDown(KeyCode.E))
            TryInteract();
    }

    public void TryInteract()
    {
        if (viewCamera == null) return;

        Ray ray = new Ray(viewCamera.transform.position, viewCamera.transform.forward);
        if (!Physics.Raycast(ray, out RaycastHit hit, interactionDistance, interactionMask))
            return;

        InteractableDoor door = hit.collider.GetComponentInParent<InteractableDoor>();
        if (door != null) door.Interact();
    }
}