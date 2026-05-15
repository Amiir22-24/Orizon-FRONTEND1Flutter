import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';

class AdminCreateAgentScreen extends StatelessWidget {
  const AdminCreateAgentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminCreateUserScreen(userType: 'agent');
  }
}
