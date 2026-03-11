import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/modules/user/user_cache.dart';
import '../../repositories/modules/user/user_rest.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final double _boxMaxWidth = 600;
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _obscurePassword = true;
  bool _isLoggingIn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(60),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 300,
                  ),
                  const SizedBox(height: 152),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        SizedBox(
                          width: _boxMaxWidth,
                          child: TextFormField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: '用户名',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) => (value == null || value.isEmpty) ? '请输入用户名' : null,
                          ),
                        ),
                        const SizedBox(height: 26),
                        SizedBox(
                          width: _boxMaxWidth,
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: '密码',
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            validator: (value) => (value == null || value.isEmpty) ? '请输入密码' : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Column(
                    children: [
                      SizedBox(
                        width: _boxMaxWidth,
                        child: Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (bool? value) => setState(() => _rememberMe = value ?? false),
                              side: BorderSide(
                                color: Colors.white70,
                              ),
                            ),
                            const Text(
                              '记住密码',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                RouterManager().go(context, routes[RouteKey.serverHostSet]!.path);
                              },
                              child: const Text(
                                '服务器ip设置',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: _boxMaxWidth,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: Text(_isLoggingIn ? '登录中' : '登录', style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoggingIn) return;

    UserRest.login(
      username: _usernameController.text,
      password: _passwordController.text,
      remember: _rememberMe,
    ).then((data) {
      if (data == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('登录失败, 请稍后重试')),
        );

        return;
      }

      // 设置缓存
      UserCache.instance.setToken(data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('登录成功')),
      );
      context.go(routes[RouteKey.home]!.path);
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${error.message}')),
      );
    }).whenComplete(() {
      setState(() => _isLoggingIn = false);
    });
  }
}
