"""Generate Play Store feature graphic (1024x500) and framed phone/tablet screenshots
for BoxWise using real emulator captures + Headless Chrome HTML rendering.
"""
import subprocess
import base64
from pathlib import Path

ROOT = Path(r"D:\claude_project\boxwise")
STORE = ROOT / "store-assets"
RAW = STORE / "raw"
PHONE_OUT = STORE / "screenshots" / "phone"
TAB7_OUT = STORE / "screenshots" / "tablet7"
TAB10_OUT = STORE / "screenshots" / "tablet10"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

for d in (PHONE_OUT, TAB7_OUT, TAB10_OUT):
    d.mkdir(parents=True, exist_ok=True)


def b64_img(path: Path) -> str:
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def render_html(html: str, out_png: Path, width: int, height: int):
    tmp_html = STORE / "_render_tmp.html"
    tmp_html.write_text(html, encoding="utf-8")
    subprocess.run(
        [
            CHROME,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            f"--window-size={width},{height}",
            f"--screenshot={out_png}",
            tmp_html.as_uri(),
        ],
        check=True,
        capture_output=True,
    )
    tmp_html.unlink(missing_ok=True)


def build_feature_graphic(shot_b64: str):
    html = f"""<!doctype html>
<html>
<head><meta charset="utf-8"><style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: 1024px; height: 500px; overflow: hidden;
    background: linear-gradient(135deg, #0A3543 0%, #114B5F 62%, #0A2342 100%);
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
    display: flex; align-items: center; justify-content: space-between;
    padding: 44px 64px; color: #FAF6EE;
  }}
  .left {{ max-width: 560px; }}
  .badge {{
    display: inline-block; padding: 6px 14px; border-radius: 999px;
    background: #E8A33D; color: #3A2A0A; font-size: 13px; font-weight: 800;
    letter-spacing: 0.8px; text-transform: uppercase; margin-bottom: 18px;
  }}
  h1 {{ font-size: 54px; line-height: 1.06; font-weight: 800; letter-spacing: -1px; margin-bottom: 14px; }}
  h1 span {{ color: #E8A33D; }}
  p {{ font-size: 20px; line-height: 1.4; color: #DCE6EB; margin-bottom: 22px; }}
  .pills {{ display: flex; gap: 10px; flex-wrap: wrap; }}
  .pill {{
    background: rgba(255,255,255,0.10); border: 1px solid rgba(255,255,255,0.2); padding: 8px 14px;
    border-radius: 10px; font-size: 14px; font-weight: 600; color: #FAF6EE;
  }}
  .phone {{
    width: 246px; height: 430px; background: #0A2342; border-radius: 30px;
    padding: 10px; box-shadow: 0 24px 48px rgba(0,0,0,0.42);
    border: 2px solid #E8A33D; transform: rotate(-3deg);
  }}
  .phone img {{ width: 100%; height: 100%; object-fit: cover; border-radius: 22px; }}
</style></head>
<body>
  <div class="left">
    <div class="badge">Smart Moving &amp; Box Tracker</div>
    <h1>Box<span>Wise</span></h1>
    <p>Snap a box before you seal it. Search &amp; find what's inside any box in seconds.</p>
    <div class="pills">
      <div class="pill">On-Device ML Labels</div>
      <div class="pill">Instant Search</div>
      <div class="pill">Move-Day Mode</div>
      <div class="pill">100% Offline</div>
    </div>
  </div>
  <div class="phone"><img src="{shot_b64}" /></div>
</body>
</html>"""
    render_html(html, STORE / "play_feature_1024x500.png", 1024, 500)


def build_framed_shot(shot_b64: str, title: str, subtitle: str, badge: str, bg_grad: str, dark_text: bool, out_path: Path, width: int, height: int):
    pad_top = int(height * 0.05)
    h1_size = int(width * 0.066)
    sub_size = int(width * 0.031)
    phone_w = int(width * 0.72)
    phone_h = int(height * 0.68)
    radius = int(phone_w * 0.085)
    fg = "#1F2A33" if dark_text else "#FAF6EE"
    sub_fg = "#4D5B66" if dark_text else "#DCE6EB"
    html = f"""<!doctype html>
<html>
<head><meta charset="utf-8"><style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: {width}px; height: {height}px; overflow: hidden;
    background: {bg_grad};
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
    display: flex; flex-direction: column; align-items: center;
    padding: {pad_top}px 48px 0; text-align: center; color: {fg};
  }}
  .badge {{
    display: inline-block; padding: 8px 18px; border-radius: 999px;
    background: #E8A33D; color: #3A2A0A; font-size: {int(width*0.022)}px;
    font-weight: 800; letter-spacing: 1px; text-transform: uppercase; margin-bottom: 18px;
  }}
  h1 {{ font-size: {h1_size}px; line-height: 1.1; font-weight: 800; letter-spacing: -1px; margin-bottom: 12px; }}
  p {{ font-size: {sub_size}px; line-height: 1.35; color: {sub_fg}; max-width: 85%; margin-bottom: 36px; }}
  .frame {{
    width: {phone_w}px; height: {phone_h}px; background: #0A2342;
    border-radius: {radius}px; padding: 14px;
    box-shadow: 0 28px 60px rgba(10,35,66,0.32);
    border: 3px solid rgba(232,163,61,0.55);
  }}
  .frame img {{
    width: 100%; height: 100%; object-fit: cover; object-position: top;
    border-radius: {int(radius * 0.78)}px; background: #fff;
  }}
</style></head>
<body>
  <div class="badge">{badge}</div>
  <h1>{title}</h1>
  <p>{subtitle}</p>
  <div class="frame"><img src="{shot_b64}" /></div>
</body>
</html>"""
    render_html(html, out_path, width, height)


def main():
    cards = [
        ("01_move_dashboard.png", "Every Room, Cleanly Organized", "Track rooms, box counts & unpacking progress at a glance.", "Move Dashboard", "linear-gradient(180deg, #0A3543 0%, #114B5F 100%)", False),
        ("02_search_hit.png", "Find Any Item in Seconds", "Search coffee, cables, or box numbers—100% offline.", "Instant Search", "linear-gradient(180deg, #FAF6EE 0%, #EFE9DC 100%)", True),
        ("03_room_grid.png", "Visual Box Photo Album", "Auto-numbered boxes per room with thumbnail previews.", "Room Browser", "linear-gradient(180deg, #EFE9DC 0%, #FAF6EE 100%)", True),
        ("04_box_detail.png", "Know What's Inside Every Box", "Pinch-to-zoom photos, status & editable item chips.", "Box Detail", "linear-gradient(180deg, #FAF6EE 0%, #DCE6EB 100%)", True),
        ("05_add_box.png", "Snap Before You Seal It", "On-device ML Kit suggests item labels from your photo.", "Smart Labeling", "linear-gradient(180deg, #DCE6EB 0%, #FAF6EE 100%)", True),
        ("06_move_day.png", "Stress-Free Moving Day", "Check boxes off room by room as you load & unload.", "Move-Day Mode", "linear-gradient(180deg, #114B5F 0%, #0A2342 100%)", False),
        ("07_checklist.png", "Stay Ahead of Moving Week", "Built-in pre-move checklist for utilities, keys & movers.", "Pre-Move Checklist", "linear-gradient(180deg, #FAF6EE 0%, #EFE9DC 100%)", True),
    ]

    first_shot = b64_img(RAW / "04_box_detail.png")
    build_feature_graphic(first_shot)
    print("Built play_feature_1024x500.png")

    for idx, (fname, title, sub, badge, bg, dark_text) in enumerate(cards, 1):
        img_b64 = b64_img(RAW / fname)
        build_framed_shot(img_b64, title, sub, badge, bg, dark_text, PHONE_OUT / f"{idx:02d}_{fname}", 1080, 1920)
        if idx <= 4:
            build_framed_shot(img_b64, title, sub, badge, bg, dark_text, TAB7_OUT / f"{idx:02d}_{fname}", 1200, 1920)
            build_framed_shot(img_b64, title, sub, badge, bg, dark_text, TAB10_OUT / f"{idx:02d}_{fname}", 1600, 2560)
        print(f"Framed {fname}")


if __name__ == "__main__":
    main()
