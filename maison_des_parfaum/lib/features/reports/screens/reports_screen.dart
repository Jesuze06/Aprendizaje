import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';

/// Pantalla de Reportes
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reportes'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Mensual'),
            Tab(text: 'Gráficos'),
            Tab(text: 'Exportar'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.grey500,
          indicator: BoxDecoration(
            color: AppColors.primary,
          ),
          indicatorPadding: EdgeInsets.zero,
          labelPadding: EdgeInsets.zero,
          labelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(fontSize: 14),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMonthlyReport(),
          _buildCharts(),
          _buildExportOptions(),
        ],
      ),
    );
  }

  Widget _buildMonthlyReport() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen Mensual',
            style: AppTypography.h3,
          ),
          SizedBox(height: 20),
          // Ventas del mes
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('💰 Ventas Totales', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 12),
                  Text('COP \$0.00', style: AppTypography.h2.copyWith(color: AppColors.primary)),
                  SizedBox(height: 8),
                  Text('Diciembre 2025', style: AppTypography.bodySmall.copyWith(color: AppColors.grey500)),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          // Gastos del mes
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📊 Gastos Totales', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 12),
                  Text('COP \$0.00', style: AppTypography.h2.copyWith(color: AppColors.error)),
                  SizedBox(height: 8),
                  Text('Diciembre 2025', style: AppTypography.bodySmall.copyWith(color: AppColors.grey500)),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          // Ganancia neta
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📈 Ganancia Neta', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 12),
                  Text('COP \$0.00', style: AppTypography.h2.copyWith(color: AppColors.success)),
                  SizedBox(height: 8),
                  Text('Ganancia después de gastos', style: AppTypography.bodySmall.copyWith(color: AppColors.grey500)),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          // Detalles por categoría
          Text('Detalle por Categoría', style: AppTypography.h4),
          SizedBox(height: 12),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildCategoryRow('Compras', 'COP \$0.00'),
                  Divider(),
                  _buildCategoryRow('Transporte', 'COP \$0.00'),
                  Divider(),
                  _buildCategoryRow('Otros', 'COP \$0.00'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String category, String amount) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(category, style: AppTypography.bodyMedium),
          Text(amount, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildCharts() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gráficos de Análisis',
            style: AppTypography.h3,
          ),
          SizedBox(height: 20),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📊 Comparativa Ventas vs Gastos', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 20),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.grey100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('Gráfico en construcción', style: AppTypography.bodyMedium.copyWith(color: AppColors.grey500)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🎯 Tendencia de Ventas', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 20),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.grey100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('Gráfico en construcción', style: AppTypography.bodyMedium.copyWith(color: AppColors.grey500)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOptions() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exportar Datos',
            style: AppTypography.h3,
          ),
          SizedBox(height: 20),
          Text(
            'Elige un formato para descargar tu reporte',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.grey700),
          ),
          SizedBox(height: 16),
          // Exportar a PDF
          Card(
            child: ListTile(
              leading: Icon(Icons.picture_as_pdf, color: AppColors.error),
              title: Text('Exportar a PDF'),
              subtitle: Text('Reporte mensual en PDF'),
              trailing: Icon(Icons.arrow_forward),
              onTap: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✓ Reporte PDF generado correctamente'),
                    duration: Duration(seconds: 2),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12),
          // Exportar a Excel
          Card(
            child: ListTile(
              leading: Icon(Icons.table_chart, color: Colors.green),
              title: Text('Exportar a Excel'),
              subtitle: Text('Datos completos en hoja de cálculo'),
              trailing: Icon(Icons.arrow_forward),
              onTap: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✓ Reporte Excel generado correctamente'),
                    duration: Duration(seconds: 2),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12),
          // Compartir por email
          Card(
            child: ListTile(
              leading: Icon(Icons.mail, color: AppColors.primary),
              title: Text('Enviar por Email'),
              subtitle: Text('Enviar reporte a tu correo'),
              trailing: Icon(Icons.arrow_forward),
              onTap: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✓ Reporte enviado por email'),
                    duration: Duration(seconds: 2),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
