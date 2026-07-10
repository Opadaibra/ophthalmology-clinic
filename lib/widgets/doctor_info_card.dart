import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../data/models/doctor_model.dart';

class DoctorInfoCard extends StatelessWidget {
  final DoctorModel? doctor;
  final VoidCallback onEdit;

  DoctorInfoCard({
    super.key,
    required this.doctor,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          // صورة الطبيب
          _buildAvatar(d),
          SizedBox(width: 16),
          // المعلومات
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d?.fullName ?? 'د. اسم الطبيب',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (d?.specialization?.isNotEmpty == true) ...[
                  SizedBox(height: 2),
                  Text(
                    d!.specialization!,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: Color(0xCCFFFFFF),
                    ),
                  ),
                ],
                if (d?.licenseNumber?.isNotEmpty == true) ...[
                  SizedBox(height: 2),
                  Text(
                    'رخصة: ${d!.licenseNumber}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: Color(0x99FFFFFF),
                    ),
                  ),
                ],
                SizedBox(height: 6),
                Row(
                  children: [
                    if (d?.phone?.isNotEmpty == true)
                      _infoChip(Icons.phone, d!.phone!),
                    if (d?.phone?.isNotEmpty == true && d?.email?.isNotEmpty == true)
                      SizedBox(width: 8),
                    if (d?.email?.isNotEmpty == true)
                      _infoChip(Icons.email_outlined, d!.email!),
                  ],
                ),
                if (d?.clinicName?.isNotEmpty == true) ...[
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.local_hospital_outlined, size: 13, color: Color(0xAAFFFFFF)),
                      SizedBox(width: 4),
                      Text(
                        d!.clinicName!,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Color(0xAAFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // زر التعديل
          IconButton(
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, color: Colors.white, size: 20),
            tooltip: 'تعديل معلومات الطبيب',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(DoctorModel? doctor) {
    if (doctor?.profileImagePath?.isNotEmpty == true) {
      return CircleAvatar(
        radius: 30,
        backgroundImage: AssetImage(doctor!.profileImagePath!),
        backgroundColor: Colors.white.withOpacity(0.2),
      );
    }
    return CircleAvatar(
      radius: 30,
      backgroundColor: Colors.white.withOpacity(0.2),
      child: Text(
        doctor?.fullName.isNotEmpty == true
            ? doctor!.fullName.replaceAll('د. ', '').substring(0, 1)
            : 'ط',
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white70),
        SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
