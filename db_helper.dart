import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._();
  DBHelper._();

  static Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  Future<void> init() async {
    if (_db != null) return;
    final docDir = await getApplicationDocumentsDirectory();
    final path = join(docDir.path, 'expense_board.db');
    _db = await openDatabase(path, version: 3, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT,
        payment_method TEXT,
        account_id INTEGER,
        note TEXT,
        is_recurring INTEGER DEFAULT 0,
        interval TEXT,
        next_date TEXT,
        currency TEXT DEFAULT 'PKR',
        FOREIGN KEY(account_id) REFERENCES accounts(id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    if (oldV < 2) {
      final info = await db.rawQuery('PRAGMA table_info(transactions)');
      final cols = info.map((r) => r['name'] as String).toList();
      if (!cols.contains('currency')) {
        await db.execute("ALTER TABLE transactions ADD COLUMN currency TEXT DEFAULT 'PKR'"); 
      }
    }
  }

  // CRUD simple helpers
  Future<int> insertAccount(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('accounts', row);
  }
  Future<List<Map<String,dynamic>>> getAccounts() async {
    final db = await database;
    return await db.query('accounts', orderBy: 'id DESC');
  }

  Future<int> insertTransaction(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('transactions', row);
  }
  Future<List<Map<String,dynamic>>> getTransactions() async {
    final db = await database;
    return await db.query('transactions', orderBy: 'date DESC');
  }

  // Seed demo data
  Future<void> seedDemoData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('accounts', {'name': 'Cash Wallet', 'balance': 25000});
      await txn.insert('accounts', {'name': 'Meezan Bank', 'balance': 80000});
      await txn.insert('accounts', {'name': 'Credit Card', 'balance': -10000});

      // transactions
      await txn.insert('transactions', {'date': '2025-10-01','type':'Credit','amount':150000,'category':'Salary','payment_method':'Bank Transfer','account_id':2});
      await txn.insert('transactions', {'date': '2025-10-02','type':'Debit','amount':12000,'category':'Groceries','payment_method':'Cash','account_id':1});
      await txn.insert('transactions', {'date': '2025-10-04','type':'Debit','amount':6500,'category':'Electricity','payment_method':'Debit Card','account_id':2});
      await txn.insert('transactions', {'date': '2025-10-05','type':'Debit','amount':3000,'category':'Dinner','payment_method':'Credit Card','account_id':3});
      await txn.insert('transactions', {'date': '2025-10-06','type':'Credit','amount':10000,'category':'Freelance','payment_method':'IBFT','account_id':2});
      await txn.insert('transactions', {'date': '2025-10-07','type':'Debit','amount':20000,'category':'Loan to Ahmed','payment_method':'Money Borrowed','account_id':1});
      // recurring entries sample (stored as recurring metadata)
      await txn.insert('transactions', {'date': '2025-10-03','type':'Debit','amount':3000,'category':'Internet','payment_method':'Bank Transfer','account_id':2,'is_recurring':1,'interval':'monthly','next_date':'2025-11-03'});
      await txn.insert('transactions', {'date': '2025-10-01','type':'Debit','amount':2500,'category':'Gym','payment_method':'Card','account_id':3,'is_recurring':1,'interval':'monthly','next_date':'2025-11-01'});
    });
  }

  // helper to export DB path
  Future<String> getDatabasePath() async {
    final docDir = await getApplicationDocumentsDirectory();
    return join(docDir.path, 'expense_board.db');
  }
}
