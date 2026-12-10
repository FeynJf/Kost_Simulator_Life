using UnityEngine;

namespace KostSim
{
    /// Kamera isometrik ala SimCity: geser (WASD / drag), zoom (scroll / pinch), putar (Q-E / dua jari).
    public class CityCamera : MonoBehaviour
    {
        public static bool Block;
        public Transform pivot; public Camera cam;
        public float panSpeed = 14f, rotSpeed = 90f; public Vector2 zoomRange = new Vector2(6, 45);
        float dist = 20f, yaw = 25f, pitch = 48f; Vector2 lastMouse;

        void LateUpdate()
        {
            if (pivot == null || cam == null) return;
            Vector3 fwd = Quaternion.Euler(0, yaw, 0) * Vector3.forward, right = Quaternion.Euler(0, yaw, 0) * Vector3.right; Vector3 move = Vector3.zero;
            if (!Block)
            {
                bool ui = Ui.PointerOverUI();
                move += fwd * Input.GetAxisRaw("Vertical") + right * Input.GetAxisRaw("Horizontal");
                if (Input.GetKey(KeyCode.Q)) yaw -= rotSpeed * Time.deltaTime; if (Input.GetKey(KeyCode.E)) yaw += rotSpeed * Time.deltaTime;
                if (!ui)
                {
                    dist -= Input.mouseScrollDelta.y * 2f;
                    if (Input.GetMouseButton(0) && Input.touchCount == 0) { var d = (Vector2)Input.mousePosition - lastMouse; if (Input.GetMouseButtonDown(0)) d = Vector2.zero; move -= (right * d.x + fwd * d.y) * .05f; }
                    if (Input.GetMouseButton(1)) yaw += (Input.mousePosition.x - lastMouse.x) * .2f;
                    if (Input.touchCount == 1 && Input.GetTouch(0).phase == TouchPhase.Moved) { var d = Input.GetTouch(0).deltaPosition; move -= (right * d.x + fwd * d.y) * .03f; }
                    else if (Input.touchCount == 2)
                    {
                        Touch a = Input.GetTouch(0), b = Input.GetTouch(1);
                        float prev = ((a.position - a.deltaPosition) - (b.position - b.deltaPosition)).magnitude, cur = (a.position - b.position).magnitude;
                        dist -= (cur - prev) * .05f; yaw += (a.deltaPosition.x + b.deltaPosition.x) * .08f;
                    }
                }
            }
            lastMouse = Input.mousePosition;
            dist = Mathf.Clamp(dist, zoomRange.x, zoomRange.y);
            var p = pivot.position + move * panSpeed * Time.deltaTime * (dist / 15f); p.x = Mathf.Clamp(p.x, -40, 40); p.z = Mathf.Clamp(p.z, -45, 25); pivot.position = p;
            cam.transform.rotation = Quaternion.Euler(pitch, yaw, 0); cam.transform.position = pivot.position - cam.transform.forward * dist;
        }
        public void Focus(Vector3 p) { pivot.position = p; }
    }
}
