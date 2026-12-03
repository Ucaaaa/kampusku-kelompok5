import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget { const SettingsScreen({super.key}); @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Pengaturan')),body:Consumer<SettingsProvider>(builder:(context,settings,_)=>SwitchListTile(title:const Text('Pengingat tugas'),subtitle:const Text('Simpan preferensi pengingat di perangkat ini.'),value:settings.reminders,onChanged:settings.setReminders)));}
