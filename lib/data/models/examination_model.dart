class ExaminationModel {
  final int? id;
  final int patientId;
  final String examinationDate;
  final String? chiefComplaint;
  final String? symptomDuration;
  final String? diagnosisCode;
  final String? diagnosisType;
  final String? diagnosisNotes;
  final String? visitSummary;
  final String? radiologyExam;
  final String? labExam;
  final String? investigations;
  final String? treatment;

  // العين اليمنى (OD)
  final String? odUcvaFar;
  final String? odUcvaNear;
  final String? odPresentingVaFar;
  final String? odPresentingVaNear;
  final double? odAutorefractorSph;
  final double? odAutorefractorCyl;
  final double? odAutorefractorAxis;
  final double? odSubjectiveSph;
  final double? odSubjectiveCyl;
  final double? odSubjectiveAxis;
  final double? odAdd;
  final double? odNearCyl;
  final double? odNearAxis;

  // العين اليسرى (OS)
  final String? osUcvaFar;
  final String? osUcvaNear;
  final String? osPresentingVaFar;
  final String? osPresentingVaNear;
  final double? osAutorefractorSph;
  final double? osAutorefractorCyl;
  final double? osAutorefractorAxis;
  final double? osSubjectiveSph;
  final double? osSubjectiveCyl;
  final double? osSubjectiveAxis;
  final double? osAdd;
  final double? osNearCyl;
  final double? osNearAxis;

  // حقول قراءة الكمبيوتر المستقلة (شلل المطابقة + ADD)
  final double? odCycloSph;
  final double? odCycloCyl;
  final double? odCycloAxis;
  final double? odAutoAdd;
  final double? osCycloSph;
  final double? osCycloCyl;
  final double? osCycloAxis;
  final double? osAutoAdd;

  // فحوصات متخصصة
  final double? iopOd;
  final double? iopOs;
  final String? iopDevice;
  final String? iopTime;
  final String? slitLampFindings;
  final String? fundusFindings;
  final String? opticDiscOd;
  final String? opticDiscOs;
  final double? cupDiscRatioOd;
  final double? cupDiscRatioOs;
  final String? maculaOd;
  final String? maculaOs;
  final String? retinaVesselsOd;
  final String? retinaVesselsOs;
  final String? notes;
  final String? createdAt;

  // اسم المريض (للعرض فقط، غير مخزن في الجدول)
  final String? patientName;

  const ExaminationModel({
    this.id,
    required this.patientId,
    required this.examinationDate,
    this.chiefComplaint,
    this.symptomDuration,
    this.diagnosisCode,
    this.diagnosisType,
    this.diagnosisNotes,
    this.visitSummary,
    this.radiologyExam,
    this.labExam,
    this.investigations,
    this.treatment,
    this.odUcvaFar,
    this.odUcvaNear,
    this.odPresentingVaFar,
    this.odPresentingVaNear,
    this.odAutorefractorSph,
    this.odAutorefractorCyl,
    this.odAutorefractorAxis,
    this.odSubjectiveSph,
    this.odSubjectiveCyl,
    this.odSubjectiveAxis,
    this.odAdd,
    this.odNearCyl,
    this.odNearAxis,
    this.osUcvaFar,
    this.osUcvaNear,
    this.osPresentingVaFar,
    this.osPresentingVaNear,
    this.osAutorefractorSph,
    this.osAutorefractorCyl,
    this.osAutorefractorAxis,
    this.osSubjectiveSph,
    this.osSubjectiveCyl,
    this.osSubjectiveAxis,
    this.osAdd,
    this.osNearCyl,
    this.osNearAxis,
    this.odCycloSph,
    this.odCycloCyl,
    this.odCycloAxis,
    this.odAutoAdd,
    this.osCycloSph,
    this.osCycloCyl,
    this.osCycloAxis,
    this.osAutoAdd,
    this.iopOd,
    this.iopOs,
    this.iopDevice,
    this.iopTime,
    this.slitLampFindings,
    this.fundusFindings,
    this.opticDiscOd,
    this.opticDiscOs,
    this.cupDiscRatioOd,
    this.cupDiscRatioOs,
    this.maculaOd,
    this.maculaOs,
    this.retinaVesselsOd,
    this.retinaVesselsOs,
    this.notes,
    this.createdAt,
    this.patientName,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'patient_id': patientId,
      'examination_date': examinationDate,
      'chief_complaint': chiefComplaint,
      'symptom_duration': symptomDuration,
      'diagnosis_code': diagnosisCode,
      'diagnosis_type': diagnosisType,
      'diagnosis_notes': diagnosisNotes,
      'visit_summary': visitSummary,
      'radiology_exam': radiologyExam,
      'lab_exam': labExam,
      'investigations': investigations,
      'treatment': treatment,
      'od_ucva_far': odUcvaFar,
      'od_ucva_near': odUcvaNear,
      'od_presenting_va_far': odPresentingVaFar,
      'od_presenting_va_near': odPresentingVaNear,
      'od_autorefractor_sph': odAutorefractorSph,
      'od_autorefractor_cyl': odAutorefractorCyl,
      'od_autorefractor_axis': odAutorefractorAxis,
      'od_subjective_sph': odSubjectiveSph,
      'od_subjective_cyl': odSubjectiveCyl,
      'od_subjective_axis': odSubjectiveAxis,
      'od_add': odAdd,
      'od_near_cyl': odNearCyl,
      'od_near_axis': odNearAxis,
      'os_ucva_far': osUcvaFar,
      'os_ucva_near': osUcvaNear,
      'os_presenting_va_far': osPresentingVaFar,
      'os_presenting_va_near': osPresentingVaNear,
      'os_autorefractor_sph': osAutorefractorSph,
      'os_autorefractor_cyl': osAutorefractorCyl,
      'os_autorefractor_axis': osAutorefractorAxis,
      'os_subjective_sph': osSubjectiveSph,
      'os_subjective_cyl': osSubjectiveCyl,
      'os_subjective_axis': osSubjectiveAxis,
      'os_add': osAdd,
      'os_near_cyl': osNearCyl,
      'os_near_axis': osNearAxis,
      'od_cyclo_sph': odCycloSph,
      'od_cyclo_cyl': odCycloCyl,
      'od_cyclo_axis': odCycloAxis,
      'od_auto_add': odAutoAdd,
      'os_cyclo_sph': osCycloSph,
      'os_cyclo_cyl': osCycloCyl,
      'os_cyclo_axis': osCycloAxis,
      'os_auto_add': osAutoAdd,
      'iop_od': iopOd,
      'iop_os': iopOs,
      'iop_device': iopDevice,
      'iop_time': iopTime,
      'slit_lamp_findings': slitLampFindings,
      'fundus_findings': fundusFindings,
      'optic_disc_od': opticDiscOd,
      'optic_disc_os': opticDiscOs,
      'cup_disc_ratio_od': cupDiscRatioOd,
      'cup_disc_ratio_os': cupDiscRatioOs,
      'macula_od': maculaOd,
      'macula_os': maculaOs,
      'retina_vessels_od': retinaVesselsOd,
      'retina_vessels_os': retinaVesselsOs,
      'notes': notes,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory ExaminationModel.fromMap(Map<String, dynamic> map) {
    return ExaminationModel(
      id: map['id'] as int?,
      patientId: map['patient_id'] as int? ?? 0,
      examinationDate: map['examination_date'] as String? ?? '',
      chiefComplaint: map['chief_complaint'] as String?,
      symptomDuration: map['symptom_duration'] as String?,
      diagnosisCode: map['diagnosis_code'] as String?,
      diagnosisType: map['diagnosis_type'] as String?,
      diagnosisNotes: map['diagnosis_notes'] as String?,
      visitSummary: map['visit_summary'] as String?,
      radiologyExam: map['radiology_exam'] as String?,
      labExam: map['lab_exam'] as String?,
      investigations: map['investigations'] as String?,
      treatment: map['treatment'] as String?,
      odUcvaFar: map['od_ucva_far'] as String?,
      odUcvaNear: map['od_ucva_near'] as String?,
      odPresentingVaFar: map['od_presenting_va_far'] as String?,
      odPresentingVaNear: map['od_presenting_va_near'] as String?,
      odAutorefractorSph: (map['od_autorefractor_sph'] as num?)?.toDouble(),
      odAutorefractorCyl: (map['od_autorefractor_cyl'] as num?)?.toDouble(),
      odAutorefractorAxis: (map['od_autorefractor_axis'] as num?)?.toDouble(),
      odSubjectiveSph: (map['od_subjective_sph'] as num?)?.toDouble(),
      odSubjectiveCyl: (map['od_subjective_cyl'] as num?)?.toDouble(),
      odSubjectiveAxis: (map['od_subjective_axis'] as num?)?.toDouble(),
      odAdd: (map['od_add'] as num?)?.toDouble(),
      odNearCyl: (map['od_near_cyl'] as num?)?.toDouble(),
      odNearAxis: (map['od_near_axis'] as num?)?.toDouble(),
      osUcvaFar: map['os_ucva_far'] as String?,
      osUcvaNear: map['os_ucva_near'] as String?,
      osPresentingVaFar: map['os_presenting_va_far'] as String?,
      osPresentingVaNear: map['os_presenting_va_near'] as String?,
      osAutorefractorSph: (map['os_autorefractor_sph'] as num?)?.toDouble(),
      osAutorefractorCyl: (map['os_autorefractor_cyl'] as num?)?.toDouble(),
      osAutorefractorAxis: (map['os_autorefractor_axis'] as num?)?.toDouble(),
      osSubjectiveSph: (map['os_subjective_sph'] as num?)?.toDouble(),
      osSubjectiveCyl: (map['os_subjective_cyl'] as num?)?.toDouble(),
      osSubjectiveAxis: (map['os_subjective_axis'] as num?)?.toDouble(),
      osAdd: (map['os_add'] as num?)?.toDouble(),
      osNearCyl: (map['os_near_cyl'] as num?)?.toDouble(),
      osNearAxis: (map['os_near_axis'] as num?)?.toDouble(),
      odCycloSph: (map['od_cyclo_sph'] as num?)?.toDouble(),
      odCycloCyl: (map['od_cyclo_cyl'] as num?)?.toDouble(),
      odCycloAxis: (map['od_cyclo_axis'] as num?)?.toDouble(),
      odAutoAdd: (map['od_auto_add'] as num?)?.toDouble(),
      osCycloSph: (map['os_cyclo_sph'] as num?)?.toDouble(),
      osCycloCyl: (map['os_cyclo_cyl'] as num?)?.toDouble(),
      osCycloAxis: (map['os_cyclo_axis'] as num?)?.toDouble(),
      osAutoAdd: (map['os_auto_add'] as num?)?.toDouble(),
      iopOd: (map['iop_od'] as num?)?.toDouble(),
      iopOs: (map['iop_os'] as num?)?.toDouble(),
      iopDevice: map['iop_device'] as String?,
      iopTime: map['iop_time'] as String?,
      slitLampFindings: map['slit_lamp_findings'] as String?,
      fundusFindings: map['fundus_findings'] as String?,
      opticDiscOd: map['optic_disc_od'] as String?,
      opticDiscOs: map['optic_disc_os'] as String?,
      cupDiscRatioOd: (map['cup_disc_ratio_od'] as num?)?.toDouble(),
      cupDiscRatioOs: (map['cup_disc_ratio_os'] as num?)?.toDouble(),
      maculaOd: map['macula_od'] as String?,
      maculaOs: map['macula_os'] as String?,
      retinaVesselsOd: map['retina_vessels_od'] as String?,
      retinaVesselsOs: map['retina_vessels_os'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String?,
      patientName: map['patient_name'] as String?,
    );
  }

  ExaminationModel copyWith({
    int? id,
    int? patientId,
    String? examinationDate,
    String? chiefComplaint,
    String? symptomDuration,
    String? diagnosisCode,
    String? diagnosisType,
    String? diagnosisNotes,
    String? visitSummary,
    String? radiologyExam,
    String? labExam,
    String? investigations,
    String? treatment,
    String? odUcvaFar,
    String? odUcvaNear,
    String? odPresentingVaFar,
    String? odPresentingVaNear,
    double? odAutorefractorSph,
    double? odAutorefractorCyl,
    double? odAutorefractorAxis,
    double? odSubjectiveSph,
    double? odSubjectiveCyl,
    double? odSubjectiveAxis,
    double? odAdd,
    double? odNearCyl,
    double? odNearAxis,
    String? osUcvaFar,
    String? osUcvaNear,
    String? osPresentingVaFar,
    String? osPresentingVaNear,
    double? osAutorefractorSph,
    double? osAutorefractorCyl,
    double? osAutorefractorAxis,
    double? osSubjectiveSph,
    double? osSubjectiveCyl,
    double? osSubjectiveAxis,
    double? osAdd,
    double? osNearCyl,
    double? osNearAxis,
    double? odCycloSph,
    double? odCycloCyl,
    double? odCycloAxis,
    double? odAutoAdd,
    double? osCycloSph,
    double? osCycloCyl,
    double? osCycloAxis,
    double? osAutoAdd,
    double? iopOd,
    double? iopOs,
    String? iopDevice,
    String? iopTime,
    String? slitLampFindings,
    String? fundusFindings,
    String? opticDiscOd,
    String? opticDiscOs,
    double? cupDiscRatioOd,
    double? cupDiscRatioOs,
    String? maculaOd,
    String? maculaOs,
    String? retinaVesselsOd,
    String? retinaVesselsOs,
    String? notes,
    String? createdAt,
    String? patientName,
  }) {
    return ExaminationModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      examinationDate: examinationDate ?? this.examinationDate,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      symptomDuration: symptomDuration ?? this.symptomDuration,
      diagnosisCode: diagnosisCode ?? this.diagnosisCode,
      diagnosisType: diagnosisType ?? this.diagnosisType,
      diagnosisNotes: diagnosisNotes ?? this.diagnosisNotes,
      visitSummary: visitSummary ?? this.visitSummary,
      radiologyExam: radiologyExam ?? this.radiologyExam,
      labExam: labExam ?? this.labExam,
      investigations: investigations ?? this.investigations,
      treatment: treatment ?? this.treatment,
      odUcvaFar: odUcvaFar ?? this.odUcvaFar,
      odUcvaNear: odUcvaNear ?? this.odUcvaNear,
      odPresentingVaFar: odPresentingVaFar ?? this.odPresentingVaFar,
      odPresentingVaNear: odPresentingVaNear ?? this.odPresentingVaNear,
      odAutorefractorSph: odAutorefractorSph ?? this.odAutorefractorSph,
      odAutorefractorCyl: odAutorefractorCyl ?? this.odAutorefractorCyl,
      odAutorefractorAxis: odAutorefractorAxis ?? this.odAutorefractorAxis,
      odSubjectiveSph: odSubjectiveSph ?? this.odSubjectiveSph,
      odSubjectiveCyl: odSubjectiveCyl ?? this.odSubjectiveCyl,
      odSubjectiveAxis: odSubjectiveAxis ?? this.odSubjectiveAxis,
      odAdd: odAdd ?? this.odAdd,
      odNearCyl: odNearCyl ?? this.odNearCyl,
      odNearAxis: odNearAxis ?? this.odNearAxis,
      osUcvaFar: osUcvaFar ?? this.osUcvaFar,
      osUcvaNear: osUcvaNear ?? this.osUcvaNear,
      osPresentingVaFar: osPresentingVaFar ?? this.osPresentingVaFar,
      osPresentingVaNear: osPresentingVaNear ?? this.osPresentingVaNear,
      osAutorefractorSph: osAutorefractorSph ?? this.osAutorefractorSph,
      osAutorefractorCyl: osAutorefractorCyl ?? this.osAutorefractorCyl,
      osAutorefractorAxis: osAutorefractorAxis ?? this.osAutorefractorAxis,
      osSubjectiveSph: osSubjectiveSph ?? this.osSubjectiveSph,
      osSubjectiveCyl: osSubjectiveCyl ?? this.osSubjectiveCyl,
      osSubjectiveAxis: osSubjectiveAxis ?? this.osSubjectiveAxis,
      osAdd: osAdd ?? this.osAdd,
      osNearCyl: osNearCyl ?? this.osNearCyl,
      osNearAxis: osNearAxis ?? this.osNearAxis,
      odCycloSph: odCycloSph ?? this.odCycloSph,
      odCycloCyl: odCycloCyl ?? this.odCycloCyl,
      odCycloAxis: odCycloAxis ?? this.odCycloAxis,
      odAutoAdd: odAutoAdd ?? this.odAutoAdd,
      osCycloSph: osCycloSph ?? this.osCycloSph,
      osCycloCyl: osCycloCyl ?? this.osCycloCyl,
      osCycloAxis: osCycloAxis ?? this.osCycloAxis,
      osAutoAdd: osAutoAdd ?? this.osAutoAdd,
      iopOd: iopOd ?? this.iopOd,
      iopOs: iopOs ?? this.iopOs,
      iopDevice: iopDevice ?? this.iopDevice,
      iopTime: iopTime ?? this.iopTime,
      slitLampFindings: slitLampFindings ?? this.slitLampFindings,
      fundusFindings: fundusFindings ?? this.fundusFindings,
      opticDiscOd: opticDiscOd ?? this.opticDiscOd,
      opticDiscOs: opticDiscOs ?? this.opticDiscOs,
      cupDiscRatioOd: cupDiscRatioOd ?? this.cupDiscRatioOd,
      cupDiscRatioOs: cupDiscRatioOs ?? this.cupDiscRatioOs,
      maculaOd: maculaOd ?? this.maculaOd,
      maculaOs: maculaOs ?? this.maculaOs,
      retinaVesselsOd: retinaVesselsOd ?? this.retinaVesselsOd,
      retinaVesselsOs: retinaVesselsOs ?? this.retinaVesselsOs,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      patientName: patientName ?? this.patientName,
    );
  }
}
