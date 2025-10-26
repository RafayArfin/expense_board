import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  DateTime date = DateTime.now();
  String type = 'Debit';
  double amount = 0;
  String category = 'Other';
  String paymentMethod = 'Cash';
  int? accountId;
  final categories = ['Groceries','Rent','Salary','Bills','Transport','Other'];

  final _form = GlobalKey<FormState>();

  @override Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Padding(padding: const EdgeInsets.all(12), child: Form(key: _form, child: Column(children: [
        ListTile(title: const Text('Date'), trailing: Text(DateFormat.yMMMd().format(date)), onTap: _pickDate),
        DropdownButtonFormField<String>(value: type, items: const [DropdownMenuItem(value:'Credit',child:Text('Credit')), DropdownMenuItem(value:'Debit',child:Text('Debit'))], onChanged: (v)=> setState(()=> type = v!)),
        TextFormField(decoration: const InputDecoration(labelText:'Amount'), keyboardType: TextInputType.number, validator: (v)=> v==null||v.isEmpty? 'Enter amount': null, onSaved: (v)=> amount = double.tryParse(v!) ?? 0),
        DropdownButtonFormField<String>(value: category, items: categories.map((c)=> DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged: (v)=> setState(()=> category = v!)),
        ElevatedButton(onPressed: _save, child: const Text('Save'))
      ]))),
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d!=null) setState(()=> date = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    await DBHelper.instance.insertTransaction({'date': DateFormat('yyyy-MM-dd').format(date),'type':type,'amount':amount,'category':category,'payment_method':paymentMethod,'account_id':accountId});
    Navigator.pop(context);
  }
}
