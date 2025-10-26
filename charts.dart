import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class MonthlyEarningBars extends StatelessWidget {
  final Map<int,double> monthlyRemainingPercent;
  final void Function(int) onTapMonth;
  final int? selectedMonth;
  const MonthlyEarningBars({super.key, required this.monthlyRemainingPercent, required this.onTapMonth, this.selectedMonth});

  Color _getBarColor(double percent) {
    if (percent >= 0.86) return const Color(0xFF0B6623);
    if (percent >= 0.71) return const Color(0xFF66BB6A);
    if (percent >= 0.51) return Colors.orange;
    if (percent >= 0.31) return Colors.yellow.shade700;
    return Colors.red;
  }

  @override Widget build(BuildContext context){
    final months = List.generate(12, (i)=>i+1);
    return SizedBox(height:140, child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: months.map((m){
      final percent = monthlyRemainingPercent[m] ?? 1.0;
      final color = _getBarColor(percent);
      return Column(mainAxisAlignment: MainAxisAlignment.end, children: [Text('${(percent*100).toStringAsFixed(0)}%'), const SizedBox(height:6), Container(width:20,height:100*percent, decoration: BoxDecoration(gradient: LinearGradient(colors:[color.withOpacity(0.9), color]), borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius:6)])), const SizedBox(height:6), Text(DateFormat.MMM().format(DateTime(0,m)), style: const TextStyle(fontSize:10))]); }).toList()));
  }
}

class YearlyEarningBar extends StatelessWidget {
  final double remainingPercent; final bool selected; final VoidCallback onTap;
  const YearlyEarningBar({super.key, required this.remainingPercent, required this.selected, required this.onTap});
  Color _getBarColor(double percent) { if (percent>=0.86) return const Color(0xFF0B6623); if (percent>=0.71) return const Color(0xFF66BB6A); if (percent>=0.51) return Colors.orange; if (percent>=0.31) return Colors.yellow.shade700; return Colors.red; }
  @override Widget build(BuildContext context){ final color = _getBarColor(remainingPercent); return Column(mainAxisAlignment: MainAxisAlignment.end, children: [Text('${(remainingPercent*100).toStringAsFixed(0)}%'), const SizedBox(height:6), Container(width:selected?80:60,height:140*remainingPercent, decoration: BoxDecoration(gradient: LinearGradient(colors:[color.withOpacity(0.9), color]), borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius:8)])), const SizedBox(height:6), const Text('Year')]); }
}

class IncomeExpense24Chart extends StatelessWidget {
  final List<Map<String,dynamic>> data;
  const IncomeExpense24Chart({super.key, required this.data});
  @override Widget build(BuildContext context){
    final groups = <BarChartGroupData>[]; double maxY=0;
    for (int m=1;m<=12;m++){
      final inc = data[(m-1)*2]['amount'] as double;
      final exp = data[(m-1)*2+1]['amount'] as double;
      maxY = [maxY, inc, exp].reduce((a,b)=> a>b?a:b);
      groups.add(BarChartGroupData(x:m, barRods: [BarChartRodData(toY: inc, color: Colors.blue, width:8), BarChartRodData(toY: exp, color: Colors.red, width:8)]));
    }
    return BarChart(BarChartData(alignment: BarChartAlignment.spaceAround, maxY: (maxY*1.2).clamp(10, double.infinity), barGroups: groups, gridData: FlGridData(show:true), titlesData: FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles:true)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles:true, getTitlesWidget: (v, meta) { final month = v.toInt(); if (month<1 || month>12) return const SizedBox.shrink(); return SideTitleWidget(axisSide: meta.axisSide, space:6, child: Text(DateFormat.MMM().format(DateTime(0,month)))); }))));
  }
}

class PieChartWidget extends StatelessWidget {
  final List<Map<String,dynamic>> data;
  final void Function(String) onSliceTap;
  const PieChartWidget({super.key, required this.data, required this.onSliceTap});
  @override Widget build(BuildContext context){
    final total = data.fold<double>(0, (p,e)=> p + (e['total'] as double));
    final sections = <PieChartSectionData>[];
    for (var i=0;i<data.length;i++){
      final row = data[i]; final name = row['categoryName'] as String; final value = row['total'] as double; final percent = total>0 ? (value/total*100) : 0.0; final color = _colorForCategory(name);
      sections.add(PieChartSectionData(color: color, value: value, title: '${percent.toStringAsFixed(0)}%', titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), radius:60));
    }
    return PieChart(PieChartData(sections: sections, sectionsSpace:2, centerSpaceRadius:24));
  }
  Color _colorForCategory(String name){ final map = {'Groceries': const Color(0xFF4CAF50),'Rent': const Color(0xFF3F51B5),'Salary': const Color(0xFF009688),'Bills': const Color(0xFFFF9800),'Transport': const Color(0xFF2196F3),'Other': const Color(0xFF9E9E9E)}; return map[name] ?? Colors.grey; }
}
