using UnityEngine;

namespace KostSim
{
    /// Kamera isometrik ala SimCity: geser, zoom, putar. Mouse + touch.
    public class CityCameraController : MonoBehaviour
    {
        public Transform pivot; public Camera cam;
        public float panSpeed = 12f, zoomSpeed = 6f, rotSpeed = 90f;
        public Vector2 zoomRange = new Vector2(6, 40);
        public Vector2 bounds = new Vector2(30, 30);
        float dist = 18f, yaw = 45f, pitch = 50f;

        void LateUpdate()
        {
            Vector3 fwd = Quaternion.Euler(0, yaw, 0) * Vector3.forward, right = Quaternion.Euler(0, yaw, 0) * Vector3.right;
            Vector3 move = fwd * Input.GetAxisRaw("Vertical") + right * Input.GetAxisRaw("Horizontal");
            if (Input.GetMouseButton(2) || Input.GetMouseButton(1))
                move -= (right * Input.GetAxis("Mouse X") + fwd * Input.GetAxis("Mouse Y")) * 2f;
            if (Input.GetKey(KeyCode.Q)) yaw -= rotSpeed * Time.deltaTime;
            if (Input.GetKey(KeyCode.E)) yaw += rotSpeed * Time.deltaTime;
            dist -= Input.mouseScrollDelta.y * zoomSpeed;

            if (Input.touchCount == 1 && Input.GetTouch(0).phase == TouchPhase.Moved)
            { var d = Input.GetTouch(0).deltaPosition * 0.02f; move -= right * d.x + fwd * d.y; }
            else if (Input.touchCount == 2)
            {
                Touch a = Input.GetTouch(0), b = Input.GetTouch(1);
                float prev = ((a.position - a.deltaPosition) - (b.position - b.deltaPosition)).magnitude;
                dist -= (prev - (a.position - b.position).magnitude) * -0.02f;
                yaw += (a.deltaPosition.x + b.deltaPosition.x) * 0.1f;
            }

            dist = Mathf.Clamp(dist, zoomRange.x, zoomRange.y);
            var p = pivot.position + move * panSpeed * Time.deltaTime * (dist / 15f);
            p.x = Mathf.Clamp(p.x, -bounds.x, bounds.x); p.z = Mathf.Clamp(p.z, -bounds.y, bounds.y);
            pivot.position = p;
            cam.transform.rotation = Quaternion.Euler(pitch, yaw, 0);
            cam.transform.position = pivot.position - cam.transform.forward * dist;
        }
    }
}

