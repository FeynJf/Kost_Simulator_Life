using System;
using System.Globalization;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace KostSim
{
    public static class Pal
    {
        public static readonly Color Bg = new Color32(255, 240, 247, 255);
        public static readonly Color Pink = new Color32(255, 120, 175, 255);
        public static readonly Color PinkSoft = new Color32(255, 208, 228, 255);
        public static readonly Color Mint = new Color32(120, 220, 190, 255);
        public static readonly Color Sky = new Color32(125, 195, 255, 255);
        public static readonly Color Sun = new Color32(255, 208, 95, 255);
        public static readonly Color Lilac = new Color32(185, 150, 255, 255);
        public static readonly Color Ink = new Color32(62, 44, 88, 255);
        public static readonly Color Red = new Color32(255, 95, 110, 255);
        public static readonly Color Grey = new Color32(200, 190, 215, 255);
    }

    public static class Ui
    {
        static Font font; static Sprite round;
        public static Font Font { get { if (font == null) font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf"); return font; } }
        public static Sprite Round { get { if (round == null) round = MakeRound(64, 22); return round; } }

        static Sprite MakeRound(int s, int r)
        {
            var t = new Texture2D(s, s, TextureFormat.RGBA32, false) { filterMode = FilterMode.Bilinear };
            var px = new Color[s * s];
            for (int y = 0; y < s; y++)
                for (int x = 0; x < s; x++)
                {
                    float cx = Mathf.Clamp(x, r, s - 1 - r), cy = Mathf.Clamp(y, r, s - 1 - r);
                    float d = Vector2.Distance(new Vector2(x, y), new Vector2(cx, cy));
                    px[y * s + x] = new Color(1, 1, 1, Mathf.Clamp01(r - d + 0.5f));
                }
            t.SetPixels(px); t.Apply();
            return Sprite.Create(t, new Rect(0, 0, s, s), new Vector2(0.5f, 0.5f), 100f, 0, SpriteMeshType.FullRect, new Vector4(r, r, r, r));
        }

        public static string Rp(long v) => "Rp " + v.ToString("N0", CultureInfo.InvariantCulture).Replace(',', '.');

        public static Canvas NewCanvas(string name, int order)
        {
            var go = new GameObject(name); var c = go.AddComponent<Canvas>();
            c.renderMode = RenderMode.ScreenSpaceOverlay; c.sortingOrder = order;
            var sc = go.AddComponent<CanvasScaler>();
            sc.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize; sc.referenceResolution = new Vector2(1920, 1080); sc.matchWidthOrHeight = 0.5f;
            go.AddComponent<GraphicRaycaster>();
            if (UnityEngine.Object.FindFirstObjectByType<EventSystem>() == null)
            { var es = new GameObject("EventSystem"); es.AddComponent<EventSystem>(); es.AddComponent<StandaloneInputModule>(); }
            return c;
        }

        public static RectTransform Node(Transform parent, string name = "n")
        {
            var g = new GameObject(name, typeof(RectTransform)); var r = (RectTransform)g.transform; r.SetParent(parent, false); return r;
        }
        public static void Stretch(RectTransform r, float l = 0, float b = 0, float rr = 0, float t = 0)
        { r.anchorMin = Vector2.zero; r.anchorMax = Vector2.one; r.offsetMin = new Vector2(l, b); r.offsetMax = new Vector2(-rr, -t); }
        public static void Place(RectTransform r, Vector2 anchor, Vector2 pos, Vector2 size)
        { r.anchorMin = anchor; r.anchorMax = anchor; r.pivot = anchor; r.anchoredPosition = pos; r.sizeDelta = size; }
        public static void Clear(Transform t) { for (int i = t.childCount - 1; i >= 0; i--) UnityEngine.Object.Destroy(t.GetChild(i).gameObject); }

        public static Image Box(Transform p, Color c, bool rounded = true)
        {
            var r = Node(p, "box"); var i = r.gameObject.AddComponent<Image>(); i.color = c;
            if (rounded) { i.sprite = Round; i.type = Image.Type.Sliced; }
            return i;
        }
        public static Text Label(Transform p, string s, int size, Color c, TextAnchor a = TextAnchor.MiddleLeft, FontStyle st = FontStyle.Bold)
        {
            var r = Node(p, "txt"); var t = r.gameObject.AddComponent<Text>();
            t.font = Font; t.text = s; t.fontSize = size; t.color = c; t.alignment = a; t.fontStyle = st;
            t.horizontalOverflow = HorizontalWrapMode.Wrap; t.verticalOverflow = VerticalWrapMode.Overflow; t.raycastTarget = false; return t;
        }
        public static Button Btn(Transform p, string label, Color c, Action onClick, int fs = 30, bool dark = true)
        {
            var img = Box(p, c); var b = img.gameObject.AddComponent<Button>(); b.targetGraphic = img;
            var cs = b.colors; cs.highlightedColor = new Color(0.96f, 0.96f, 0.96f); cs.pressedColor = new Color(0.78f, 0.78f, 0.78f); b.colors = cs;
            var t = Label(img.transform, label, fs, dark ? Pal.Ink : Color.white, TextAnchor.MiddleCenter);
            Stretch(t.rectTransform, 8, 4, 8, 4); b.onClick.AddListener(() => onClick()); return b;
        }
        public static InputField Input(Transform p, string placeholder, bool password = false)
        {
            var img = Box(p, Color.white); var f = img.gameObject.AddComponent<InputField>();
            var txt = Label(img.transform, "", 32, Pal.Ink); Stretch(txt.rectTransform, 20, 6, 20, 6); txt.supportRichText = false;
            var ph = Label(img.transform, placeholder, 32, new Color(0.55f, 0.45f, 0.7f, 0.7f)); Stretch(ph.rectTransform, 20, 6, 20, 6); ph.fontStyle = FontStyle.Italic;
            f.textComponent = txt; f.placeholder = ph; f.targetGraphic = img;
            if (password) f.contentType = InputField.ContentType.Password;
            return f;
        }
        public static LayoutElement Size(GameObject g, float w = -1, float h = -1)
        {
            var l = g.GetComponent<LayoutElement>(); if (l == null) l = g.AddComponent<LayoutElement>();
            if (w >= 0) l.preferredWidth = w; if (h >= 0) l.preferredHeight = h; return l;
        }
        public static VerticalLayoutGroup VStack(RectTransform r, int pad = 20, float spacing = 14)
        {
            var v = r.gameObject.AddComponent<VerticalLayoutGroup>(); v.padding = new RectOffset(pad, pad, pad, pad); v.spacing = spacing;
            v.childControlWidth = true; v.childControlHeight = true; v.childForceExpandWidth = true; v.childForceExpandHeight = false; return v;
        }
        public static HorizontalLayoutGroup HStack(RectTransform r, int pad = 0, float spacing = 10)
        {
            var h = r.gameObject.AddComponent<HorizontalLayoutGroup>(); h.padding = new RectOffset(pad, pad, pad, pad); h.spacing = spacing;
            h.childControlWidth = true; h.childControlHeight = true; h.childForceExpandWidth = true; h.childForceExpandHeight = true; return h;
        }
        public static RectTransform Row(Transform parent, float h, int spacing = 10)
        { var r = Node(parent, "row"); Size(r.gameObject, -1, h); HStack(r, 0, spacing); return r; }

        public static RectTransform Scroll(Transform parent)
        {
            var root = Node(parent, "scroll"); Stretch(root);
            var sr = root.gameObject.AddComponent<ScrollRect>(); sr.horizontal = false; sr.scrollSensitivity = 40; sr.movementType = ScrollRect.MovementType.Elastic;
            var vp = Node(root, "vp"); Stretch(vp); vp.gameObject.AddComponent<Image>().color = new Color(1, 1, 1, 0.01f); vp.gameObject.AddComponent<RectMask2D>();
            var ct = Node(vp, "content"); ct.anchorMin = new Vector2(0, 1); ct.anchorMax = new Vector2(1, 1); ct.pivot = new Vector2(0.5f, 1); ct.offsetMin = Vector2.zero; ct.offsetMax = Vector2.zero;
            VStack(ct, 14, 12); ct.gameObject.AddComponent<ContentSizeFitter>().verticalFit = ContentSizeFitter.FitMode.PreferredSize;
            sr.viewport = vp; sr.content = ct; return ct;
        }

        public static bool PointerOverUI()
        {
            var es = EventSystem.current; if (es == null) return false;
            if (Input.touchCount > 0) return es.IsPointerOverGameObject(Input.GetTouch(0).fingerId);
            return es.IsPointerOverGameObject();
        }
    }
}
