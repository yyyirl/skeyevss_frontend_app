import 'package:flutter/material.dart';

import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/rest/rest.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/modules/app/app_cache.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../utils/functions.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/form/form_item_widget.dart';
import '../../widgets/hint_widget.dart';

class ServerHostPage extends StatefulWidget {
  /// 取消按钮
  final bool useCancel;

  /// 上级路由
  final String routePath;

  const ServerHostPage({
    super.key,
    this.useCancel = false,
    this.routePath = '',
  });

  @override
  State<ServerHostPage> createState() => _ServerHostPageState();
}

class _ServerHostPageState extends State<ServerHostPage> {
  /// ip
  String ip = ServerHostCache.instance.get();

  /// rest port
  String restPort = ServerRestPortCache.instance.get();

  /// web port
  String webPort = ServerWebPortCache.instance.get();

  /// 保存加载
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FormItemWidget.s(
                        parentPadding: EdgeInsets.zero,
                        config: FormItem<String>(
                          labelWidth: 160,
                          dataIndex: 'serverHost',
                          type: TableFormItemType.input,
                          leading: const Icon(Icons.eighteen_up_rating_outlined),
                          label: const Text('服务器域名'),
                          placeholder: '配置访问接口IP 例如192.168.50.87',
                          value: ip,
                          setValue: (data) => ip = data,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        SizedBox(width: MediaQuery.of(context).size.width >= 500 ? 175 : 15),
                        const Text('内网环境下, 请使用同一网段的内网ip', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FormItemWidget.s(
                        parentPadding: EdgeInsets.zero,
                        config: FormItem<String>(
                          labelWidth: 160,
                          dataIndex: 'serverPort',
                          type: TableFormItemType.input,
                          leading: const Icon(Icons.transfer_within_a_station_sharp),
                          label: const Text('服务器端口'),
                          placeholder: '配置访问接口端口 默认11011',
                          value: restPort,
                          setValue: (data) => restPort = data,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FormItemWidget.s(
                        parentPadding: EdgeInsets.zero,
                        config: FormItem<String>(
                          labelWidth: 160,
                          dataIndex: 'serverWebPort',
                          type: TableFormItemType.input,
                          leading: const Icon(Icons.web),
                          label: const Text('代理服务器端口'),
                          placeholder: '配置访问接口端口 默认11004',
                          value: webPort,
                          setValue: (data) => webPort = data,
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                    Row(
                      children: [
                        const Spacer(),
                        makeOutlinedButton(
                          label: '保存',
                          bgColor: Colors.blue.withValues(alpha: .9),
                          icon: Icons.save,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          loading: loading,
                          onPressed: () async {
                            if (loading) return;

                            if (!isIPv4(ip.trim())) {
                              _hint('请输入合法的ipv4地址');
                              return;
                            }

                            final portNum = parseInt(restPort.trim());
                            if (portNum <= 0) {
                              _hint('请输入合法的端口');
                              return;
                            }

                            final webPortNum = parseInt(webPort.trim());
                            if (portNum <= 0) {
                              _hint('请输入合法的端口');
                              return;
                            }

                            loading = true;
                            _setState();
                            ServerHostCache.instance.set(ip);
                            ServerRestPortCache.instance.set(portNum.toString());
                            ServerWebPortCache.instance.set(webPortNum.toString());
                            // 重新初始化客户端
                            await Rest.init();
                            // 返回上一页
                            Future.delayed(const Duration(seconds: 1)).then((value) {
                              loading = false;
                              _setState();
                              _redirect();
                            });
                          },
                        ),
                        if (widget.useCancel)
                          makeOutlinedButton(
                            label: '取消',
                            bgColor: Colors.grey.withValues(alpha: .9),
                            icon: Icons.cancel,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            onPressed: () async => _redirect(),
                          ),
                        const SizedBox(width: 15),
                      ],
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
  }

  void _setState() {
    if (!mounted) return;
    setState(() {});
  }

  void _redirect() {
    if (widget.routePath != '') {
      RouterManager().go(context, widget.routePath);
      return;
    }

    RouterManager().go(context, routes[RouteKey.home]!.path);
  }

  /// 消息提示
  void _hint(String message, {MessageType type = MessageType.warning}) {
    xMessage(context, message: message, type: type);
  }
}
