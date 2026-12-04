"""GO Bağlan arayüzünü RustDesk kaynak ağacına uygular.

Kullanım: python3 apply_brand.py {windows,macos,android} [--source DIZIN]

Masaüstünde (Windows, macOS) ana ekran GO Bağlan düzenine geçer: beyaz başlık,
"Bu cihaz" ve "Bir cihaza bağlan" kartları, son bağlantılar ve durum satırı.
Android'de bağlantı sayfası aynı kartları dikey yerleşimde gösterir.
Kimlik, parola, bağlanma, oturum ve ayar işlevleri RustDesk'in mevcut
kodundan gelir; bu betik yalnızca yerleşimi ve metinleri değiştirir.
"""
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
    "Your Device": "Bu cihaz",
    "desk_tip": "Destek almak için cihaz kimliğinizi paylaşın.",
    "Control Remote Desktop": "Bir cihaza bağlan",
    "Enter Remote ID": "Cihaz kimliği",
    "Remote ID": "Cihaz kimliği",
    "empty_recent_tip": "Henüz bağlantı yok.\\nBağlandığınız cihazlar burada görünür.",
    "Recent sessions": "Son bağlantılar",
    "install_tip": "Bazı Windows yönetici pencerelerinde destek verebilmek için GO Bağlan’ı bu cihaza kurun.",
}


class PatchError(ValueError):
    pass


def replace_once(content, old, new, filename):
    if new in content:
        return content
    if content.count(old) != 1:
        raise PatchError(f"{filename}: beklenen tek eşleşme bulunamadı: {old[:90]!r} ({content.count(old)})")
    return content.replace(old, new, 1)


def with_import(text):
    return text if IMPORT in text else IMPORT + text


def patch(path, pairs):
    text = path.read_text(encoding="utf-8")
    for item in pairs:
        old, new = item[0], item[1]
        optional = len(item) > 2 and item[2]
        if optional and old not in text:
            # İş akışındaki tema adımı bu bölümü zaten değiştirmiş olabilir.
            continue
        text = replace_once(text, old, new, path.name)
    path.write_text(with_import(text), encoding="utf-8")


# ---------------------------------------------------------------- masaüstü

DESKTOP_HOME = [
    (
        "    final isIncomingOnly = bind.isIncomingOnly();\n    return _buildBlock(\n        child: Row(",
        "    final isIncomingOnly = bind.isIncomingOnly();\n"
        "    if (!isIncomingOnly) return _buildBlock(child: goBuildHome(context));\n"
        "    return _buildBlock(\n        child: Row(",
    ),
    (
        "  Widget _buildBlock({required Widget child}) {",
        """  Widget goBuildHome(BuildContext context) {
    final isOutgoingOnly = bind.isOutgoingOnly();
    final needsInstall = isWindows &&
        !bind.isDisableInstallation() &&
        !bind.mainIsInstalled();
    return GoDesktopShell(
      onSettings: () => DesktopTabPage.onAddSetting(),
      onPeerTab: (i) => gFFI.peerTabModel.setCurrentTab(i),
      notices: needsInstall
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(() => buildHelpCards(stateGlobal.updateUrl.value))),
      body: ConnectionPage(
        goDeviceCard: isOutgoingOnly
            ? const SizedBox.shrink()
            : GoDeviceCard(
                title: translate('Your Desktop'),
                trailingMenu: buildPopupMenu(context),
                notice: buildPresetPasswordWarning(),
                onEditPassword: bind.isDisableSettings()
                    ? null
                    : () => DesktopSettingPage.switch2page(
                        SettingsTabKey.safety),
              ),
        goFooter: needsInstall
            ? GoInstallButton(onPressed: () async {
                await rustDeskWinManager.closeAllSubWindows();
                bind.mainGotoInstall();
              })
            : null,
      ),
    );
  }

  Widget _buildBlock({required Widget child}) {""",
    ),
    (
        "                  Color.fromARGB(255, 226, 66, 188),\n                  Color.fromARGB(255, 244, 114, 124),",
        "                  Color(0xFF0056D2),\n                  Color(0xFF2F7BEA),",
        True,
    ),
]

DESKTOP_CONNECTION = [
    (
        "  const ConnectionPage({Key? key}) : super(key: key);",
        "  const ConnectionPage({Key? key, this.goDeviceCard, this.goFooter})\n"
        "      : super(key: key);\n  final Widget? goDeviceCard;\n  final Widget? goFooter;",
    ),
    (
        "  final _menuOpen = false.obs;\n",
        "  final _menuOpen = false.obs;\n\n  bool get _go => widget.goDeviceCard != null;\n",
    ),
    (
        "  Widget build(BuildContext context) {\n    final isOutgoingOnly = bind.isOutgoingOnly();\n    return Column(",
        "  Widget build(BuildContext context) {\n    if (_go) return _buildGoLayout(context);\n"
        "    final isOutgoingOnly = bind.isOutgoingOnly();\n    return Column(",
    ),
    (
        "  /// Callback for the connect button.\n  /// Connects to the selected peer.\n  void onConnect(",
        """  Widget _buildGoLayout(BuildContext context) {
    final connect = GoConnectCard(field: _buildRemoteIDTextField(context));
    final device = widget.goDeviceCard!;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
        child: LayoutBuilder(builder: (context, c) {
          if (c.maxWidth >= 780) {
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 53, child: device),
              const SizedBox(width: 20),
              Expanded(flex: 47, child: connect),
            ]);
          }
          return Column(children: [device, const SizedBox(height: 14), connect]);
        }),
      ),
      const SizedBox(height: 10),
      Expanded(
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: PeerTabPage())),
      const Divider(height: 1),
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 24, 8),
        child: Row(children: [
          if (!bind.isOutgoingOnly())
            const Expanded(child: OnlineStatusWidget())
          else
            const Spacer(),
          if (widget.goFooter != null) widget.goFooter!,
        ]),
      ),
    ]);
  }

  /// Callback for the connect button.
  /// Connects to the selected peer.
  void onConnect(""",
    ),
    (
        "      width: 320 + 20 * 2,\n      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),\n      decoration: BoxDecoration(",
        "      width: _go ? null : 320 + 20 * 2,\n"
        "      padding: _go ? EdgeInsets.zero : const EdgeInsets.fromLTRB(20, 24, 20, 22),\n"
        "      decoration: _go ? null : BoxDecoration(",
    ),
    (
        "            getConnectionPageTitle(context, false).marginOnly(bottom: 15),",
        "            if (!_go)\n              getConnectionPageTitle(context, false).marginOnly(bottom: 15),",
    ),
    (
        "                          style: const TextStyle(\n                            fontFamily: 'WorkSans',\n                            fontSize: 22,",
        "                          style: TextStyle(\n                            fontFamily: 'WorkSans',\n"
        "                            color: _go ? GoColors.ink : null,\n                            fontSize: _go ? 19 : 22,",
    ),
    (
        "                          decoration: InputDecoration(\n                              filled: false,\n                              counterText: '',",
        "                          decoration: InputDecoration(\n                              filled: _go,\n"
        "                              fillColor: _go ? Colors.white : null,\n"
        "                              border: _go ? goInputBorder() : null,\n"
        "                              enabledBorder: _go ? goInputBorder() : null,\n"
        "                              focusedBorder: _go ? goInputBorder(focused: true) : null,\n"
        "                              counterText: '',",
    ),
    (
        """                SizedBox(
                  height: 28.0,
                  child: ElevatedButton(
                    onPressed: () {
                      onConnect();
                    },
                    child: Text(translate("Connect")),
                  ),
                ),""",
        """                if (_go)
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        style: goPrimaryButtonStyle(),
                        onPressed: () {
                          onConnect();
                        },
                        child: const Text('Bağlan'),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 28.0,
                    child: ElevatedButton(
                      onPressed: () {
                        onConnect();
                      },
                      child: Text(translate("Connect")),
                    ),
                  ),""",
    ),
    (
        "                  height: 28.0,\n                  width: 28.0,",
        "                  height: _go ? 46.0 : 28.0,\n                  width: _go ? 46.0 : 28.0,",
    ),
    (
        "    return Container(\n        constraints: const BoxConstraints(maxWidth: 600), child: w);",
        "    if (_go) return w;\n    return Container(\n        constraints: const BoxConstraints(maxWidth: 600), child: w);",
    ),
]

# ----------------------------------------------------------------- android

MOBILE_CONNECTION = [
    (
        "            Obx(() => _buildUpdateUI(stateGlobal.updateUrl.value)),\n          _buildRemoteIDTextField(),\n        ])),",
        """            Obx(() => _buildUpdateUI(stateGlobal.updateUrl.value)),
          const GoBaglanHeader(compact: true),
          const SizedBox(height: 6),
          GoDeviceCard(
            title: translate('Your Device'),
            notice: isAndroid ? const GoAndroidShareNotice() : null,
          ),
          const SizedBox(height: 14),
          GoConnectCard(
            field: _buildRemoteIDTextField(),
            button: SizedBox(
              height: 50,
              child: ElevatedButton(
                style: goPrimaryButtonStyle(),
                onPressed: onConnect,
                child: const Text('Bağlan'),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ])),""",
    ),
    (
        "        SliverFillRemaining(\n          hasScrollBody: true,\n          child: PeerTabPage(),\n        )\n      ],",
        "        SliverFillRemaining(\n          hasScrollBody: true,\n          child: PeerTabPage(),\n        ),\n"
        "        const SliverToBoxAdapter(child: GoMobileStatus()),\n      ],",
    ),
]

PEERS_EMPTY = (
    "gFFI.peerTabModel.setCurrentTabCachedPeers([]);\n          return Center(",
    """gFFI.peerTabModel.setCurrentTabCachedPeers([]);
          if (widget.peers.loadEvent == LoadEvent.recent) {
            return const GoBaglanRecentEmpty();
          }
          return Center(""",
)


TITLE_COMMON = [(
    "String getWindowName({WindowType? overrideType}) {\n  final name = bind.mainGetAppNameSync();",
    "String getWindowName({WindowType? overrideType}) {\n  const name = 'GO Bağlan';",
)]

TITLE_MOBILE = [(
    "    return Text(bind.mainGetAppNameSync());\n  }\n}",
    "    return const Text('GO Bağlan');\n  }\n}",
)]


def patch_plain(path, pairs):
    text = path.read_text(encoding="utf-8")
    for old, new in pairs:
        text = replace_once(text, old, new, path.name)
    path.write_text(text, encoding="utf-8")


def patch_translations(lang, platform):
    text = lang.read_text(encoding="utf-8")
    messages = dict(COPY_TR)
    if platform == "macos":
        messages["Your Desktop"] = "Bu Mac"
    for key, value in messages.items():
        pattern = r'(\("' + re.escape(key) + r'",\s*)"(?:\\.|[^"\\])*"(\),)'
        encoded = json.dumps(value, ensure_ascii=False).replace("\\\\n", "\\n")
        text, count = re.subn(pattern, lambda m: m[1] + encoded + m[2], text)
        if count != 1:
            raise PatchError(f"Türkçe metin bulunamadı ya da birden fazla: {key}")
    lang.write_text(text, encoding="utf-8")


def install(root, platform):
    root = Path(root)
    patch(root / "flutter/lib/common/widgets/peers_view.dart", [PEERS_EMPTY])
    if platform in ("windows", "macos"):
        patch(root / "flutter/lib/desktop/pages/desktop_home_page.dart", DESKTOP_HOME)
        patch(root / "flutter/lib/desktop/pages/connection_page.dart", DESKTOP_CONNECTION)
    else:
        patch(root / "flutter/lib/mobile/pages/connection_page.dart", MOBILE_CONNECTION)
    patch_translations(root / "src/lang/tr.rs", platform)
    # Program adi her yerde "GOBaglan" (kurulum, servis, ayar klasoru);
    # pencere ve ust cubuk basliginda gorunen ad "GO Bağlan".
    patch_plain(root / "flutter/lib/common.dart", TITLE_COMMON)
    if platform == "android":
        patch_plain(root / "flutter/lib/mobile/pages/home_page.dart", TITLE_MOBILE)

    copies = {
        "go-baglan-baslik.png": ["flutter/assets/go-baglan-baslik.png"],
        "uzemgo-logo.png": ["flutter/assets/uzemgo-logo.png"],
        "cihazlar-uygulama.png": ["flutter/assets/cihazlar-uygulama.png"],
    }
    if platform in ("windows", "macos"):
        copies["go-48.png"] = ["flutter/assets/icon.png"]
        copies["go-uygulama-256.png"] = ["res/icon.png"]
    if platform == "windows":
        copies["go-uygulama.ico"] = ["res/icon.ico", "flutter/windows/runner/resources/app_icon.ico"]
        copies["go-uygulama-tray.ico"] = ["res/tray-icon.ico"]
    for name, targets in copies.items():
        for target in targets:
            shutil.copyfile(ASSETS / name, root / target)
    shutil.copyfile(BRAND / "desktop/go_baglan_brand.dart",
                    root / "flutter/lib/desktop/widgets/go_baglan_brand.dart")

    icons = root / "flutter/macos/Runner/Assets.xcassets/AppIcon.appiconset"
    # macOS simgeleri iş akışının "icon stuff" adımında res/icon.png'den üretilir.
    # Kaynak ağacında asset kataloğu varsa burada da güncellenir.
    if platform == "macos" and (icons / "Contents.json").exists():
        entries = json.loads((icons / "Contents.json").read_text(encoding="utf-8"))["images"]
        for entry in entries:
            if not entry.get("filename"):
                continue
            points = float(entry["size"].split("x")[0])
            pixels = round(points * int(entry["scale"].removesuffix("x")))
            subprocess.run(["sips", "-z", str(pixels), str(pixels), str(ASSETS / "go-uygulama-256.png"),
                            "--out", str(icons / entry["filename"])], check=True, capture_output=True)


if __name__ == "__main__":
    for stream in (__import__("sys").stdout, __import__("sys").stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=["windows", "macos", "android"])
    parser.add_argument("--source", type=Path, default=Path.cwd())
    args = parser.parse_args()
    install(args.source.resolve(), args.platform)
    print(f"GO Baglan UI applied: {args.platform}")
