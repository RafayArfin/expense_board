import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'package:intl/intl.dart';
import '../widgets/charts.dart';
import 'package:path_provider/path_provider.dart';
import '../utils/drive_utils.dart';
import 'package:googleapis/drive/v3.dart' as drive;

class DashboardScreen extends StatefulWidget { const DashboardScreen({super.key}); @override State<DashboardScreen> createState()=> _DashboardScreenState(); }

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String,dynamic>> txs = [];
  List<Map<String,dynamic>> accounts = [];
  final GlobalKey pieKey = GlobalKey();
  final GlobalKey barKey = GlobalKey();
  @override void initState(){ super.initState(); _load(); }
  Future<void> _load() async {
    accounts = await DBHelper.instance.getAccounts();
    txs = await DBHelper.instance.getTransactions();
    setState((){});
  }

  @override Widget build(BuildContext context){
    // compute simple analytics for demo
    final now = DateTime.now();
    final monthly = <int,double>{};
    for (int m=1;m<=12;m++){ monthly[m] = 1.0; }
    final pieData = <Map<String,dynamic>>[
      {'categoryName':'Groceries','total':12000.0},
      {'categoryName':'Rent','total':15000.0},
      {'categoryName':'Bills','total':6500.0},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard'), actions: [IconButton(icon: const Icon(Icons.upload), onPressed: _uploadDb)]),
      body: SingleChildScrollView(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Monthly Remaining', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        MonthlyEarningBars(monthlyRemainingPercent: monthly, onTapMonth: (m){}, selectedMonth: null),
        const SizedBox(height: 16),
        const Text('Income vs Expense (24 bars)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        SizedBox(height:200, child: RepaintBoundary(key: barKey, child: IncomeExpense24Chart(data: List.generate(24, (i)=>{'month': (i~/2)+1, 'type': i%2==0? 'Income':'Expense','amount': (i%2==0? 10000.0:8000.0)})))),
        const SizedBox(height: 16),
        const Text('Expense by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        SizedBox(height:240, child: RepaintBoundary(key: pieKey, child: PieChartWidget(data: pieData, onSliceTap: (s){}))),
      ])),
    );
  }

  Future<void> _uploadDb() async {
    try {
      final api = await DriveUtils.signInToDrive();
      final dbPath = await DBHelper.instance.getDatabasePath();
      final file = File(dbPath);
      final res = await DriveUtils.uploadFile(api, file);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uploaded: \${res.name}')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: \$e')));
    }
  }
}
