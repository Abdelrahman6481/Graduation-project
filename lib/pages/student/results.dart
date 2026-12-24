import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/firestore_service.dart';
import '../../services/student_directory.dart';
import 'package:cic_hub/l10n/l10n.dart';
import '../../theme/app_theme.dart';

class ResultsPage extends StatefulWidget {
  final Map<String, dynamic>? student;

  const ResultsPage({super.key, this.student});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  int _studentId = 0;
  String _studentName = '';
  double _cgpa = 0.0;
  int _totalCredits = 0;
  double _totalPoints = 0.0;

  List<String> _semesters = [];
  Map<String, List<Map<String, dynamic>>> _results = {};

  @override
  void initState() {
    super.initState();
    //! هنعمل تاب كنترولر بتاب واحد في الأول عشان نتجنب إيرور الـ late initialization
    _tabController = TabController(length: 1, vsync: this);
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      //! هنجيب الـ ID بتاع الطالب - لو موجود في الـ widget هناخده، لو مش موجود هنجيبه من الـ shared preferences
      if (widget.student != null && widget.student!['id'] != null) {
        _studentId = int.tryParse(widget.student!['id'].toString()) ?? 0;
        _studentName = widget.student!['name']?.toString() ?? 'Student';
      } else {
        final prefs = await SharedPreferences.getInstance();
        _studentId = prefs.getInt('studentId') ?? 0;
        _studentName = prefs.getString('studentName') ?? 'Student';
      }

      if (_studentId == 0) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      //! هنجيب بيانات الطالب من الفايرستور
      final student = await _firestoreService.getStudent(_studentId);
      if (student == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      //! هنعمل ماب عشان ننظم النتايج حسب الترم
      Map<String, List<Map<String, dynamic>>> resultsBySemester = {};

      //! الخطوة الأولى: هنجيب النتايج اللي تم الموافقة عليها من الأدمن
      final approvedGrades = await _firestoreService.getApprovedGrades(
        _studentId,
        studentUid: StudentDirectory.currentUid,
      );

      if (approvedGrades.isNotEmpty) {
        for (var grade in approvedGrades) {
          //! هنعمل فورمات للترم مع السنة الدراسية
          String semester = '${grade['semester']} ${grade['academicYear']}';
          if (!resultsBySemester.containsKey(semester)) {
            resultsBySemester[semester] = [];
          }

          //! هنجيب تفاصيل المادة
          final courseId = int.tryParse(grade['courseId'].toString()) ?? 0;
          String courseName = grade['courseName'] ?? 'Unknown Course';
          String courseCode = grade['courseCode'] ?? '';

          //! هنجيب درجات الطالب
          final gradeData = grade['grades'] as Map<String, dynamic>? ?? {};
          final letterGrade = gradeData['letterGrade'] ?? '-';
          final totalGrade = (gradeData['total'] as num?)?.toDouble() ?? 0.0;

          //! هنضيف النتيجة للماب بتاع النتايج
          resultsBySemester[semester]!.add({
            'course': courseName,
            'code': courseCode,
            'grade': letterGrade,
            'points': _getGradePoints(letterGrade),
            'credits': 3, // Default credits value if not specified
            'status': _getGradePoints(letterGrade) >= 1.0 ? 'Passed' : 'Failed',
            'totalGrade': totalGrade,
            'publishedDate':
                grade['submissionDate'], // Timestamp when submitted
            'approvedByAdmin': true,
          });
        }
      }

      //! الخطوة الثانية: هنحاول نجيب النتايج المنشورة من كوليكشن studentResults
      final publishedResults = await _firestoreService
          .getStudentAcademicResults(
            _studentId,
            studentUid: StudentDirectory.currentUid,
          );

      //! هنجهز النتايج المنشورة من كوليكشن studentResults
      if (publishedResults.isNotEmpty) {
        for (var result in publishedResults) {
          // هنشوف بس النتايج اللي اتنشرت فعلاً
          if (result['isPublished'] != true) continue;

          //! هنعمل فورمات للترم مع السنة الدراسية
          String semester = '${result['semester']} ${result['academicYear']}';
          if (!resultsBySemester.containsKey(semester)) {
            resultsBySemester[semester] = [];
          }

          //! هنجيب تفاصيل المادة
          final courseId = int.tryParse(result['courseId'].toString()) ?? 0;
          String courseName = result['courseName'] ?? 'Unknown Course';
          String courseCode = result['courseCode'] ?? '';
          int courseCredits =
              int.tryParse(result['courseCredits'].toString()) ?? 0;

          //! نتحقق إذا كان هذا الكورس موجود بالفعل في النتائج من الخطوة الأولى
          bool courseAlreadyExists = resultsBySemester[semester]!.any(
            (item) =>
                item['code'] == courseCode && item['course'] == courseName,
          );

          //! نتخطى هذا الكورس إذا كان موجود بالفعل (لأن الموافق عليه من الأدمن أحدث)
          if (courseAlreadyExists) continue;

          //! هنحول نتيجة الفايرستور للفورمات المناسب
          resultsBySemester[semester]!.add({
            'course': courseName,
            'code': courseCode,
            'grade': result['letterGrade'] ?? '-',
            'points': _getGradePoints(result['letterGrade'] ?? '-'),
            'credits': courseCredits,
            'status':
                _getGradePoints(result['letterGrade'] ?? '-') >= 1.0
                    ? 'Passed'
                    : 'Failed',
            'totalGrade': (result['totalGrade'] as num?)?.toDouble() ?? 0.0,
            'publishedDate':
                result['updatedAt'], // Store publish date for sorting if needed
            'approvedByAdmin': false,
          });
        }
      }

      //! الخطوة الثالثة: لو مفيش نتايج منشورة أو كباك أب، هنجرب نجيب من student.academicResults
      final academicResults = student.academicResults ?? [];
      if (resultsBySemester.isEmpty && academicResults.isNotEmpty) {
        //! هنجهز النتايج من student.academicResults
        for (var result in academicResults) {
          String semester = '${result['semester']} ${result['academicYear']}';
          if (!resultsBySemester.containsKey(semester)) {
            resultsBySemester[semester] = [];
          }

          //! نتحقق إذا كان هذا الكورس موجود بالفعل في النتائج السابقة
          String courseCode = result['courseCode'] ?? '';
          String courseName = result['courseName'] ?? '';

          bool courseAlreadyExists = resultsBySemester[semester]!.any(
            (item) =>
                item['code'] == courseCode && item['course'] == courseName,
          );

          //! نتخطى هذا الكورس إذا كان موجود بالفعل
          if (courseAlreadyExists) continue;

          resultsBySemester[semester]!.add({
            'course': courseName,
            'code': courseCode,
            'grade': result['grade'],
            'points': _getGradePoints(result['grade']),
            'credits': result['credits'],
            'status':
                _getGradePoints(result['grade']) >= 1.0 ? 'Passed' : 'Failed',
            'totalGrade': result['totalGrade'],
            'approvedByAdmin': false,
          });
        }
      }

      //! هنحدث الستيت بالنتايج ونحسب الإحصائيات
      setState(() {
        _results = resultsBySemester;
        _semesters =
            resultsBySemester.keys.toList()..sort(
              (a, b) => b.compareTo(a),
            ); //! هنرتب الترمات بحيث الأحدث يكون الأول

        if (student.gpa > 0) {
          //! هنستخدم بيانات الطالب لو موجودة
          _cgpa = student.gpa;
          _totalCredits = student.credits;
          _totalPoints = student.totalPoints.toDouble();
        } else {
          //! هنحسب من النتايج لو بيانات الطالب مفيهاش GPA
          _calculateOverallStats();
        }

        _isLoading = false;
      });

      //! هنحدث التاب كنترولر بالعدد الصحيح للتابات
      if (mounted) {
        setState(() {
          //! هنتأكد إن عندنا تاب واحد على الأقل، حتى لو مفيش ترمات
          final int tabCount = _semesters.isNotEmpty ? _semesters.length : 1;

          //! هنتخلص من الكنترولر القديم قبل ما نعمل واحد جديد
          _tabController.dispose();

          //! هنعمل كنترولر جديد بالعدد الصحيح للتابات
          _tabController = TabController(length: tabCount, vsync: this);
        });
      }
    } catch (e) {
      //! حصل إيرور في تحميل نتايج الطالب
      print('Error loading student results: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  //! دي الفنكشن اللي بتحسب الإحصائيات الكلية للطالب (المعدل التراكمي والساعات المعتمدة)
  void _calculateOverallStats() {
    double totalPoints = 0;
    int totalCredits = 0;

    _results.forEach((semester, courses) {
      for (var course in courses) {
        totalPoints +=
            (course['points'] as double) * (course['credits'] as int);
        totalCredits += course['credits'] as int;
      }
    });

    setState(() {
      _totalPoints = totalPoints;
      _totalCredits = totalCredits;
      _cgpa = totalCredits > 0 ? totalPoints / totalCredits : 0.0;
    });
  }

  //! دي الفنكشن اللي بتحول التقدير (A, B, C) لنقاط (4.0, 3.0, 2.0)
  double _getGradePoints(String grade) {
    switch (grade) {
      case 'A':
        return 4.0;
      case 'A-':
        return 3.7;
      case 'B+':
        return 3.3;
      case 'B':
        return 3.0;
      case 'B-':
        return 2.7;
      case 'C+':
        return 2.3;
      case 'C':
        return 2.0;
      case 'C-':
        return 1.7;
      case 'D+':
        return 1.3;
      case 'D':
        return 1.0;
      case 'F':
        return 0.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.brandFill(context),
          elevation: 0,
          title: Text(context.l10n.academicResults,
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.brandFill(context),
        elevation: 0,
        title: Text(context.l10n.academicResults,
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadStudentData,
            tooltip: context.l10n.refreshResults2,
          ),
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: () {
              // Implement download functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.downloadFeatureComingSoon)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_semesters.isNotEmpty) _buildSemesterTabs(),
          _buildCGPA(),
          Expanded(
            child:
                _semesters.isEmpty
                    ? _buildEmptyState()
                    : TabBarView(
                      controller: _tabController,
                      children:
                          _semesters.map((semester) {
                            return _buildResultsList(semester);
                          }).toList(),
                    ),
          ),
        ],
      ),
    );
  }

  //! دي الفنكشن اللي بتبني تابات الترمات
  Widget _buildSemesterTabs() {
    return Container(
      color: Theme.of(context).colorScheme.primary,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        tabs:
            _semesters.map((semester) {
              return Tab(
                child: Text(
                  semester,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  //! دي الفنكشن اللي بتبني جزء المعدل التراكمي
  Widget _buildCGPA() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(context.l10n.cumulativeGPA,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            _cgpa.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCGPAInfo('Total Credits', _totalCredits.toString()),
              Container(
                height: 20,
                width: 1,
                color: Colors.white24,
                margin: const EdgeInsets.symmetric(horizontal: 20),
              ),
              _buildCGPAInfo('Total Points', _totalPoints.toStringAsFixed(1)),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            _studentName,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // دي الفنكشن اللي بتبني معلومات المعدل التراكمي (الساعات والنقاط)
  Widget _buildCGPAInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // دي الفنكشن اللي بتبني قائمة النتايج للترم
  Widget _buildResultsList(String semester) {
    List<Map<String, dynamic>>? semesterResults = _results[semester];

    if (semesterResults == null || semesterResults.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: semesterResults.length + 1, // +1 for semester summary
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildSemesterSummary(semesterResults);
        }
        return FadeInUp(
          duration: Duration(milliseconds: 300 + ((index - 1) * 100)),
          child: _buildResultCard(semesterResults[index - 1]),
        );
      },
    );
  }

  // دي الفنكشن اللي بتبني ملخص الترم (المعدل الفصلي والساعات)
  Widget _buildSemesterSummary(List<Map<String, dynamic>> results) {
    double totalPoints = 0;
    int totalCredits = 0;

    for (var result in results) {
      totalPoints += (result['points'] as double) * (result['credits'] as int);
      totalCredits += result['credits'] as int;
    }

    double gpa = totalCredits > 0 ? totalPoints / totalCredits : 0.0;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [Colors.red.shade800, Theme.of(context).colorScheme.primary],
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.semesterGPA,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  gpa.toStringAsFixed(2),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Credits: $totalCredits',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  'Points: ${totalPoints.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //! دي الفنكشن اللي بتبني كارت النتيجة لكل مادة
  Widget _buildResultCard(Map<String, dynamic> result) {
    // Determine color based on grade
    Color gradeColor;
    switch (result['grade']) {
      case 'A':
        gradeColor = Colors.green;
        break;
      case 'B':
        gradeColor = Colors.blue;
        break;
      case 'C':
        gradeColor = Colors.orange;
        break;
      case 'D':
        gradeColor = Colors.deepOrange;
        break;
      default:
        gradeColor = Colors.red;
    }

    final bool isApprovedByAdmin = result['approvedByAdmin'] == true;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: gradeColor.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result['course'] ?? 'Unknown Course',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result['code'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: gradeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: gradeColor, width: 1),
                  ),
                  child: Text(
                    result['grade'] ?? '-',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: gradeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${context.l10n.credits}: ${result['credits']}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Points: ${result['points']}',
                  style: const TextStyle(fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                        result['status'] == 'Passed'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          result['status'] == 'Passed'
                              ? Colors.green
                              : Colors.red,
                    ),
                  ),
                  child: Text(
                    result['status'] ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          result['status'] == 'Passed'
                              ? Colors.green
                              : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Total Grade: ${result['totalGrade']?.toStringAsFixed(1) ?? "0.0"}/100',
                  style: const TextStyle(fontSize: 14),
                ),
                if (isApprovedByAdmin)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified,
                            size: 14,
                            color: Colors.blue.shade800,
                          ),
                          const SizedBox(width: 4),
                          Text(context.l10n.verified,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //! دي الفنكشن اللي بتعرض تفاصيل النتيجة لما ندوس على الكارت
  void _showResultDetails(Map<String, dynamic> result) {
    //! هنعمل فورمات لتاريخ النشر لو موجود
    String publishDate = '';
    if (result['publishedDate'] != null) {
      try {
        if (result['publishedDate'] is Timestamp) {
          final date = (result['publishedDate'] as Timestamp).toDate();
          publishDate = '${date.day}/${date.month}/${date.year}';
        }
      } catch (e) {
        //! حصل إيرور في فورمات تاريخ النشر
        print('Error formatting publish date: $e');
      }
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(result['course']),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Course Code: ${result['code']}'),
                const SizedBox(height: 8),
                Row(
                  children: [Text(context.l10n.grade2), _buildGradeChip(result['grade'])],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Score: ${result['totalGrade']?.toStringAsFixed(1) ?? "N/A"}',
                ),
                const SizedBox(height: 8),
                Text('${context.l10n.credits}: ${result['credits']}'),
                const SizedBox(height: 8),
                Text('Status: ${result['status']}'),
                if (publishDate.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Published: $publishDate',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
                if (result['instructorName'] != null &&
                    result['instructorName'].toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${context.l10n.instructor}: ${result['instructorName']}',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.close),
              ),
            ],
          ),
    );
  }

  // دي الفنكشن اللي بتبني شكل التقدير (A, B, C) في الكارت
  Widget _buildGradeChip(String grade) {
    Color chipColor;
    if (grade.startsWith('A')) {
      chipColor = Colors.green;
    } else if (grade.startsWith('B')) {
      chipColor = Colors.blue;
    } else if (grade.startsWith('C')) {
      chipColor = Colors.orange;
    } else {
      chipColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color.fromRGBO(
          chipColor.red,
          chipColor.green,
          chipColor.blue,
          0.1,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color.fromRGBO(
            chipColor.red,
            chipColor.green,
            chipColor.blue,
            0.5,
          ),
          width: 1,
        ),
      ),
      child: Text(
        grade,
        style: TextStyle(
          color: chipColor,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildResultInfo(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  //! دي الفنكشن اللي بتبني الشاشة الفاضية لما مفيش نتايج
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 80, color: AppTheme.softBorder(context)),
          const SizedBox(height: 16),
          Text(context.l10n.noResultsAvailable,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(context.l10n.resultsWillAppearHereOncePublished,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
