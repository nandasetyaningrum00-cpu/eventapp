import 'package:eventapp/db_helper.dart';
import 'package:flutter/material.dart';
import 'package:eventapp/mainPage.dart';

class login extends StatefulWidget {
  const login({super.key});

  @override
  State<login> createState() => _loginState();
}

class _loginState extends State<login> {
  bool isLogin = true;

  //Controller
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _konfirmasi_password = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Image.asset('images/banner1.png'),
            SizedBox(height: 60,),
            TextField(
              controller: _username,
              decoration: InputDecoration(
                labelText: 'Username',
                icon: Icon(Icons.person),
              ),
            ),
            SizedBox(height: 25,),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                icon: Icon(Icons.lock),
              ),
            ),
            if(isLogin==false)...[
              SizedBox(height: 25,),
              TextField(
                controller: _konfirmasi_password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  icon: Icon(Icons.lock),

                ),
              ),
            ],
            SizedBox(height: 30,),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlueAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(isLogin?'Login':'Registrasi'),
              onPressed: () async {
                   DbHelper _db = DbHelper();
                if (isLogin) {
                  //logika untuk login
                  bool loginSukses = await _db.checkLogin(_username.text, _password.text);
                  if (loginSukses){
                  //masuk ke halaman utama
                  Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => mainPage(
      username: _username.text,
    ),
  ),
);
                } else {
                  //tampilkan pesan
                    ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(
                          content: Text('Login Gagal: Username atau Password salah!'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                }
                } else {
                    if (_password.text==_konfirmasi_password.text && _username.text.isNotEmpty) {
                    await _db.register(_username.text, _password.text);
                     ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(
                          content: Text('Registrasi Berhasil! Anda Sudah Bisa Login'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      //kembali ke mode login lagi
                      setState(() {
                        isLogin = true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(
                          content: Text('Registrasi Gagal! Pastikan Username & Password sesuai ketentuan'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                }
                },
            ),
            SizedBox(height: 25,),
            TextButton(
              onPressed: () {
                setState(() {
                  isLogin=!isLogin;
                });
              },
              child: Text(
                isLogin
                ? 'Belum punya akun? Daftar'
                : 'Sudah punya akun? Login'
              ),
            )
          ],
        ),
      ),
    );
  }
}