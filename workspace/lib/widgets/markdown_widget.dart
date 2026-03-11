import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:markdown_editor_plus/markdown_editor_plus.dart';

import '../utils/debounce.dart';

/// https://pub.dev/packages/markdown_editor_plus

class MarkdownWidget extends StatefulWidget {
  final bool readonly;
  final String value;
  final double height;
  final Function(String) setValue;

  const MarkdownWidget({
    super.key,
    required this.value,
    required this.setValue,
    this.readonly = false,
    this.height = 400,
  });

  @override
  MarkdownWidgetState createState() => MarkdownWidgetState();
}

class MarkdownWidgetState extends State<MarkdownWidget> {
  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.value != '')
      controller.text = MarkdownParse(
        data: widget.value,
        // onTapHastag: (String name, String match) {
        //   // name => hashtag
        //   // match => #hashtag
        // },
        // onTapMention: (String name, String match) {
        //   // name => mention
        //   // match => #mention
        // },
      ).data;
    controller.addListener(onChange);
  }

  @override
  void dispose() {
    controller.removeListener(onChange);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      child: DottedBorder(
        padding: const EdgeInsets.all(0),
        borderType: BorderType.RRect,
        radius: Radius.circular(4),
        // dashPattern: const [10, 4],
        strokeCap: StrokeCap.round,
        color: Colors.grey.shade300,
        child: Padding(
          padding: const EdgeInsetsGeometry.all(12),
          child: MarkdownAutoPreview(
            controller: controller,
            emojiConvert: true,
            enableToolBar: true,
            autoCloseAfterSelectEmoji: false,
            toolbarBackground: Colors.blue.shade50,
            expandableBackground: Colors.blue[200],
          ),
        ),
      ),
    );
  }

  void onChange() {
    Debounce.instance.call(
      () => widget.setValue(controller.text),
      ms: 1000,
      key: 'editor',
    );
  }
}
