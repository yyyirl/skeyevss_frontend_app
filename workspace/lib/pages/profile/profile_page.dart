import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/modules/app/app_model.dart';
import '../../repositories/modules/app/app_rest.dart';
import '../../utils/extensions.dart';
import '../../widgets/activate_code_widget.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/hint_widget.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  /// 系统信息
  SystemInfoResp? systemInfo;

  /// 激活文件路径
  String? code;

  /// 激活文件提交加载
  bool loading = false;

  @override
  void initState() {
    super.initState();

    fetchSystemInfo();
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = const TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
    final contentStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.green.shade500);
    final content = SizedBox(
      width: MediaQuery.of(context).size.width < 600 ? 400 : 600,
      child: Padding(
        padding: const EdgeInsetsGeometry.symmetric(horizontal: 10),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.start,
          runSpacing: 10,
          children: [
            Row(
              children: [
                Text('启动时间: ', style: titleStyle),
                Text((systemInfo?.sevStartTime ?? 0).toStandardString(), style: contentStyle),
              ],
            ),
            Row(
              children: [
                Text('服务器时间: ', style: titleStyle),
                Text((systemInfo?.sevTime ?? 0).toStandardString(), style: contentStyle),
              ],
            ),
            Row(
              children: [
                Text('构建信息: ', style: titleStyle),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.start,
                    alignment: WrapAlignment.start,
                    runAlignment: WrapAlignment.start,
                    children: [Text(systemInfo?.buildVersion ?? '-', style: contentStyle)],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text('环境: ', style: titleStyle),
                Text(systemInfo?.osEnvironment ?? '-', style: contentStyle),
              ],
            ),
            Row(
              children: [
                if (systemInfo?.unlimited == true) ...[
                  Text('服务时间: ', style: titleStyle),
                  Text('永久', style: contentStyle),
                ] else ...[
                  Text('剩余天数: ', style: titleStyle),
                  Text((systemInfo?.days ?? 0) <= 0 ? '已过期' : '${systemInfo?.days}', style: contentStyle),
                ],
              ],
            ),
            Row(
              children: [
                Text('授权通道数: ', style: titleStyle),
                Text('${systemInfo?.channel}', style: contentStyle),
              ],
            ),
            Row(
              children: [
                Text('已使用通道数: ', style: titleStyle),
                Text('${systemInfo?.channelOnline}', style: contentStyle),
              ],
            ),
            Row(
              children: [
                Text('机器码: ', style: titleStyle),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.start,
                    alignment: WrapAlignment.start,
                    runAlignment: WrapAlignment.start,
                    children: [Text('${systemInfo?.diskSerialCode}', style: contentStyle)],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text('提交激活文件: ', style: titleStyle),
                const SizedBox(width: 20),
                if (!loading)
                  ActivateCodeWidget(
                    setValue: (data) {
                      code = data;
                      _setState();
                    },
                  ),
                if (code != null) ...[
                  const SizedBox(width: 20),
                  makeOutlinedButton(
                    label: '提交',
                    bgColor: Colors.blue,
                    icon: Icons.save,
                    loading: loading,
                    onPressed: () async {
                      debugPrint(code);
                      loading = true;
                      _setState();
                      AppRest.setActivateCode(code!).then((res) {
                        _hint('设置成功', type: MessageType.success);
                        code = null;
                        _setState();
                      }).catchError((err) {
                        debugPrint(err);
                        _hint('设置失败');
                      }).whenComplete(() {
                        loading = false;
                        _setState();
                      });
                    },
                  )
                ],
              ],
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      padding: const EdgeInsetsGeometry.symmetric(vertical: 32),
      child: Center(
        child: systemInfo == null ? loadingWidget : content,
      ),
    );
  }

  void fetchSystemInfo() {
    if (!mounted) return;

    AppRest.systemInfo().then((data) {
      systemInfo = data;
      _setState();
    }).catchError((err) {
      debugPrint('$err');
    }).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 1000), fetchSystemInfo);
    });
  }

  void _setState() {
    if (!mounted) return;
    setState(() {});
  }

  /// 消息提示
  void _hint(String message, {MessageType type = MessageType.warning}) {
    xMessage(context, message: message, type: type);
  }
}

// TODO 后台未设置权限 界面显示 无操作权限 请联系管理员配置
