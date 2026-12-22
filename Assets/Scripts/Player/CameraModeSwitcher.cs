using UnityEngine;

public class CameraModeSwitcher : MonoBehaviour
{
    public enum CameraMode { FirstPerson, ThirdPerson }

    [SerializeField] private CameraMode startMode = CameraMode.FirstPerson;
    [SerializeField] private Transform firstPersonCamera;
    [SerializeField] private Transform thirdPersonCamera;
    [SerializeField] private Vector3 thirdPersonOffset = new Vector3(0f, 1.8f, -3.2f);

    public CameraMode CurrentMode { get; private set; }

    private void Start()
    {
        CurrentMode = startMode;
        ApplyMode();
    }

    public void ToggleMode()
    {
        CurrentMode = CurrentMode == CameraMode.FirstPerson
            ? CameraMode.ThirdPerson : CameraMode.FirstPerson;
        ApplyMode();
    }

    public void SetThirdPerson(bool enabled)
    {
        CurrentMode = enabled ? CameraMode.ThirdPerson : CameraMode.FirstPerson;
        ApplyMode();
    }

    private void ApplyMode()
    {
        if (firstPersonCamera != null)
            firstPersonCamera.gameObject.SetActive(CurrentMode == CameraMode.FirstPerson);

        if (thirdPersonCamera != null)
        {
            thirdPersonCamera.gameObject.SetActive(CurrentMode == CameraMode.ThirdPerson);
            if (CurrentMode == CameraMode.ThirdPerson)
            {
                thirdPersonCamera.localPosition = thirdPersonOffset;
                thirdPersonCamera.localRotation = Quaternion.identity;
            }
        }
    }
}