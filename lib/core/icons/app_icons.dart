import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const Map<String,String> _i={
'home':'<path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V21h5v-6h4v6h5V9.5"/>',
'library':'<rect x="3" y="4" width="5" height="16" rx="1.5"/><rect x="10" y="4" width="5" height="16" rx="1.5"/><path d="M17.5 5l3.5 14"/>',
'search':'<circle cx="11" cy="11" r="7"/><path d="m20 20-3.8-3.8"/>',
'download':'<path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M4 20h16"/>',
'stats':'<path d="M4 20V9"/><path d="M10 20V4"/><path d="M16 20v-8"/><path d="M22 20H2"/>',
'settings':'<circle cx="12" cy="12" r="3.2"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>',
'car':'<path d="M4 16v-4l2-5h12l2 5v4"/><path d="M4 16h16"/><circle cx="7.5" cy="17.5" r="1.6"/><circle cx="16.5" cy="17.5" r="1.6"/>',
'bell':'<path d="M6 9a6 6 0 0 1 12 0c0 5 2 6 2 6H4s2-1 2-6"/><path d="M10 19a2 2 0 0 0 4 0"/>',
'play':'<path d="M7 4.5v15l13-7.5z"/>',
'pause':'<rect x="6" y="4.5" width="4" height="15" rx="1.5"/><rect x="14" y="4.5" width="4" height="15" rx="1.5"/>',
'next':'<path d="M5 4.5v15l10-7.5z"/><path d="M18 4.5v15"/>',
'prev':'<path d="M19 4.5v15L9 12z"/><path d="M6 4.5v15"/>',
'shuffle':'<path d="M3 6h4l10 12h4"/><path d="M3 18h4l3-3.5"/><path d="M14 6h7"/><path d="m18 3 3 3-3 3"/><path d="m18 15 3 3-3 3"/>',
'repeat':'<path d="M4 12V9a3 3 0 0 1 3-3h13"/><path d="m17 3 3 3-3 3"/><path d="M20 12v3a3 3 0 0 1-3 3H4"/><path d="m7 21-3-3 3-3"/>',
'repeatOne':'<path d="M4 12V9a3 3 0 0 1 3-3h13"/><path d="m17 3 3 3-3 3"/><path d="M20 12v3a3 3 0 0 1-3 3H4"/><path d="m7 21-3-3 3-3"/><path d="M12 10v4"/>',
'heart':'<path d="M12 20s-7.5-4.6-9.3-9A5.4 5.4 0 0 1 12 6.6 5.4 5.4 0 0 1 21.3 11c-1.8 4.4-9.3 9-9.3 9z"/>',
'eq':'<path d="M4 8h10M18 8h2M4 16h4M12 16h8"/><circle cx="16" cy="8" r="2.2"/><circle cx="10" cy="16" r="2.2"/>',
'sleep':'<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/>',
'queue':'<path d="M4 6h12M4 11h12M4 16h7"/><path d="M18 13v6"/><circle cx="16.5" cy="19" r="1.8"/>',
'wrapped':'<path d="M12 3l2.4 5.3L20 9l-4 4 1 6-5-3-5 3 1-6-4-4 5.6-.7z"/>',
'close':'<path d="m6 6 12 12M18 6 6 18"/>',
'add':'<path d="M12 5v14M5 12h14"/>',
'trash':'<path d="M4 7h16"/><path d="M9 7V4h6v3"/><path d="M6 7l1 13h10l1-13"/>',
'refresh':'<path d="M20 12a8 8 0 1 1-2.3-5.6"/><path d="M20 4v4h-4"/>',
'music':'<path d="M9 18V5l11-2v13"/><circle cx="6.5" cy="18" r="2.5"/><circle cx="17.5" cy="16" r="2.5"/>',
'admin':'<circle cx="12" cy="8" r="3.5"/><path d="M4 20a8 8 0 0 1 16 0"/><path d="m17 4 1.5 1.5L21 3"/>',
'info':'<circle cx="12" cy="12" r="9"/><path d="M12 11v5"/><path d="M12 7.5v.5"/>',
'lock':'<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
'cloud':'<path d="M7 18a4.5 4.5 0 1 1 .8-8.9A6 6 0 0 1 19 11a3.5 3.5 0 0 1-1 7z"/><path d="m4 4 16 16"/>',
'android':'<path d="M5 10h14v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2z"/><path d="M8 10a4 4 0 0 1 8 0"/><path d="m7 4 1.5 2.5M17 4l-1.5 2.5"/>',
'check':'<path d="m5 13 4 4L19 7"/>',
'drag':'<path d="M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01"/>',
'more':'<path d="M12 6h.01M12 12h.01M12 18h.01"/>',
'lyrics':'<path d="M4 6h16M4 11h10M4 16h7"/><path d="M17 13v5"/><circle cx="15.5" cy="18" r="1.6"/>',
'speed':'<path d="M12 14l4-4"/><path d="M4 18a9 9 0 1 1 16 0"/>',
};

class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final double stroke;
  const AppIcon(this.name, {super.key, this.size=24, this.color=Colors.white, this.stroke=1.8});

  String _toHex(Color c) {
    final r = (c.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b';
  }

  @override
  Widget build(BuildContext context) {
    final inner = _i[name] ?? _i['music']!;
    final hex = _toHex(color);
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}