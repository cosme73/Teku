import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'technician_provider.dart';
import '../../cliente/presentation/security_privacy_view.dart';
import 'edit_professional_profile_view.dart';

/// Vista de perfil del técnico con diseño mejorado
/// NO usa Scaffold ni Header porque ya está dentro de TecnicoHomeView
class TechnicianProfileView extends StatelessWidget {
  const TechnicianProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final technician = techProvider.currentTechnician;
    final fullName = authProvider.userName ?? 'Técnico';
    final email = authProvider.user?.email ?? '';
    final phone = authProvider.userPhone ?? 'No registrado';
    
    // Datos desde Firebase
    final availabilityStatus = technician?.availabilityStatus ?? 'offline';
    final isAvailable = availabilityStatus == 'available';
    final isBusy = availabilityStatus == 'busy';
    final isOffline = availabilityStatus == 'offline';
    final rating = technician?.rating.average ?? 0.0;
    final totalReviews = technician?.rating.totalReviews ?? 0;
    final yearsExperience = technician?.yearsExperience ?? 0;
    final dniNumber = technician?.verification.dniNumber ?? '****';
    final dniVerified = technician?.verification.dniVerified ?? false;
    final criminalRecord = technician?.verification.criminalRecord ?? 'pending';
    final createdAt = authProvider.user?.metadata.creationTime;
    final addresses = technician?.addresses ?? [];
    final payment = technician?.payment;
    final earnings = technician?.earnings;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
      child: Column(
        children: [
          // Sección de perfil
          Column(
            children: [
              // Avatar con verificación
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primaryColor, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      color: Colors.grey[200],
                    ),
                    child: ClipOval(
                      child: authProvider.userPhotoUrl != null
                          ? Image.network(
                              authProvider.userPhotoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.person, size: 50, color: Colors.grey),
                            )
                          : const Icon(Icons.person, size: 50, color: Colors.grey),
                    ),
                  ),
                  if (dniVerified)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.verified,
                          color: AppTheme.primaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Nombre
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              // Email
              Text(
                email,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      ' ($totalReviews reseñas)',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Tarjeta de disponibilidad (solo informativa)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Indicador
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isAvailable 
                            ? Colors.green 
                            : (isBusy ? Colors.red : Colors.grey),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estado de Disponibilidad',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            isAvailable 
                                ? 'Online (Recibiendo trabajos)' 
                                : (isBusy ? 'Ocupado (En servicio)' : 'Offline'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isAvailable 
                                  ? Colors.green[700] 
                                  : (isBusy ? Colors.red[700] : Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Badge informativo
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isAvailable 
                            ? Colors.green[50] 
                            : (isBusy ? Colors.red[50] : Colors.grey[100]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isAvailable 
                              ? Colors.green[200]! 
                              : (isBusy ? Colors.red[200]! : Colors.grey[300]!),
                        ),
                      ),
                      child: Text(
                        isAvailable 
                            ? 'DISPONIBLE' 
                            : (isBusy ? 'OCUPADO' : 'INACTIVO'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isAvailable 
                              ? Colors.green[700] 
                              : (isBusy ? Colors.red[700] : Colors.grey[600]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Botón de Editar Perfil Profesional
          _buildProfessionalEditButton(context),
          const SizedBox(height: 16),
          
          // Tarjeta de Ganancias
          _buildEarningsCard(earnings),
          const SizedBox(height: 16),
          
          // Datos Personales
          _buildPersonalDataCard(phone, dniNumber, yearsExperience, createdAt, addresses),
          const SizedBox(height: 16),
          
          // Pagos y Cobros
          _buildPaymentsCard(payment),
          const SizedBox(height: 16),
          
          // Verificación y Seguridad
          _buildVerificationCard(dniVerified, criminalRecord, techProvider.currentTechnician?.verification.dniSubmittedAt),
          const SizedBox(height: 16),
          
          // Configuración
          _buildConfigCard(context, authProvider),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfessionalEditButton(BuildContext context) {
    return Material(
      color: AppTheme.primaryColor,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EditProfessionalProfileView(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Editar Perfil Profesional Público',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Información visible para los clientes',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEarningsCard(earnings) {
    final today = earnings?.today ?? 0.0;
    final week = earnings?.week ?? 0.0;
    final month = earnings?.month ?? 0.0;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'MIS GANANCIAS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                    letterSpacing: 1.2,
                  ),
                ),
                const Icon(Icons.insights, color: AppTheme.primaryColor, size: 14),
              ],
            ),
          ),
          // Estadísticas
          Row(
            children: [
              Expanded(
                child: _buildEarningStat('HOY', 'S/ ${today.toStringAsFixed(0)}'),
              ),
              Container(width: 1, height: 60, color: Colors.grey[200]),
              Expanded(
                child: _buildEarningStat('SEMANA', 'S/ ${week.toStringAsFixed(0)}'),
              ),
              Container(width: 1, height: 60, color: Colors.grey[200]),
              Expanded(
                child: _buildEarningStat('MES', 'S/ ${month.toStringAsFixed(0)}', isPrimary: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningStat(String label, String amount, {bool isPrimary = false}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isPrimary ? AppTheme.primaryColor : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalDataCard(String phone, String dniNumber, int yearsExperience, DateTime? createdAt, List addresses) {
    String memberSince = 'No disponible';
    if (createdAt != null) {
      final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
      memberSince = '${months[createdAt.month - 1]} ${createdAt.year}';
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Datos Personales',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Teléfono', phone),
          const SizedBox(height: 12),
          _buildInfoRow('DNI', '**** ${dniNumber.substring(dniNumber.length > 4 ? dniNumber.length - 4 : 0)}'),
          const SizedBox(height: 12),
          _buildInfoRow('Experiencia', '$yearsExperience ${yearsExperience == 1 ? "año" : "años"}'),
          const SizedBox(height: 12),
          _buildInfoRow('Miembro desde', memberSince),
          const SizedBox(height: 24),
          Divider(color: Colors.grey[200], height: 1),
          const SizedBox(height: 16),
          // Sección de direcciones
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MIS DIRECCIONES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[400],
                  letterSpacing: 1.5,
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_circle, size: 14),
                label: const Text('Agregar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Mostrar direcciones desde Firebase
          if (addresses.isNotEmpty)
            ...addresses.asMap().entries.map((entry) {
              final index = entry.key;
              final address = entry.value;
              return Padding(
                padding: EdgeInsets.only(top: index > 0 ? 12 : 0),
                child: _buildAddressCard(
                  address.alias ?? 'Dirección ${index + 1}',
                  '${address.street}, ${address.district}',
                  address.city ?? 'Lima, Perú',
                  isPrincipal: address.isDefault ?? false,
                ),
              );
            }).toList()
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_off, color: Colors.grey[400], size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'No hay direcciones registradas',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildAddressCard(String title, String address, String city, {bool isPrincipal = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPrincipal ? AppTheme.primaryColor.withValues(alpha: 0.2) : Colors.grey[200]!,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (isPrincipal) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'PRINCIPAL',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  city,
                  style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          if (!isPrincipal)
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                foregroundColor: AppTheme.primaryColor,
                side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
              ),
              child: const Text('Marcar Principal', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 8),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Icon(Icons.edit, size: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsCard(payment) {
    final acceptedMethods = payment?.acceptedMethods ?? [];
    final phoneNumber = payment?.phoneNumber ?? 'No registrado';
    final bankAccount = payment?.bankAccount ?? '****';
    final bankName = payment?.bankName?.toUpperCase() ?? 'NO REGISTRADO';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.payments, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Pagos y Cobros',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Métodos aceptados',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (acceptedMethods.contains('efectivo'))
                _buildPaymentMethod('Efectivo', Colors.grey[100]!, Colors.grey[700]!, Colors.grey[300]!),
              if (acceptedMethods.contains('yape'))
                _buildPaymentMethod('Yape', const Color(0xFF742284).withValues(alpha: 0.1), const Color(0xFF742284), const Color(0xFF742284).withValues(alpha: 0.2)),
              if (acceptedMethods.contains('plin'))
                _buildPaymentMethod('Plin', const Color(0xFF00d1c4).withValues(alpha: 0.1), const Color(0xFF006f68), const Color(0xFF00d1c4).withValues(alpha: 0.2)),
              if (acceptedMethods.isEmpty)
                Text('No hay métodos registrados', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        bankName.length > 3 ? bankName.substring(0, 3) : bankName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bankName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'Cta. Ahorros Soles',
                            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '**** ${bankAccount.length > 4 ? bankAccount.substring(bankAccount.length - 4) : bankAccount}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: AppTheme.primaryColor.withValues(alpha: 0.1), height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CELULAR ASOCIADO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      phoneNumber,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(String name, Color bgColor, Color textColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildVerificationCard(bool dniVerified, String criminalRecord, DateTime? dniSubmittedAt) {
    String dniDate = 'No verificado';
    if (dniSubmittedAt != null) {
      final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
      dniDate = 'Subido el ${dniSubmittedAt.day} ${months[dniSubmittedAt.month - 1]} ${dniSubmittedAt.year}';
    }
    
    String criminalStatus = 'PENDIENTE';
    Color criminalColor = Colors.orange;
    if (criminalRecord == 'clean') {
      criminalStatus = 'VERIFICADO';
      criminalColor = Colors.green;
    } else if (criminalRecord == 'failed') {
      criminalStatus = 'RECHAZADO';
      criminalColor = Colors.red;
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Verificación y Seguridad',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVerificationItem(
            icon: dniVerified ? Icons.check_circle : Icons.pending,
            title: 'DNI Verificado',
            subtitle: dniDate,
            status: dniVerified ? 'ACTIVO' : 'PENDIENTE',
            statusColor: dniVerified ? Colors.green : Colors.orange,
          ),
          const SizedBox(height: 16),
          _buildVerificationItem(
            icon: criminalRecord == 'clean' ? Icons.shield : Icons.pending,
            title: 'Antecedentes Penales',
            subtitle: criminalRecord == 'clean' ? 'Estado: Limpio' : 'Estado: ${criminalRecord == 'pending' ? 'Pendiente' : 'Rechazado'}',
            status: criminalStatus,
            statusColor: criminalColor,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    side: BorderSide(color: Colors.grey[300]!),
                    backgroundColor: Colors.grey[50],
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Actualizar DNI',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    side: BorderSide(color: Colors.grey[300]!),
                    backgroundColor: Colors.grey[50],
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Actualizar Selfie',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: statusColor, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: statusColor.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfigCard(BuildContext context, AuthProvider authProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildConfigOption(
            icon: Icons.security,
            title: 'Seguridad y Privacidad',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SecurityPrivacyView(),
                ),
              );
            },
          ),
          Divider(height: 1, color: Colors.grey[100]),
          _buildConfigOption(
            icon: Icons.help_center,
            title: 'Centro de ayuda',
            onTap: () {},
          ),
          Divider(height: 1, color: Colors.grey[100]),
          _buildConfigOption(
            icon: Icons.description,
            title: 'Términos y condiciones',
            onTap: () {},
          ),
          Divider(height: 1, color: Colors.grey[100]),
          _buildConfigOption(
            icon: Icons.logout,
            title: 'Cerrar Sesión',
            onTap: () => _showLogoutDialog(context, authProvider),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildConfigOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Material(
      color: isDestructive ? Colors.red.withValues(alpha: 0.03) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDestructive ? Colors.red[600] : Colors.grey[700],
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isDestructive ? FontWeight.bold : FontWeight.w500,
                    color: isDestructive ? Colors.red[600] : Colors.grey[700],
                  ),
                ),
              ),
              if (!isDestructive)
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          '¿Cerrar sesión?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          '¿Estás seguro de que quieres cerrar sesión?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              final techProvider = context.read<TechnicianProvider>();
              techProvider.clear();
              
              await authProvider.signOut();
              
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }
}
