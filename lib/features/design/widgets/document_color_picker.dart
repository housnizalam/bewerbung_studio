import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

String colorHex(int color) =>
    (color & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase();

// SECTION: A local HSV picker with precise hexadecimal input
class DocumentColorPicker extends StatefulWidget {
  final int initial;
  const DocumentColorPicker({super.key, required this.initial});
  @override
  State<DocumentColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<DocumentColorPicker> {
  late HSVColor hsv = HSVColor.fromColor(Color(widget.initial));
  late final hex = TextEditingController(text: colorHex(widget.initial));
  @override
  void dispose() {
    hex.dispose();
    super.dispose();
  }

  void change(HSVColor next) {
    setState(() {
      hsv = next;
      hex.text = colorHex(next.toColor().toARGB32());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final hue = hsv.withSaturation(1).withValue(1).toColor();
    return AlertDialog(
      scrollable: true,
      title: Text(l.designPick),
      content: SizedBox(
        width: AppDimensions.designControlsWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: AppDimensions.colorPanelHeight,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final width = constraints.maxWidth;
                  const height = AppDimensions.colorPanelHeight;
                  void select(Offset point) => change(
                    hsv
                        .withSaturation((point.dx / width).clamp(0, 1))
                        .withValue((1 - point.dy / height).clamp(0, 1)),
                  );
                  return GestureDetector(
                    onTapDown: (e) => select(e.localPosition),
                    onPanUpdate: (e) => select(e.localPosition),
                    child: SizedBox(
                      height: height,
                      width: width,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.white, hue],
                              ),
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black],
                              ),
                            ),
                          ),
                          Positioned(
                            left: hsv.saturation * width - 8,
                            top: (1 - hsv.value) * height - 8,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 2,
                                  color: Colors.white,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black54,
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Row(
              children: [
                Text(l.designHue),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context)
                        .copyWith(trackShape: const _RainbowTrack()),
                    child: Slider(
                      value: hsv.hue,
                      max: 360,
                      activeColor: hue,
                      semanticFormatterCallback: (value) =>
                          '${l.designHue} ${value.round()}°',
                      onChanged: (v) => change(hsv.withHue(v)),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                CircleAvatar(backgroundColor: hsv.toColor()),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: TextField(
                    controller: hex,
                    decoration: InputDecoration(
                      labelText: l.designHex,
                      prefixText: '#',
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: (value) => setState(() {
                      if (value.length == 6) {
                        hsv = HSVColor.fromColor(
                          Color(0xff000000 | int.parse(value, radix: 16)),
                        );
                      }
                    }),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        ElevatedButton(
          onPressed: hex.text.length != 6
              ? null
              : () => Navigator.pop(
                  context,
                  0xff000000 | int.parse(hex.text, radix: 16),
                ),
          child: Text(l.dialogApply),
        ),
      ],
    );
  }
}

class _RainbowTrack extends RoundedRectSliderTrackShape {
  const _RainbowTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    if (rect.isEmpty) return;
    final reversed = textDirection == TextDirection.rtl;
    final spectrum = LinearGradient(
      begin: reversed ? Alignment.centerRight : Alignment.centerLeft,
      end: reversed ? Alignment.centerLeft : Alignment.centerRight,
      colors: [
        for (var hue = 0; hue <= 360; hue += 60)
          HSVColor.fromAHSV(1, hue.toDouble(), 1, 1).toColor(),
      ],
    );
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()..shader = spectrum.createShader(rect),
    );
  }
}
