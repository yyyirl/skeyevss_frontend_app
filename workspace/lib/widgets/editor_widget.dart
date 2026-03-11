import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';

import '../constants/base.dart';
import '../repositories/foundations/types/base.dart';
import '../repositories/modules/app/app_model.dart';
import '../repositories/modules/app/app_rest.dart';
import '../utils/debounce.dart';
import '../utils/extensions.dart';
import 'hint_widget.dart';

class EditorWidget extends StatefulWidget {
  final bool readonly;
  final String value;
  final double height;
  final Function(String) setValue;

  const EditorWidget({
    super.key,
    required this.value,
    required this.setValue,
    this.readonly = false,
    this.height = 400,
  });

  @override
  EditorWidgetState createState() => EditorWidgetState();
}

class EditorWidgetState extends State<EditorWidget> {
  final quill.QuillController controller = quill.QuillController.basic();

  @override
  void initState() {
    super.initState();

    controller.readOnly = widget.readonly;
    if (widget.value != '') controller.document = quill.Document.fromJson(jsonDecode(widget.value));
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
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: quill.QuillSimpleToolbar(
                    controller: controller,
                    config: quill.QuillSimpleToolbarConfig(
                      toolbarSectionSpacing: 0,
                      buttonOptions: const quill.QuillSimpleToolbarButtonOptions(
                        fontSize: quill.QuillToolbarFontSizeButtonOptions(
                          iconSize: 14,
                          padding: EdgeInsetsGeometry.zero,
                        ),
                        base: quill.QuillToolbarBaseButtonOptions(
                          iconSize: 12,
                        ),
                      ),
                      embedButtons: [imageToolbar],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: DottedBorder(
              padding: const EdgeInsets.all(0),
              borderType: BorderType.RRect,
              radius: Radius.circular(4),
              // dashPattern: const [10, 4],
              strokeCap: StrokeCap.round,
              color: Colors.grey.shade300,
              child: Padding(
                padding: const EdgeInsetsGeometry.all(12),
                child: quill.QuillEditor.basic(
                  controller: controller,
                  config: quill.QuillEditorConfig(
                    minHeight: double.infinity,
                    placeholder: '请输入内容',
                    showCursor: !widget.readonly,
                    embedBuilders: kIsWeb ? FlutterQuillEmbeds.editorWebBuilders() : FlutterQuillEmbeds.editorBuilders(),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  /// 工具栏 插入图片
  quill.QuillToolbarIconButton imageToolbar(context, embedContext) {
    return quill.QuillToolbarIconButton(
      icon: Icon(Icons.image, size: 20),
      tooltip: '插入图片',
      isSelected: false,
      iconTheme: embedContext.iconTheme,
      onPressed: () async {
        // 选取图片
        FilePickerResult? res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: imageExtensions);
        if (res == null) {
          return;
        }

        if (res.files.single.path == null) return;

        // 开始上传
        String? fileUrl = await AppRest.fileUpload(File(res.files.single.path!));
        if (fileUrl == null || fileUrl == '') {
          // 上传失败
          xMessage(context, message: '上传失败', type: MessageType.warning);
          return;
        }

        // 上传完成
        fileUrl = '${fileUrl.replacePrefix(Config.fileUrl, '')}'.replacePrefix('/', '');
        fileUrl = '${Config.fileUrl.replaceSuffix('/', '')}/${fileUrl}';
        // 插入图片到编辑器
        controller.document.insert(
          controller.selection.baseOffset,
          quill.Embeddable.fromJson({'image': fileUrl}),
        );
      },
    );
  }

  void onChange() {
    Debounce.instance.call(
      () => widget.setValue(getContent()),
      ms: 1000,
      key: 'editor',
    );
  }

  /// 获取编辑器内容
  String getContent() {
    return jsonEncode(controller.document.toDelta().toJson());
  }
}
