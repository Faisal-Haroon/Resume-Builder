import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:resume_builder/models/resume_model.dart';

class ResumeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Save or update a resume
  Future<void> saveResume(ResumeModel resume) async {
    try {
      final userResumes = _usersCollection.doc(resume.userId).collection('resumes');
      
      if (resume.id.isEmpty) {
        // Create new
        final docRef = await userResumes.add(resume.toMap());
        resume.id = docRef.id;
        await docRef.update({'id': resume.id}); // Store the ID inside the doc as well
      } else {
        // Update existing
        resume.updatedAt = DateTime.now();
        await userResumes.doc(resume.id).update(resume.toMap());
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get all resumes for a user
  Stream<List<ResumeModel>> getUserResumes(String userId) {
    return _usersCollection
        .doc(userId)
        .collection('resumes')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ResumeModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Delete a resume
  Future<void> deleteResume(String userId, String resumeId) async {
    try {
      await _usersCollection
          .doc(userId)
          .collection('resumes')
          .doc(resumeId)
          .delete();
    } catch (e) {
      rethrow;
    }
  }
}
