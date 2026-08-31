class ResumeModel {
  String id;
  String userId;
  String title;
  
  // Personal Info
  String fullName;
  String email;
  String phone;
  String location;
  String linkedin;
  String github;
  String summary;

  // Other sections (we will expand these later)
  List<Map<String, dynamic>> education;
  List<Map<String, dynamic>> experience;
  List<String> skills;
  List<Map<String, dynamic>> projects;
  
  // Career Goal
  String targetRole;
  
  String selectedTemplate;
  DateTime updatedAt;

  ResumeModel({
    required this.id,
    required this.userId,
    this.title = 'New Resume',
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.linkedin = '',
    this.github = '',
    this.summary = '',
    this.education = const [],
    this.experience = const [],
    this.skills = const [],
    this.projects = const [],
    this.targetRole = '',
    this.selectedTemplate = 'modern',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'location': location,
      'linkedin': linkedin,
      'github': github,
      'summary': summary,
      'education': education,
      'experience': experience,
      'skills': skills,
      'projects': projects,
      'targetRole': targetRole,
      'selectedTemplate': selectedTemplate,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ResumeModel.fromMap(Map<String, dynamic> map, String docId) {
    return ResumeModel(
      id: docId,
      userId: map['userId'] ?? '',
      title: map['title'] ?? 'Untitled Resume',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      linkedin: map['linkedin'] ?? '',
      github: map['github'] ?? '',
      summary: map['summary'] ?? '',
      education: List<Map<String, dynamic>>.from(map['education'] ?? []),
      experience: List<Map<String, dynamic>>.from(map['experience'] ?? []),
      skills: List<String>.from(map['skills'] ?? []),
      projects: List<Map<String, dynamic>>.from(map['projects'] ?? []),
      targetRole: map['targetRole'] ?? '',
      selectedTemplate: map['selectedTemplate'] ?? 'modern',
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : DateTime.now(),
    );
  }
}
