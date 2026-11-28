"""Install the GO Bağlan presentation resources into a checked-out RustDesk tree."""
import argparse
import json
import re
import shutil
import subprocess
from pathlib import Path


BRAND = Path(__file__).resolve().parents[1]
ASSETS = BRAND / "assets"
IMPORT = "import 'package:flutter_hbb/desktop/widgets/go_baglan_brand.dart';\n"
COPY_TR = {
    "Your Desktop": "Bu cihaz",
    "desk_tip": "Destek almak için cihaz kimliğinizi UzemGO destek görevlisine iletin.",
    "Control Remote Desktop": "Bir cihaza bağlan",
    "Enter Remote ID": "Karşı cihazın kimliği",
    "empty_recent_tip": "Henüz bağlantı yok.\\nBağlandığınız cihazlar burada görünür.",
    "Recent sessions": "Son bağlantılar",
    "install_tip": "Bazı Windows yönetici pencerelerinde destek verebilmek için GO Bağlan’ı bu cihaza kurun.",
}


def replace_once(content, old, new, filename):
    if new in content:
        return content
    if content.count(old) != 1:
        raise ValueError(f"Expected one matching UI element in {filename}: {old!r}")
    return content.replace(old, new, 1)


def widget_source(path, old, new):
    text = path.read_text(encoding="utf-8")
    text = replace_once(text, old, new, path)
    return text if IMPORT in text else IMPORT + text


def install(root, platform):
    home = root / "flutter/lib/desktop/pages/desktop_home_page.dart"
    peers = root / "flutter/lib/common/widgets/peers_view.dart"
    lang = root / "src/lang/tr.rs"
    home_text = widget_source(home, "child: loadLogo(),", "child: const GoBaglanHeader(),")
    cache = "gFFI.peerTabModel.setCurrentTabCachedPeers([]);"
    peers_text = widget_source(peers, cache + "\n          return Center(", cache + """
          if (widget.peers.loadEvent == LoadEvent.recent) {
            return const GoBaglanRecentEmpty();
          }
          return Center(""")
    lang_text = lang.read_text(encoding="utf-8")
    messages = dict(COPY_TR)
    if platform == "macos":
        messages["Your Desktop"] = "Bu Mac"
    for key, value in messages.items():
        pattern = r'(\("' + re.escape(key) + r'",\s*)"(?:\\.|[^"\\])*"(\),)'
        lang_text, count = re.subn(pattern, lambda m: m[1] + json.dumps(value, ensure_ascii=False).replace("\\\\n", "\\n") + m[2], lang_text)
        if count != 1:
            raise ValueError(f"Missing or ambiguous Turkish message: {key}")

    copies = {
        "go-baglan-baslik.png": ["flutter/assets/go-baglan-baslik.png"],
        "cihazlar-uygulama.png": ["flutter/assets/cihazlar-uygulama.png"],
        "go-48.png": ["flutter/assets/icon.png"],
        "go-256.png": ["res/icon.png"],
    }
    if platform == "windows":
        copies.update({
            "go-baglan.ico": ["res/icon.ico", "flutter/windows/runner/resources/app_icon.ico"],
            "go-tray.ico": ["res/tray-icon.ico"],
        })
    for name, targets in copies.items():
        for target in targets:
            shutil.copyfile(ASSETS / name, root / target)
    shutil.copyfile(BRAND / "desktop/go_baglan_brand.dart",
                    root / "flutter/lib/desktop/widgets/go_baglan_brand.dart")
    if platform == "macos":
        icons = root / "flutter/macos/Runner/Assets.xcassets/AppIcon.appiconset"
        entries = json.loads((icons / "Contents.json").read_text(encoding="utf-8"))["images"]
        for entry in entries:
            if not entry.get("filename"):
                continue
            points = float(entry["size"].split("x")[0])
            pixels = round(points * int(entry["scale"].removesuffix("x")))
            subprocess.run(["sips", "-z", str(pixels), str(pixels), str(ASSETS / "go-256.png"),
                            "--out", str(icons / entry["filename"])], check=True, capture_output=True)
    for path, text in [(home, home_text), (peers, peers_text), (lang, lang_text)]:
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=["windows", "macos"])
    parser.add_argument("--source", type=Path, default=Path.cwd())
    args = parser.parse_args()
    install(args.source.resolve(), args.platform)

