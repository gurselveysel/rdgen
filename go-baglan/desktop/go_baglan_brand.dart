// GO Bağlan arayüz bileşenleri.
// apply_brand.py bu dosyayı flutter/lib/desktop/widgets/ altına kopyalar.
// Masaüstü (Windows, macOS) ve Android aynı bileşenleri kullanır. Kimlik,
// parola, bağlanma ve durum bilgisi RustDesk'in mevcut modellerinden gelir.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class GoColors {
  static const ink = Color(0xFF20242D);
  static const muted = Color(0xFF505B6C);
  static const line = Color(0xFFD9DFE7);
  static const blue = Color(0xFF0056D2);
  static const ice = Color(0xFFEAF3FF);
  static const iceLine = Color(0xFFD3E3F8);
  static const red = Color(0xFFCD2227);
  static const ready = Color(0xFF2DB24A);
}

BoxDecoration goCardDecoration({bool tinted = false}) => BoxDecoration(
      color: tinted ? GoColors.ice : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: tinted ? GoColors.iceLine : GoColors.line),
    );

InputBorder goInputBorder({bool focused = false}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
          color: focused ? GoColors.blue : const Color(0xFFC4CDD9),
          width: focused ? 2 : 1),
    );

ButtonStyle goPrimaryButtonStyle() => ElevatedButton.styleFrom(
      backgroundColor: GoColors.blue,
      foregroundColor: Colors.white,
      elevation: 0,
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

/// Beyaz zeminli ürün başlığı: tek parça "GO Bağlan" görseli ve UzemGO logosu.
class GoBaglanHeader extends StatelessWidget {
  final bool compact;
  const GoBaglanHeader({super.key, this.compact = false});

  Widget _title(double h) => Semantics(
        header: true,
        label: 'GO Bağlan',
        child: Image.asset('assets/go-baglan-baslik.png',
            height: h, fit: BoxFit.contain, excludeFromSemantics: true),
      );

  Widget _subtitle(double size) => Text('UzemGO Uzaktan Destek',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: GoColors.ink, fontSize: size, fontWeight: FontWeight.w500));

  Widget _divider(double h) => Container(
      width: 1,
      height: h,
      color: GoColors.line,
      margin: const EdgeInsets.symmetric(horizontal: 14));

  Widget _parent(double h) => Image.asset('assets/uzemgo-logo.png',
      height: h, fit: BoxFit.contain, semanticLabel: 'UzemGO');

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(children: [
          Align(alignment: Alignment.centerRight, child: _parent(36)),
          const SizedBox(height: 8),
          Row(children: [
            _title(36),
            _divider(28),
            Flexible(child: _subtitle(15)),
          ]),
        ]),
      );
    }
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
      child: Row(children: [
        _title(44),
        _divider(30),
        Flexible(child: _subtitle(19)),
        const Spacer(),
        _parent(44),
      ]),
    );
  }
}

class GoCardTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const GoCardTitle({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: const TextStyle(
              color: GoColors.ink, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(subtitle,
          style: const TextStyle(color: GoColors.muted, fontSize: 14.5)),
    ]);
  }
}

/// "Bu cihaz" kartı. Gerçek kimlik ve tek kullanımlık parola ServerModel'den gelir.
class GoDeviceCard extends StatelessWidget {
  final String title;
  final Widget? trailingMenu;
  final VoidCallback? onEditPassword;
  final Widget? notice;
  const GoDeviceCard(
      {super.key,
      required this.title,
      this.trailingMenu,
      this.onEditPassword,
      this.notice});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        final showOneTime = model.approveMode != 'click' &&
            model.verificationMethod != kUsePermanentPassword;
        void copy(String value) {
          Clipboard.setData(ClipboardData(text: value.trim()));
          showToast(translate('Copied'));
        }

        return Container(
          decoration: goCardDecoration(tinted: true),
          padding: const EdgeInsets.fromLTRB(24, 20, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: GoCardTitle(
                      title: title,
                      subtitle:
                          'Destek almak için cihaz kimliğinizi paylaşın.'),
                ),
                if (trailingMenu != null) trailingMenu!,
              ]),
              if (notice != null) notice!,
              const SizedBox(height: 4),
              _GoInfoRow(
                label: 'Cihaz kimliği',
                value: model.serverId.text,
                large: true,
                actions: [
                  _GoIconAction(
                      icon: Icons.copy_outlined,
                      tooltip: 'Kimliği kopyala',
                      onPressed: () => copy(model.serverId.text)),
                ],
              ),
              const Divider(height: 1, color: GoColors.iceLine),
              _GoInfoRow(
                label: 'Tek kullanımlık parola',
                value: showOneTime ? model.serverPasswd.text : '-',
                actions: [
                  if (showOneTime)
                    _GoIconAction(
                        icon: Icons.refresh,
                        tooltip: 'Parolayı yenile',
                        onPressed: () => bind.mainUpdateTemporaryPassword()),
                  if (showOneTime)
                    _GoIconAction(
                        icon: Icons.copy_outlined,
                        tooltip: 'Parolayı kopyala',
                        onPressed: () => copy(model.serverPasswd.text)),
                  if (onEditPassword != null)
                    _GoIconAction(
                        icon: Icons.edit_outlined,
                        tooltip: translate('Change Password'),
                        onPressed: onEditPassword!),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _GoInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool large;
  final List<Widget> actions;
  const _GoInfoRow(
      {required this.label,
      required this.value,
      required this.actions,
      this.large = false});

  @override
  Widget build(BuildContext context) {
    final valueText = SelectableText(value,
        maxLines: 1,
        style: TextStyle(
            color: GoColors.ink,
            fontSize: large ? 22 : 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5));
    const labelStyle = TextStyle(color: GoColors.ink, fontSize: 15);
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 420) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: labelStyle.copyWith(color: GoColors.muted)),
            Row(children: [Expanded(child: valueText), ...actions]),
          ]),
        );
      }
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Row(children: [
          SizedBox(width: 170, child: Text(label, style: labelStyle)),
          Expanded(child: valueText),
          ...actions,
        ]),
      );
    });
  }
}

class _GoIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  const _GoIconAction(
      {required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22, color: GoColors.ink),
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }
}

/// "Bir cihaza bağlan" kartı. İçerik mevcut kimlik alanı ve bağlan düğmesidir.
class GoConnectCard extends StatelessWidget {
  final Widget field;
  final Widget? button;
  const GoConnectCard({super.key, required this.field, this.button});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: goCardDecoration(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const GoCardTitle(
              title: 'Bir cihaza bağlan',
              subtitle: 'Karşı cihazın kimliğini girin.'),
          const SizedBox(height: 16),
          field,
          if (button != null) ...[const SizedBox(height: 14), button!],
        ],
      ),
    );
  }
}

class GoBaglanRecentEmpty extends StatelessWidget {
  const GoBaglanRecentEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).textTheme.titleLarge?.color ?? GoColors.ink;
    final title = Text('Henüz bağlantı yok',
        style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w700));
    final body = Text('Bağlandığınız cihazlar burada görünür.',
        style: TextStyle(color: ink.withOpacity(0.72), fontSize: 15.5));
    return LayoutBuilder(builder: (context, c) {
      final showArt = c.maxHeight >= 120;
      final wide = c.maxWidth >= 520;
      final art = Image.asset('assets/cihazlar-uygulama.png',
          height: wide ? 170 : 110, fit: BoxFit.contain, excludeFromSemantics: true);
      final text = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [title, const SizedBox(height: 6), body]);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: wide
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  if (showArt) art,
                  if (showArt)
                    Container(
                        width: 1,
                        height: 120,
                        color: GoColors.line,
                        margin: const EdgeInsets.symmetric(horizontal: 36)),
                  Flexible(child: text),
                ])
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  if (showArt) art,
                  if (showArt) const SizedBox(height: 10),
                  text,
                ]),
        ),
      );
    });
  }
}

/// Masaüstü gezinme çubuğu ve beyaz başlıkla ana çerçeve.
class GoDesktopShell extends StatelessWidget {
  final Widget body;
  final Widget? notices;
  final VoidCallback onSettings;
  final ValueChanged<int> onPeerTab;
  const GoDesktopShell(
      {super.key,
      required this.body,
      required this.onSettings,
      required this.onPeerTab,
      this.notices});

  Widget _rail(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final ink = Theme.of(context).textTheme.titleLarge?.color ?? GoColors.ink;
    Widget item(IconData icon, String tip, VoidCallback onTap,
            {bool selected = false}) =>
        Tooltip(
          message: tip,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: selected ? GoColors.ice : Colors.transparent,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon,
                  size: 24, color: selected ? GoColors.blue : ink),
            ),
          ),
        ).paddingOnly(bottom: 14);
    return ChangeNotifierProvider.value(
      value: gFFI.peerTabModel,
      child: Consumer<PeerTabModel>(builder: (context, tabs, _) {
        final current = tabs.currentTab;
        return Container(
          width: 64,
          color: bg,
          padding: const EdgeInsets.only(top: 20, bottom: 16),
          child: Column(children: [
            item(Icons.home_outlined, 'Ana sayfa · Son bağlantılar',
                () => onPeerTab(0),
                selected: current == 0),
            item(Icons.devices_outlined, 'Yerel ağdaki cihazlar',
                () => onPeerTab(2),
                selected: current == 2),
            item(Icons.star_border, 'Favoriler', () => onPeerTab(1),
                selected: current == 1),
            const Spacer(),
            item(Icons.settings_outlined, translate('Settings'), onSettings),
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _rail(context),
        const VerticalDivider(width: 1, color: GoColors.line),
        Expanded(
          child: Column(children: [
            const GoBaglanHeader(),
            if (notices != null) notices!,
            Expanded(child: body),
          ]),
        ),
      ]),
    );
  }
}

/// Windows'ta kurulu değilken sağ altta gösterilen kurulum düğmesi.
class GoInstallButton extends StatelessWidget {
  final VoidCallback onPressed;
  const GoInstallButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.download_outlined, size: 20),
      label: const Text('Uygulamayı kur'),
      style: OutlinedButton.styleFrom(
        foregroundColor: GoColors.blue,
        side: const BorderSide(color: Color(0xFF98B5DD)),
        minimumSize: const Size(0, 42),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}

/// Android'de ekran paylaşımı kapalıyken kart içinde gösterilen not.
class GoAndroidShareNotice extends StatelessWidget {
  const GoAndroidShareNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        if (model.isStart) return const SizedBox(height: 8);
        return Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6, right: 8),
          child: Text(
              'Destek görevlisinin bağlanabilmesi için alttaki “${translate('Share screen')}” sekmesinden hizmeti başlatın.',
              style: const TextStyle(color: GoColors.blue, fontSize: 13.5)),
        );
      }),
    );
  }
}

/// Android alt durum satırı.
class GoMobileStatus extends StatelessWidget {
  const GoMobileStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        final s = model.connectStatus;
        final color = s == 1
            ? GoColors.ready
            : (s == 0 ? const Color(0xFFE6A700) : GoColors.red);
        final text = s == 1
            ? translate('Ready')
            : (s == 0
                ? translate('connecting_status')
                : translate('not_ready_status'));
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(children: [
            Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Flexible(
                child: Text(text,
                    style:
                        const TextStyle(color: GoColors.ink, fontSize: 15))),
          ]),
        );
      }),
    );
  }
}
