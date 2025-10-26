import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget { const TransactionsScreen({super.key}); @override State<TransactionsScreen> createState()=> _TransactionsScreenState(); }

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Map<String,dynamic>> txs = [];
  @override void initState(){ super.initState(); _load(); }
  Future<void> _load() async {
    txs = await DBHelper.instance.getTransactions();
    setState((){});
  }
  @override Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: txs.isEmpty ? const Center(child: Text('No transactions')) :
      ListView.separated(itemCount: txs.length, separatorBuilder: (_,__)=>const Divider(), itemBuilder: (ctx,i){
        final t = txs[i];
        return ListTile(title: Text('${t['category'] ?? ''} • ${t['payment_method'] ?? ''}'), subtitle: Text('${t['date']}'), trailing: Text((t['type']=='Debit' ? '- ' : '+ ')+ (t['amount'].toString())),);
      }),
      floatingActionButton: FloatingActionButton(onPressed: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const AddTransactionScreen())).then((_)=> _load()), child: const Icon(Icons.add)),
    );
  }
}
