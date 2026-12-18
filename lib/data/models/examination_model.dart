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
  final int? vaginalDeliveries;
  final int? cesareanDeliveries;
  final int? miscarriages;
  final String? menstrualPattern;
  final String? lmpDate;
  final String? eddDate;
  final String? eyeMovements;
  final String? eyeMovementsNote;
  final String? eyelidsOd;
  final String? eyelidsOs;
  final String? conjunctivaOd;
  final String? conjunctivaOs;
  final String? anteriorChamberOd;
  final String? anteriorChamberOs;
  final String? lensOd;
  final String? lensOs;
  final String? vitreousOd;
  final String? vitreousOs;
  final String? retinaExamOd;
  final String? retinaExamOs;
  final String? opticNerveOd;
  final String? opticNerveOs;
  final String? cdTextOd;
  final String? cdTextOs;
  final String? iopFindingOd;
  final String? iopFindingOs;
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
    this.vaginalDeliveries,
    this.cesareanDeliveries,
    this.miscarriages,
    this.menstrualPattern,
    this.lmpDate,
    this.eddDate,
    this.eyeMovements,
    this.eyeMovementsNote,
    this.eyelidsOd,
    this.eyelidsOs,
    this.conjunctivaOd,
    this.conjunctivaOs,
    this.anteriorChamberOd,
    this.anteriorChamberOs,
    this.lensOd,
    this.lensOs,
    this.vitreousOd,
    this.vitreousOs,
    this.retinaExamOd,
    this.retinaExamOs,
    this.opticNerveOd,
    this.opticNerveOs,
    this.cdTextOd,
    this.cdTextOs,
    this.iopFindingOd,
    this.iopFindingOs,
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
      'vaginal_deliveries': vaginalDeliveries,
      'cesarean_deliveries': cesareanDeliveries,
      'miscarriages': miscarriages,
      'menstrual_pattern': menstrualPattern,
      'lmp_date': lmpDate,
      'edd_date': eddDate,
      'eye_movements': eyeMovements,
      'eye_movements_note': eyeMovementsNote,
      'eyelids_od': eyelidsOd,
      'eyelids_os': eyelidsOs,
      'conjunctiva_od': conjunctivaOd,
      'conjunctiva_os': conjunctivaOs,
      'anterior_chamber_od': anteriorChamberOd,
      'anterior_chamber_os': anteriorChamberOs,
      'lens_od': lensOd,
      'lens_os': lensOs,
      'vitreous_od': vitreousOd,
      'vitreous_os': vitreousOs,
      'retina_exam_od': retinaExamOd,
      'retina_exam_os': retinaExamOs,
      'optic_nerve_od': opticNerveOd,
      'optic_nerve_os': opticNerveOs,
      'cd_text_od': cdTextOd,
      'cd_text_os': cdTextOs,
      'iop_finding_od': iopFindingOd,
      'iop_finding_os': iopFindingOs,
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
      vaginalDeliveries: (map['vaginal_deliveries'] as num?)?.toInt(),
      cesareanDeliveries: (map['cesarean_deliveries'] as num?)?.toInt(),
      miscarriages: (map['miscarriages'] as num?)?.toInt(),
      menstrualPattern: map['menstrual_pattern'] as String?,
      lmpDate: map['lmp_date'] as String?,
      eddDate: map['edd_date'] as String?,
      eyeMovements: map['eye_movements'] as String?,
      eyeMovementsNote: map['eye_movements_note'] as String?,
      eyelidsOd: map['eyelids_od'] as String?,
      eyelidsOs: map['eyelids_os'] as String?,
      conjunctivaOd: map['conjunctiva_od'] as String?,
      conjunctivaOs: map['conjunctiva_os'] as String?,
      anteriorChamberOd: map['anterior_chamber_od'] as String?,
      anteriorChamberOs: map['anterior_chamber_os'] as String?,
      lensOd: map['lens_od'] as String?,
      lensOs: map['lens_os'] as String?,
      vitreousOd: map['vitreous_od'] as String?,
      vitreousOs: map['vitreous_os'] as String?,
      retinaExamOd: map['retina_exam_od'] as String?,
      retinaExamOs: map['retina_exam_os'] as String?,
      opticNerveOd: map['optic_nerve_od'] as String?,
      opticNerveOs: map['optic_nerve_os'] as String?,
      cdTextOd: map['cd_text_od'] as String?,
      cdTextOs: map['cd_text_os'] as String?,
      iopFindingOd: map['iop_finding_od'] as String?,
      iopFindingOs: map['iop_finding_os'] as String?,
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
    int? vaginalDeliveries,
    int? cesareanDeliveries,
    int? miscarriages,
    String? menstrualPattern,
    String? lmpDate,
    String? eddDate,
    String? eyeMovements,
    String? eyeMovementsNote,
    String? eyelidsOd,
    String? eyelidsOs,
    String? conjunctivaOd,
    String? conjunctivaOs,
    String? anteriorChamberOd,
    String? anteriorChamberOs,
    String? lensOd,
    String? lensOs,
    String? vitreousOd,
    String? vitreousOs,
    String? retinaExamOd,
    String? retinaExamOs,
    String? opticNerveOd,
    String? opticNerveOs,
    String? cdTextOd,
    String? cdTextOs,
    String? iopFindingOd,
    String? iopFindingOs,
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
      vaginalDeliveries: vaginalDeliveries ?? this.vaginalDeliveries,
      cesareanDeliveries: cesareanDeliveries ?? this.cesareanDeliveries,
      miscarriages: miscarriages ?? this.miscarriages,
      menstrualPattern: menstrualPattern ?? this.menstrualPattern,
      lmpDate: lmpDate ?? this.lmpDate,
      eddDate: eddDate ?? this.eddDate,
      eyeMovements: eyeMovements ?? this.eyeMovements,
      eyeMovementsNote: eyeMovementsNote ?? this.eyeMovementsNote,
      eyelidsOd: eyelidsOd ?? this.eyelidsOd,
      eyelidsOs: eyelidsOs ?? this.eyelidsOs,
      conjunctivaOd: conjunctivaOd ?? this.conjunctivaOd,
      conjunctivaOs: conjunctivaOs ?? this.conjunctivaOs,
      anteriorChamberOd: anteriorChamberOd ?? this.anteriorChamberOd,
      anteriorChamberOs: anteriorChamberOs ?? this.anteriorChamberOs,
      lensOd: lensOd ?? this.lensOd,
      lensOs: lensOs ?? this.lensOs,
      vitreousOd: vitreousOd ?? this.vitreousOd,
      vitreousOs: vitreousOs ?? this.vitreousOs,
      retinaExamOd: retinaExamOd ?? this.retinaExamOd,
      retinaExamOs: retinaExamOs ?? this.retinaExamOs,
      opticNerveOd: opticNerveOd ?? this.opticNerveOd,
      opticNerveOs: opticNerveOs ?? this.opticNerveOs,
      cdTextOd: cdTextOd ?? this.cdTextOd,
      cdTextOs: cdTextOs ?? this.cdTextOs,
      iopFindingOd: iopFindingOd ?? this.iopFindingOd,
      iopFindingOs: iopFindingOs ?? this.iopFindingOs,
      createdAt: createdAt ?? this.createdAt,
      patientName: patientName ?? this.patientName,
    );
  }

  int get deliveryCount =>
      (vaginalDeliveries ?? 0) + (cesareanDeliveries ?? 0);
}
