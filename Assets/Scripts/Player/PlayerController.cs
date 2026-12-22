using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class PlayerController : MonoBehaviour
{
    [Header("References")]
    [SerializeField] private Camera playerCamera;

    [Header("Movement")]
    [SerializeField] private float walkSpeed = 4.2f;
    [SerializeField] private float sprintSpeed = 6.2f;
    [SerializeField] private float gravity = -22f;
    [SerializeField] private float jumpHeight = 1.15f;

    [Header("Look")]
    [SerializeField] private float lookSensitivity = 2f;
    [SerializeField] private float maxLookAngle = 83f;

    private CharacterController controller;
    private Vector3 verticalVelocity;
    private float pitch;
    private bool sprinting;

    public bool IsSprinting => sprinting;

    private void Awake()
    {
        controller = GetComponent<CharacterController>();
        if (playerCamera == null)
            playerCamera = GetComponentInChildren<Camera>();

        if (playerCamera == null)
            Debug.LogError("PlayerController: assign a child camera.", this);
    }

    private void Update()
    {
        if (playerCamera == null) return;
        HandleLook();
        HandleMovement();
    }

    private void HandleLook()
    {
        float yaw = Input.GetAxis("Mouse X") * lookSensitivity;
        float vertical = Input.GetAxis("Mouse Y") * lookSensitivity;

        transform.Rotate(Vector3.up * yaw);
        pitch = Mathf.Clamp(pitch - vertical, -maxLookAngle, maxLookAngle);
        playerCamera.transform.localRotation = Quaternion.Euler(pitch, 0f, 0f);
    }

    private void HandleMovement()
    {
        float x = Input.GetAxisRaw("Horizontal");
        float z = Input.GetAxisRaw("Vertical");
        Vector3 input = Vector3.ClampMagnitude(new Vector3(x, 0f, z), 1f);
        Vector3 horizontal = transform.TransformDirection(input);

        sprinting = Input.GetKey(KeyCode.LeftShift);
        float speed = sprinting ? sprintSpeed : walkSpeed;
        controller.Move(horizontal * speed * Time.deltaTime);

        if (controller.isGrounded && verticalVelocity.y < 0f)
            verticalVelocity.y = -2f;

        if (controller.isGrounded && Input.GetButtonDown("Jump"))
            verticalVelocity.y = Mathf.Sqrt(jumpHeight * -2f * gravity);

        verticalVelocity.y += gravity * Time.deltaTime;
        controller.Move(verticalVelocity * Time.deltaTime);
    }

    // UI buttons can call these methods for mobile controls.
    public void SetSprint(bool value) => sprinting = value;

    public void MoveFromMobile(Vector2 input)
    {
        if (controller == null) return;
        Vector3 direction = transform.TransformDirection(
            new Vector3(input.x, 0f, input.y));
        controller.Move(Vector3.ClampMagnitude(direction, 1f) *
                        (sprinting ? sprintSpeed : walkSpeed) * Time.deltaTime);
    }

    public void LookFromMobile(Vector2 delta)
    {
        if (playerCamera == null) return;
        transform.Rotate(Vector3.up * delta.x * lookSensitivity);
        pitch = Mathf.Clamp(pitch - delta.y * lookSensitivity,
                            -maxLookAngle, maxLookAngle);
        playerCamera.transform.localRotation = Quaternion.Euler(pitch, 0f, 0f);
    }
}