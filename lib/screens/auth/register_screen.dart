import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sangsolidaire/config/constants.dart';
import 'package:sangsolidaire/config/routes.dart';
import 'package:sangsolidaire/providers/auth_provider.dart';
import 'package:sangsolidaire/services/location_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // ============================================================
  // 📝 CONTROLEURS DES CHAMPS
  // ============================================================

  // Contrôleurs des champs COMMUNS
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();

  // Contrôleurs des champs DONNEUR
  final _donorFullNameController = TextEditingController();
  final _donorAddressController = TextEditingController();

  // Contrôleurs des champs HÔPITAL
  final _hospitalNameController = TextEditingController();
  final _hospitalAddressController = TextEditingController();
  final _hospitalDirectorController = TextEditingController();
  final _hospitalLicenseController = TextEditingController();

  // ============================================================
  // 🔧 VARIABLES D'ÉTAT
  // ============================================================

  String _selectedRole = AppConstants.roleDonor;
  String? _selectedBloodGroup;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeTerms = false;
  String? _errorMessage;

  // Localisation
  final LocationService _locationService = LocationService();
  bool _isLocationLoading = false;
  double? _latitude;
  double? _longitude;

  // ============================================================
  // 🏗️ BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.red),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Créer un compte',
          style: TextStyle(color: Colors.red),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo
                _buildLogo(),
                const SizedBox(height: 24),

                // Message d'erreur
                if (_errorMessage != null) _buildErrorMessage(),

                // Sélection du rôle
                _buildRoleSelector(),
                const SizedBox(height: 20),

                // ═══════════════════════════════════════════════
                // 🔹 CHAMPS COMMUNS (Donneur + Hôpital)
                // ═══════════════════════════════════════════════
                _buildEmailField(),
                const SizedBox(height: 16),
                _buildPhoneField(),
                const SizedBox(height: 16),
                _buildPasswordField(),
                const SizedBox(height: 16),
                _buildConfirmPasswordField(),
                const SizedBox(height: 16),

                // ═══════════════════════════════════════════════
                // 🔹 CHAMPS SPÉCIFIQUES DONNEUR
                // ═══════════════════════════════════════════════
                if (_selectedRole == AppConstants.roleDonor) ...[
                  const Divider(color: Colors.red, thickness: 1),
                  const SizedBox(height: 8),
                  const Text(
                    '🩸 Informations du donneur',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDonorFullNameField(),
                  const SizedBox(height: 16),
                  _buildBloodGroupField(),
                  const SizedBox(height: 16),
                  _buildDonorAddressField(),
                  const SizedBox(height: 16),
                  _buildLocationButton(),
                ],

                // ═══════════════════════════════════════════════
                // 🔹 CHAMPS SPÉCIFIQUES HÔPITAL
                // ═══════════════════════════════════════════════
                if (_selectedRole == AppConstants.roleHospital) ...[
                  const Divider(color: Colors.blue, thickness: 1),
                  const SizedBox(height: 8),
                  const Text(
                    '🏥 Informations de l\'établissement',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildHospitalNameField(),
                  const SizedBox(height: 16),
                  _buildHospitalAddressField(),
                  const SizedBox(height: 16),
                  _buildHospitalDirectorField(),
                  const SizedBox(height: 16),
                  _buildHospitalLicenseField(),
                  const SizedBox(height: 16),
                  _buildLocationButton(),
                ],

                const SizedBox(height: 20),

                // Conditions d'utilisation
                _buildTermsCheckbox(),
                const SizedBox(height: 24),

                // Bouton d'inscription
                _buildRegisterButton(),
                const SizedBox(height: 16),

                // Lien vers connexion
                _buildLoginLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🎨 WIDGETS
  // ============================================================

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.bloodtype,
            size: 50,
            color: Colors.red,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'SangSolidaire',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        const Text(
          'Un don, une vie ❤️',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildRoleButton(
              label: '🩸 Donneur',
              role: AppConstants.roleDonor,
            ),
          ),
          Expanded(
            child: _buildRoleButton(
              label: '🏥 Hôpital',
              role: AppConstants.roleHospital,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton({required String label, required String role}) {
    final isSelected = _selectedRole == role;
    final color = role == AppConstants.roleHospital ? Colors.blue : Colors.red;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
          _selectedBloodGroup = null;
          _errorMessage = null;
          // Réinitialiser les champs spécifiques
          _hospitalNameController.clear();
          _hospitalDirectorController.clear();
          _hospitalLicenseController.clear();
          _donorFullNameController.clear();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 📧 CHAMPS COMMUNS
  // ============================================================

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Email *',
        prefixIcon: Icon(Icons.email),
        hintText: 'exemple@email.com',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer votre email';
        }
        if (!value.contains('@') || !value.contains('.')) {
          return 'Email invalide';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      decoration: const InputDecoration(
        labelText: 'Numéro de téléphone *',
        prefixIcon: Icon(Icons.phone),
        hintText: '(+223) 70 00 00 00',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer votre numéro de téléphone';
        }
        if (value.length < 8) {
          return 'Numéro invalide';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: 'Mot de passe *',
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        hintText: 'Minimum 6 caractères',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer un mot de passe';
        }
        if (value.length < 6) {
          return 'Le mot de passe doit contenir au moins 6 caractères';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      decoration: InputDecoration(
        labelText: 'Confirmer le mot de passe *',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez confirmer votre mot de passe';
        }
        if (value != _passwordController.text) {
          return 'Les mots de passe ne correspondent pas';
        }
        return null;
      },
    );
  }

  // ============================================================
  // 🩸 CHAMPS DONNEUR
  // ============================================================

  Widget _buildDonorFullNameField() {
    return TextFormField(
      controller: _donorFullNameController,
      decoration: const InputDecoration(
        labelText: 'Nom complet du donneur *',
        prefixIcon: Icon(Icons.person),
        hintText: 'Amadou Diallo',
      ),
      validator: (value) {
        if (_selectedRole == AppConstants.roleDonor) {
          if (value == null || value.isEmpty) {
            return 'Veuillez entrer votre nom complet';
          }
          if (value.length < 3) {
            return 'Le nom doit contenir au moins 3 caractères';
          }
        }
        return null;
      },
    );
  }

  Widget _buildBloodGroupField() {
    return DropdownButtonFormField<String>(
      value: _selectedBloodGroup,
      decoration: const InputDecoration(
        labelText: 'Groupe sanguin *',
        prefixIcon: Icon(Icons.bloodtype),
      ),
      hint: const Text('Sélectionnez votre groupe'),
      items: AppConstants.bloodGroups.map((String group) {
        return DropdownMenuItem<String>(
          value: group,
          child: Text(group),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedBloodGroup = value;
        });
      },
      validator: (value) {
        if (_selectedRole == AppConstants.roleDonor) {
          if (value == null || value.isEmpty) {
            return 'Veuillez sélectionner votre groupe sanguin';
          }
        }
        return null;
      },
    );
  }

  Widget _buildDonorAddressField() {
    return TextFormField(
      controller: _donorAddressController,
      decoration: const InputDecoration(
        labelText: 'Adresse du donneur',
        prefixIcon: Icon(Icons.home),
        hintText: 'Quartier, ville',
      ),
    );
  }

  // ============================================================
  // 🏥 CHAMPS HÔPITAL
  // ============================================================

  Widget _buildHospitalNameField() {
    return TextFormField(
      controller: _hospitalNameController,
      decoration: const InputDecoration(
        labelText: 'Nom de l\'établissement *',
        prefixIcon: Icon(Icons.local_hospital),
        hintText: 'Hôpital Régional de Gao',
      ),
      validator: (value) {
        if (_selectedRole == AppConstants.roleHospital) {
          if (value == null || value.isEmpty) {
            return 'Veuillez entrer le nom de l\'établissement';
          }
          if (value.length < 3) {
            return 'Le nom doit contenir au moins 3 caractères';
          }
        }
        return null;
      },
    );
  }

  Widget _buildHospitalAddressField() {
    return TextFormField(
      controller: _hospitalAddressController,
      decoration: const InputDecoration(
        labelText: 'Adresse de l\'hôpital *',
        prefixIcon: Icon(Icons.location_on),
        hintText: 'Avenue de la Santé, Gao',
      ),
      validator: (value) {
        if (_selectedRole == AppConstants.roleHospital) {
          if (value == null || value.isEmpty) {
            return 'Veuillez entrer l\'adresse de l\'hôpital';
          }
        }
        return null;
      },
    );
  }

  Widget _buildHospitalDirectorField() {
    return TextFormField(
      controller: _hospitalDirectorController,
      decoration: const InputDecoration(
        labelText: 'Nom du responsable *',
        prefixIcon: Icon(Icons.person_outline),
        hintText: 'Dr. Moussa Traoré',
      ),
      validator: (value) {
        if (_selectedRole == AppConstants.roleHospital) {
          if (value == null || value.isEmpty) {
            return 'Veuillez entrer le nom du responsable';
          }
        }
        return null;
      },
    );
  }

  Widget _buildHospitalLicenseField() {
    return TextFormField(
      controller: _hospitalLicenseController,
      decoration: const InputDecoration(
        labelText: 'Numéro d\'agrément',
        prefixIcon: Icon(Icons.badge),
        hintText: 'AG-2024-00123',
      ),
    );
  }

  // ============================================================
  // 📍 LOCALISATION
  // ============================================================

  Widget _buildLocationButton() {
    final color = _selectedRole == AppConstants.roleHospital
        ? Colors.blue
        : Colors.red;

    return ElevatedButton.icon(
      onPressed: _isLocationLoading ? null : _getCurrentLocation,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.shade50,
        foregroundColor: color.shade700,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.shade200),
        ),
      ),
      icon: _isLocationLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )
          : Icon(_latitude != null ? Icons.gps_fixed : Icons.gps_not_fixed),
      label: Text(
        _latitude != null
            ? '📍 Position enregistrée'
            : '📍 Obtenir la position GPS',
      ),
    );
  }

  // ============================================================
  // 📋 CONDITIONS
  // ============================================================

  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _agreeTerms,
          onChanged: (value) {
            setState(() {
              _agreeTerms = value ?? false;
            });
          },
          activeColor: _selectedRole == AppConstants.roleHospital
              ? Colors.blue
              : Colors.red,
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _agreeTerms = !_agreeTerms;
              });
            },
            child: const Text.rich(
              TextSpan(
                text: 'J\'accepte les ',
                style: TextStyle(color: Colors.grey),
                children: [
                  TextSpan(
                    text: 'conditions d\'utilisation',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: ' et la ',
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextSpan(
                    text: 'politique de confidentialité',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 🚀 BOUTON D'INSCRIPTION
  // ============================================================

  Widget _buildRegisterButton() {
    final color = _selectedRole == AppConstants.roleHospital
        ? Colors.blue
        : Colors.red;

    return ElevatedButton(
      onPressed: _isLoading ? null : _register,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _isLoading
          ? const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Text(
              _selectedRole == AppConstants.roleHospital
                  ? '🏥 Créer le compte hôpital'
                  : '🩸 Créer mon compte donneur',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Déjà un compte ?'),
        TextButton(
          onPressed: () {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          },
          child: const Text(
            'Se connecter',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 📍 MÉTHODES
  // ============================================================

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocationLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.getCurrentLocation(context);
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _isLocationLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '📍 Position trouvée : ${_latitude?.toStringAsFixed(4)}, ${_longitude?.toStringAsFixed(4)}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLocationLoading = false;
        _errorMessage = 'Impossible d\'obtenir la position: $e';
      });
    }
  }

  // ============================================================
  // 📝 MÉTHODE D'INSCRIPTION AVEC GESTION DES STATUTS
  // ============================================================

  void _register() async {
    // Vérifier le formulaire
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Vérifier les conditions
    if (!_agreeTerms) {
      setState(() {
        _errorMessage = 'Veuillez accepter les conditions d\'utilisation';
      });
      return;
    }

    // Vérification spécifique DONNEUR
    if (_selectedRole == AppConstants.roleDonor) {
      if (_selectedBloodGroup == null) {
        setState(() {
          _errorMessage = 'Veuillez sélectionner votre groupe sanguin';
        });
        return;
      }
    }

    // Vérification spécifique HÔPITAL
    if (_selectedRole == AppConstants.roleHospital) {
      // La localisation est obligatoire pour l'hôpital
      if (_latitude == null || _longitude == null) {
        setState(() {
          _errorMessage = 'Veuillez enregistrer la position GPS de l\'hôpital';
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // ============================================================
      // PRÉPARER LES DONNÉES SELON LE RÔLE
      // ============================================================

      Map<String, dynamic> userData;

      if (_selectedRole == AppConstants.roleDonor) {
        // 🔹 Données DONNEUR - Compte ACTIF directement
        userData = {
          'fullName': _donorFullNameController.text.trim(),
          'role': _selectedRole,
          'phoneNumber': _phoneController.text.trim(),
          'bloodGroup': _selectedBloodGroup,
          'address': _donorAddressController.text.trim(),
          'latitude': _latitude ?? 0.0,
          'longitude': _longitude ?? 0.0,
          'status': 'actif', // ✅ Donneur : actif directement
        };
      } else {
        // 🔹 Données HÔPITAL - Compte EN ATTENTE de validation
        userData = {
          'fullName': _hospitalNameController.text.trim(),
          'role': _selectedRole,
          'phoneNumber': _phoneController.text.trim(),
          'hospitalName': _hospitalNameController.text.trim(),
          'hospitalAddress': _hospitalAddressController.text.trim(),
          'directorName': _hospitalDirectorController.text.trim(),
          'licenseNumber': _hospitalLicenseController.text.trim(),
          'latitude': _latitude ?? 0.0,
          'longitude': _longitude ?? 0.0,
          'status': 'en_attente', // ⚠️ HÔPITAL : en attente de validation
          'rejectionReason': null,
          'approvedAt': null,
          'approvedBy': null,
        };
      }

      // Appeler le service d'authentification
      final user = await authProvider.register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        userData,
      );

      if (user != null && mounted) {
        // ✅ Inscription réussie
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _selectedRole == AppConstants.roleHospital
                  ? '✅ Hôpital enregistré, en attente de validation !'
                  : '✅ Compte créé avec succès !',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // ═══════════════════════════════════════════════════════
        // 🚀 REDIRECTION SELON LE RÔLE ET LE STATUT
        // ═══════════════════════════════════════════════════════

        if (_selectedRole == AppConstants.roleHospital) {
          // 🔹 HÔPITAL → Page d'attente de validation
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.waitingValidation,
          );
        } else {
          // 🔹 DONNEUR → Dashboard donneur
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.donorHome,
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Erreur lors de la création du compte';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // 🧹 DISPOSE
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _donorFullNameController.dispose();
    _donorAddressController.dispose();
    _hospitalNameController.dispose();
    _hospitalAddressController.dispose();
    _hospitalDirectorController.dispose();
    _hospitalLicenseController.dispose();
    super.dispose();
  }
}