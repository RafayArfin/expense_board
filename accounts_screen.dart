import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'package:intl/intl.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});
  @override State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<Map<String,dynamic>> accounts = [];
  @override void initState(){ super.initState(); _load(); }
  Future<void> _load() async {
    accounts = await DBHelper.instance.getAccounts();
    setState((){});
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
        ElevatedButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Add Account')),
        const SizedBox(height: 12),
        Expanded(child: ListView.separated(itemCount: accounts.length, separatorBuilder: (_,__)=>const SizedBox(height:8), itemBuilder: (ctx,i){
          final a = accounts[i];
          return Card(child: ListTile(title: Text(a['name'] ?? ''), subtitle: Text('Balance: ${ (a['balance'] as num).toDouble().toStringAsFixed(0)}'),));
        }))
      ])),
    );
  }
  void _add(){}
}
