class EmergencyContact {
  final String zoneNameBn;
  final String zoneNameEn;
  final String officeNameBn;
  final String officeNameEn;
  final String phoneNumber;

  const EmergencyContact({
    required this.zoneNameBn,
    required this.zoneNameEn,
    required this.officeNameBn,
    required this.officeNameEn,
    required this.phoneNumber,
  });

// Firebase যোগ করার সময় এই factory constructor ব্যবহার করুন
// factory EmergencyContact.fromFirestore(Map<String, dynamic> data) {
//   return EmergencyContact(
//     zoneNameBn: data['zoneNameBn'] ?? '',
//     zoneNameEn: data['zoneNameEn'] ?? '',
//     officeNameBn: data['officeNameBn'] ?? '',
//     officeNameEn: data['officeNameEn'] ?? '',
//     phoneNumber: data['phoneNumber'] ?? '',
//   );
// }
}

// =====================================================================
// CONTACT DATA
// ✅ public করা হয়েছে যাতে অন্য file থেকে access করা যায়
// =====================================================================
const List<EmergencyContact> allContacts = [

  // ===== হেডকোয়ার্টার / প্রধান অফিস =====
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'হেডকোয়ার্টার অভিযোগ কেন্দ্র (কানাইপুর)',
    officeNameEn: 'Headquarter Complaint Center (Kanaipur)',
    phoneNumber: '01769401140',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'তালমা অভিযোগ কেন্দ্র',
    officeNameEn: 'Talma Complaint Center',
    phoneNumber: '0176940145',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'গজারিয়া অভিযোগ কেন্দ্র',
    officeNameEn: 'Gazaria Complaint Center',
    phoneNumber: '01769401143',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'খলিল মন্ডল হাট অভিযোগ কেন্দ্র',
    officeNameEn: 'Khalil Mondol Hat Complaint Center',
    phoneNumber: '01769402062',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'ধুলদী অভিযোগ কেন্দ্র',
    officeNameEn: 'Duldi Complaint Center',
    phoneNumber: '01769402683',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'পিয়ারপুর অভিযোগ কেন্দ্র',
    officeNameEn: 'piyarpur Complaint Center',
    phoneNumber: '01769407561',
  ),
  EmergencyContact(
    zoneNameBn: 'প্রধান অফিস',
    zoneNameEn: 'Head Office',
    officeNameBn: 'কবিরপুর অভিযোগ কেন্দ্র',
    officeNameEn: 'Kabirpur Complaint Center',
    phoneNumber: '01769407769',
  ),

  // ===== বোয়ালমারী জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'বোয়ালমারী জোনাল অফিস',
    zoneNameEn: 'Boalmari Zonal Office',
    officeNameBn: 'বোয়ালমারী জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Boalmari Zonal Office Complaint Center',
    phoneNumber: '01769401146',
  ),
  EmergencyContact(
    zoneNameBn: 'বোয়ালমারী জোনাল অফিস',
    zoneNameEn: 'Boalmari Zonal Office',
    officeNameBn: 'মুজুরদিয়া অভিযোগ কেন্দ্র',
    officeNameEn: 'Mujurdia Complaint Center',
    phoneNumber: '01769407592',
  ),
  EmergencyContact(
    zoneNameBn: 'বোয়ালমারী জোনাল অফিস',
    zoneNameEn: 'Boalmari Zonal Office',
    officeNameBn: 'ময়েনদিয়া অভিযোগ কেন্দ্র',
    officeNameEn: 'Moyendia Complaint Center',
    phoneNumber: '01769407026',
  ),
  EmergencyContact(
    zoneNameBn: 'বোয়ালমারী জোনাল অফিস',
    zoneNameEn: 'Boalmari Zonal Office',
    officeNameBn: 'খরসূতী অভিযোগ কেন্দ্র',
    officeNameEn: 'Kharshuti Complaint Center',
    phoneNumber: '01769407654',
  ),

  // ===== নগরকান্দা জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'নগরকান্দা জোনাল অফিস',
    zoneNameEn: 'Nagarkanda Zonal Office',
    officeNameBn: 'নগরকান্দা জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Nagarkanda Zonal Office Complaint Center',
    phoneNumber: '01769401148',
  ),
  EmergencyContact(
    zoneNameBn: 'নগরকান্দা জোনাল অফিস',
    zoneNameEn: 'Nagarkanda Zonal Office',
    officeNameBn: 'হামিরদী অভিযোগ কেন্দ্র',
    officeNameEn: 'Hamirdi Complaint Center',
    phoneNumber: '01769401149',
  ),
  EmergencyContact(
    zoneNameBn: 'নগরকান্দা জোনাল অফিস',
    zoneNameEn: 'Nagarkanda Zonal Office',
    officeNameBn: 'চাঁদহাট অভিযোগ কেন্দ্র',
    officeNameEn: 'Chandhat Complaint Center',
    phoneNumber: '01704106558',
  ),

  // ===== মধুখালী জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'মধুখালী জোনাল অফিস',
    zoneNameEn: 'Madhukhali Zonal Office',
    officeNameBn: 'মধুখালী জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Madhukhali Zonal Office Complaint Center',
    phoneNumber: '01769401141',
  ),
  EmergencyContact(
    zoneNameBn: 'মধুখালী জোনাল অফিস',
    zoneNameEn: 'Madhukhali Zonal Office',
    officeNameBn: 'কামারখালী অভিযোগ কেন্দ্র',
    officeNameEn: 'Kamarkhali Complaint Center',
    phoneNumber: '01769407032',
  ),
  EmergencyContact(
    zoneNameBn: 'মধুখালী জোনাল অফিস',
    zoneNameEn: 'Madhukhali Zonal Office',
    officeNameBn: 'বোয়ালিয়া অভিযোগ কেন্দ্র',
    officeNameEn: 'Boalia Complaint Center',
    phoneNumber: '01769407562',
  ),

  // ===== ভাঙা জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'ভাঙা জোনাল অফিস',
    zoneNameEn: 'Bhanga Zonal Office',
    officeNameBn: 'ভাঙা জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Bhanga Zonal Office Complaint Center',
    phoneNumber: '01769401150',
  ),
  EmergencyContact(
    zoneNameBn: 'ভাঙা জোনাল অফিস',
    zoneNameEn: 'Bhanga Zonal Office',
    officeNameBn: 'আড়িয়াল খাঁ অভিযোগ কেন্দ্র',
    officeNameEn: 'Arial Khan Complaint Center',
    phoneNumber: '01769402684',
  ),

  // ===== চরভদ্রাসন সাব-জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'চরভদ্রাসন সাব-জোনাল অফিস',
    zoneNameEn: 'Charbhadrasan Sub-Zonal Office',
    officeNameBn: 'চরভদ্রাসন সাব-জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Charbhadrasan Sub-Zonal Office Complaint Center',
    phoneNumber: '01769401144',
  ),
  EmergencyContact(
    zoneNameBn: 'চরভদ্রাসন সাব-জোনাল অফিস',
    zoneNameEn: 'Charbhadrasan Sub-Zonal Office',
    officeNameBn: 'চরশালিপুর অভিযোগ কেন্দ্র',
    officeNameEn: 'Charshalipur Complaint Center',
    phoneNumber: '01769407770',
  ),

  // ===== সদরপুর সাব-জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'সদরপুর সাব-জোনাল অফিস',
    zoneNameEn: 'Sadarpur Sub-Zonal Office',
    officeNameBn: 'সদরপুর সাব-জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Sadarpur Sub-Zonal Office Complaint Center',
    phoneNumber: '01769403107',
  ),

  // ===== আলফাডাঙ্গা সাব-জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'আলফাডাঙ্গা সাব-জোনাল অফিস',
    zoneNameEn: 'Alfadanga Sub-Zonal Office',
    officeNameBn: 'আলফাডাঙ্গা সাব-জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Alfadanga Sub-Zonal Office Complaint Center',
    phoneNumber: '01769401147',
  ),
  EmergencyContact(
    zoneNameBn: 'আলফাডাঙ্গা সাব-জোনাল অফিস',
    zoneNameEn: 'Alfadanga Sub-Zonal Office',
    officeNameBn: 'বেড়িরবহাট অভিযোগ কেন্দ্র',
    officeNameEn: 'Berirbhat Complaint Center',
    phoneNumber: '01769407131',
  ),
  EmergencyContact(
    zoneNameBn: 'আলফাডাঙ্গা সাব-জোনাল অফিস',
    zoneNameEn: 'Alfadanga Sub-Zonal Office',
    officeNameBn: 'রূপাপাত অভিযোগ কেন্দ্র',
    officeNameEn: 'Rupapat Complaint Center',
    phoneNumber: '01769407771',
  ),

  // ===== সালথা সাব-জোনাল অফিস =====
  EmergencyContact(
    zoneNameBn: 'সালথা সাব-জোনাল অফিস',
    zoneNameEn: 'Saltha Sub-Zonal Office',
    officeNameBn: 'সালথা সাব-জোনাল অফিস অভিযোগ কেন্দ্র',
    officeNameEn: 'Saltha Sub-Zonal Office Complaint Center',
    phoneNumber: '01769401142',
  ),
  EmergencyContact(
    zoneNameBn: 'সালথা সাব-জোনাল অফিস',
    zoneNameEn: 'Saltha Sub-Zonal Office',
    officeNameBn: 'ফুলবাড়িয়া অভিযোগ কেন্দ্র',
    officeNameEn: 'Fulbaria Complaint Center',
    phoneNumber: '01769407685',
  ),
  EmergencyContact(
    zoneNameBn: 'সালথা সাব-জোনাল অফিস',
    zoneNameEn: 'Saltha Sub-Zonal Office',
    officeNameBn: 'নকুলকাটি অভিযোগ কেন্দ্র',
    officeNameEn: 'Nokulkati Complaint Center',
    phoneNumber: '01704108865',
  ),
];