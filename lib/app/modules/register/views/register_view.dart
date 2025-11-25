import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        iconTheme: const IconThemeData(color: AppTheme.textColor),
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          children: [
            // --- Header ---
            const Text(
              'Buat Akun Baru',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Isi data di bawah untuk mendaftar',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),

            // --- Form Fields ---
            TextFormField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => v!.isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.emailController,
              decoration: const InputDecoration(
                  labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  !GetUtils.isEmail(v!) ? 'Format email tidak valid' : null,
            ),
            const SizedBox(height: 16),
            Obx(() => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.isPasswordHidden.value,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(controller.isPasswordHidden.value
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () => controller.isPasswordHidden.toggle(),
                    ),
                  ),
                  validator: (v) =>
                      v!.length < 8 ? 'Password minimal 8 karakter' : null,
                )),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.phoneController,
              decoration: const InputDecoration(
                  labelText: 'Nomor HP (Opsional)',
                  prefixIcon: Icon(Icons.phone_outlined)),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),

            // --- Role Selector ---
            const Text('Daftar sebagai:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildRoleSelector(),
            const SizedBox(height: 32),

            // --- Submit Button ---
            Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: controller.register,
                    child: const Text('Daftar'),
                  )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Widget untuk Pilihan Peran yang interaktif
  Widget _buildRoleSelector() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _RoleCard(
              icon: Icons.person_outline,
              label: "Pembeli",
              role: "guest",
              isSelected: controller.selectedRole.value == "guest",
              onTap: () => controller.selectedRole.value = "guest",
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _RoleCard(
              icon: Icons.store_outlined,
              label: "Penjual",
              role: "umkm",
              isSelected: controller.selectedRole.value == "umkm",
              onTap: () => controller.selectedRole.value = "umkm",
            ),
          ),
        ],
      ),
    );
  }
}

// Widget internal untuk kartu pilihan peran
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String role;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.label,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withValues(alpha: 0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 40,
                color: isSelected ? AppTheme.primaryColor : Colors.grey[700]),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primaryColor : Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
