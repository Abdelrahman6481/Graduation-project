import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:cic_hub/l10n/l10n.dart';
import '../../theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic>? studentData;

  const ProfilePage({super.key, this.studentData});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  // Function to show edit dialog
  void _showEditDialog(BuildContext context, String phone) {
    final _phoneController = TextEditingController(text: phone);
    final _passwordController = TextEditingController();
    final _confirmPasswordController = TextEditingController();
    String _completePhoneNumber = phone;
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(context.l10n.editPersonalInformation),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Phone Field
                    IntlPhoneField(
                      decoration: InputDecoration(
                        labelText: context.l10n.phoneNumber,
                        border: OutlineInputBorder(),
                      ),
                      initialValue: phone,
                      initialCountryCode: 'EG',
                      onChanged: (phoneNumber) {
                        _completePhoneNumber = phoneNumber.completeNumber;
                      },
                    ),
                    SizedBox(height: 16),

                    // Password Field
                    TextField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: context.l10n.newPassword,
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                    ),
                    SizedBox(height: 16),

                    // Confirm Password Field
                    TextField(
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: context.l10n.confirmPassword,
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.cancel),
                ),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brandFill(context),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        // The password fields are optional: leaving them empty
                        // only updates the phone number.
                        if (_passwordController.text.isNotEmpty &&
                            _passwordController.text.length < 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.l10n.passwordMustBeAtLeast6Characters,
                              ),
                            ),
                          );
                          return;
                        }

                        if (_passwordController.text.isNotEmpty &&
                            _passwordController.text !=
                                _confirmPasswordController.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.l10n.passwordsDoNotMatch)),
                          );
                          return;
                        }

                        // Update data
                        setState(() {
                          _isLoading = true;
                        });

                        try {
                          await _firestoreService.updateStudentPhone(
                            studentId: widget.studentData!['id'],
                            phone: _completePhoneNumber,
                          );

                          // Passwords are managed by Firebase Authentication:
                          // a reset link is emailed instead of storing one.
                          final String newPassword = _passwordController.text;
                          if (newPassword.isNotEmpty) {
                            await AuthService().sendPasswordReset(
                              (widget.studentData!['email'] ?? '').toString(),
                            );
                          }

                          if (!context.mounted) return;

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                newPassword.isEmpty
                                    ? 'Information updated successfully'
                                    : 'Phone updated. Check your email for a password reset link.',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Error: $e')));
                        } finally {
                          if (context.mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        }
                      },
                      child: Text(context.l10n.save),
                    ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Default values if no data is provided
    final String name = widget.studentData?['name'] ?? 'Student Name';
    final String major = widget.studentData?['major'] ?? 'Computer Science';
    final String email = widget.studentData?['email'] ?? 'student@example.com';
    final String phone = widget.studentData?['phone'] ?? 'Not provided';
    final String address = widget.studentData?['address'] ?? 'Not provided';
    final String college = widget.studentData?['collegeName'] ?? 'CIC';
    final String id = widget.studentData?['id']?.toString() ?? 'Not assigned';
    final int level = widget.studentData?['level'] ?? 1;
    final int credits = widget.studentData?['credits'] ?? 0;
    final double gpa =
        widget.studentData?['gpa'] != null
            ? (widget.studentData!['gpa'] is int
                ? (widget.studentData!['gpa'] as int).toDouble()
                : widget.studentData!['gpa'] as double)
            : 0.0;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
            onPressed: () => _showEditDialog(context, phone),
            tooltip: context.l10n.editPersonalInformation,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            FadeInDown(
              duration: Duration(milliseconds: 500),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/profile.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '$major Student',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatusCard('GPA', gpa.toStringAsFixed(2)),
                        SizedBox(width: 20),
                        _buildStatusCard('Level', level.toString()),
                        SizedBox(width: 20),
                        _buildStatusCard('Credits', credits.toString()),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),

            // Information Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.personalInformation,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  FadeInLeft(
                    child: _buildInfoCard(
                      Icons.school,
                      'Academic Information',
                      [
                        {'College': college},
                        {'Major': major},
                        {'Student ID': id},
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  FadeInRight(
                    child: Stack(
                      children: [
                        _buildInfoCard(
                          Icons.location_on,
                          'Contact Information',
                          [
                            {'Email': email},
                            {'Phone': phone},
                            {'Address': address},
                          ],
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: InkWell(
                            onTap: () => _showEditDialog(context, phone),
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  FadeInLeft(
                    child: _buildInfoCard(
                      Icons.school_outlined,
                      'Academic Status',
                      [
                        {'Current Level': 'Level $level'},
                        {'Total Credits': '$credits Credits'},
                        {'Current GPA': gpa.toStringAsFixed(2)},
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.softSurface(context),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: 5),
          Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String title,
    List<Map<String, String>> items,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 15),
          ...items.map(
            (item) => _buildInfoItem(item.keys.first, item.values.first),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14)),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
