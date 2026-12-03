import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';

class RegisterScreen extends StatefulWidget { const RegisterScreen({super.key}); @override State<RegisterScreen> createState() => _RegisterScreenState(); }
class _RegisterScreenState extends State<RegisterScreen> {
 final _form = GlobalKey<FormState>(); final _name = TextEditingController(), _email = TextEditingController(), _pass = TextEditingController(), _confirm = TextEditingController();
 @override void dispose(){_name.dispose();_email.dispose();_pass.dispose();_confirm.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Registrasi')),body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Form(key:_form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[TextFormField(controller:_name,decoration:const InputDecoration(labelText:'Nama Lengkap',border:OutlineInputBorder()),validator:(v)=>Validators.required(v,'Nama lengkap')),const SizedBox(height:14),TextFormField(controller:_email,decoration:const InputDecoration(labelText:'Email',border:OutlineInputBorder()),validator:Validators.email),const SizedBox(height:14),TextFormField(controller:_pass,obscureText:true,decoration:const InputDecoration(labelText:'Kata Sandi',border:OutlineInputBorder()),validator:Validators.password),const SizedBox(height:14),TextFormField(controller:_confirm,obscureText:true,decoration:const InputDecoration(labelText:'Konfirmasi Kata Sandi',border:OutlineInputBorder()),validator:(v)=>v!=_pass.text?'Konfirmasi kata sandi tidak sama.':null),const SizedBox(height:22),Consumer<AuthProvider>(builder:(context,auth,_)=>FilledButton(onPressed:auth.loading?null:()async{if(!_form.currentState!.validate())return;final ok=await auth.register(_name.text,_email.text,_pass.text);if(!ok&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(auth.error??'Registrasi gagal.')));else if(mounted)Navigator.pop(context);},child:auth.loading?const CircularProgressIndicator():const Text('Buat Akun')))])))));
}
