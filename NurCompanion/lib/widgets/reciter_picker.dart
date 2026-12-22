import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/audio_download_service.dart';
import '../services/reciter_settings.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);

// ===================================================================
// ICONS
// To change an svg, edit the path on that line. Without an svg path,
// the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _checkIcon =
    _AppIcon(Icons.check, svg: 'assets/icons/check.svg');

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(_AppIcon icon, {required double size, required Color color}) {
  final svg = icon.svg;
  if (svg == null) {
    return Icon(icon.fallback, size: size, color: color);
  }
  return SvgPicture.asset(
    svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

Future<void> showReciterPicker(BuildContext context) {
  final selected = ReciterSettings.instance.folder.value;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              'Choose reciter',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _teal,
                fontFamily: 'Inter',
              ),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                for (final r in ReciterSettings.reciters)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          if (r.folder == selected) {
                            Navigator.pop(sheetContext);
                            return;
                          }
                          if (AudioDownloadService.instance.isAnyDownloading) {
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(const SnackBar(
                                content: Text(
                                    'Wait for the download to finish, or cancel it, before changing the reciter.'),
                              ));
                            return;
                          }
                          await ReciterSettings.instance.select(r.folder);
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                        },
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: r.folder == selected
                                  ? _teal
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _textDark,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                              if (r.folder == selected) ...[
                                const SizedBox(width: 12),
                                _iconWidget(_checkIcon, size: 24, color: _teal),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}