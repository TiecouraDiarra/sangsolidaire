import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sangsolidaire/config/routes.dart';
import 'package:sangsolidaire/models/alert.dart';
import 'package:sangsolidaire/providers/auth_provider.dart';

class HospitalDashboardScreen extends StatefulWidget {
  const HospitalDashboardScreen({super.key});

  @override
  State<HospitalDashboardScreen> createState() =>
      _HospitalDashboardScreenState();
}

class _HospitalDashboardScreenState extends State<HospitalDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardHomeTab(),
    const CreateAlertTab(),
    const AlertsHistoryTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    // Vérifier si l'utilisateur est connecté
    if (user == null) {
      return const Center(child: Text('Veuillez vous connecter'));
    }

    // Vérifier le statut de l'hôpital
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Erreur: ${snapshot.error}')),
          );
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'en_attente';

          // ═══════════════════════════════════════════════════
          // 🚨 CAS 1 : Compte en attente
          // ═══════════════════════════════════════════════════
          if (status == 'en_attente') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.waitingValidation,
              );
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // ═══════════════════════════════════════════════════
          // 🚨 CAS 2 : Compte rejeté
          // ═══════════════════════════════════════════════════
          if (status == 'rejeté') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.accountRejected,
              );
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // ═══════════════════════════════════════════════════
          // ✅ CAS 3 : Compte approuvé → Afficher le dashboard
          // ═══════════════════════════════════════════════════
          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  const Icon(Icons.local_hospital, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    data['hospitalName'] ?? 'Dashboard Hôpital',
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
              actions: [
                // Badge de statut
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade700,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Validé',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    _logout(context);
                  },
                ),
              ],
            ),
            body: _pages[_selectedIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.blue,
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard),
                  label: 'Accueil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_alert),
                  label: 'Nouvelle alerte',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: 'Historique',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // Créer une alerte rapide
                setState(() {
                  _selectedIndex = 1;
                });
              },
              backgroundColor: Colors.red,
              child: const Icon(Icons.add_alert, color: Colors.white),
            ),
          );
        }

        // Si le document n'existe pas
        return const Scaffold(
          body: Center(child: Text('Utilisateur non trouvé')),
        );
      },
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).signOut();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 📊 TAB 1 : ACCUEIL / DASHBOARD
// ============================================================

class DashboardHomeTab extends StatelessWidget {
  const DashboardHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bienvenue
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.blue, Colors.blueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '👋 Bonjour',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.fullName ?? 'Hôpital',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Statistiques
          const Text(
            '📊 Statistiques',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // StreamBuilder pour les statistiques
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('alerts')
                .where('hospitalId', isEqualTo: user?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final alerts = snapshot.data?.docs ?? [];
              final activeAlerts = alerts.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data['isActive'] == true;
              }).length;

              final totalAlerts = alerts.length;

              // Compter les dons confirmés
              int totalDonations = 0;
              for (var doc in alerts) {
                final data = doc.data() as Map<String, dynamic>;
                final confirmedDonors = List<String>.from(data['confirmedDonors'] ?? []);
                totalDonations += confirmedDonors.length;
              }

              return Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Alertes actives',
                      activeAlerts.toString(),
                      Icons.notifications_active,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Total alertes',
                      totalAlerts.toString(),
                      Icons.history,
                      Colors.blue,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('donors')
                      .where('isAvailable', isEqualTo: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;
                    return _buildStatCard(
                      'Donneurs disponibles',
                      count.toString(),
                      Icons.people,
                      Colors.green,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Dons effectués',
                  '0', // Sera mis à jour avec un Stream
                  Icons.bloodtype,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Alertes récentes
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🚨 Alertes récentes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('alerts')
                .where('hospitalId', isEqualTo: user?.uid)
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Erreur: ${snapshot.error}'));
              }

              final alerts = snapshot.data?.docs ?? [];

              if (alerts.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Column(
                      children: [
                        Icon(Icons.notifications_off, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          'Aucune alerte créée',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: alerts.length,
                itemBuilder: (context, index) {
                  final doc = alerts[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final alert = Alert.fromFirestore(data, doc.id);

                  return _buildAlertCard(alert);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(Alert alert) {
    Color priorityColor;
    String priorityLabel;

    switch (alert.priority) {
      case AlertPriority.critique:
        priorityColor = Colors.red;
        priorityLabel = 'CRITIQUE';
        break;
      case AlertPriority.eleve:
        priorityColor = Colors.orange;
        priorityLabel = 'ÉLEVÉ';
        break;
      case AlertPriority.normal:
        priorityColor = Colors.blue;
        priorityLabel = 'NORMAL';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: priorityColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            alert.isActive ? Icons.notifications_active : Icons.check_circle,
            color: alert.isActive ? priorityColor : Colors.green,
          ),
        ),
        title: Text(
          'Groupe ${alert.bloodGroup} - ${alert.quantityNeeded} poches',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${alert.timeAgo} • ${alert.responseCount} réponses',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: priorityColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            priorityLabel,
            style: TextStyle(
              color: priorityColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: () {
          // Naviguer vers le détail de l'alerte
          // Navigator.pushNamed(context, AppRoutes.alertDetail, arguments: alert.id);
        },
      ),
    );
  }
}

// ============================================================
// ➕ TAB 2 : CRÉER UNE ALERTE
// ============================================================

class CreateAlertTab extends StatefulWidget {
  const CreateAlertTab({super.key});

  @override
  State<CreateAlertTab> createState() => _CreateAlertTabState();
}

class _CreateAlertTabState extends State<CreateAlertTab> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedBloodGroup;
  AlertPriority _selectedPriority = AlertPriority.normal;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '📝 Nouvelle alerte de don',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Remplissez les informations ci-dessous pour lancer une alerte.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // Groupe sanguin
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: const InputDecoration(
                  labelText: 'Groupe sanguin *',
                  prefixIcon: Icon(Icons.bloodtype),
                  border: OutlineInputBorder(),
                ),
                hint: const Text('Sélectionnez un groupe'),
                items: const [
                  DropdownMenuItem(value: 'A+', child: Text('A+')),
                  DropdownMenuItem(value: 'A-', child: Text('A-')),
                  DropdownMenuItem(value: 'B+', child: Text('B+')),
                  DropdownMenuItem(value: 'B-', child: Text('B-')),
                  DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                  DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                  DropdownMenuItem(value: 'O+', child: Text('O+')),
                  DropdownMenuItem(value: 'O-', child: Text('O-')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedBloodGroup = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez sélectionner un groupe sanguin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Quantité
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nombre de poches nécessaires *',
                  prefixIcon: Icon(Icons.bloodtype),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le nombre de poches';
                  }
                  if (int.tryParse(value) == null || int.parse(value) < 1) {
                    return 'Entrez un nombre valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Priorité
              const Text(
                'Niveau d\'urgence *',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPriorityButton(
                    label: 'CRITIQUE',
                    priority: AlertPriority.critique,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 8),
                  _buildPriorityButton(
                    label: 'ÉLEVÉ',
                    priority: AlertPriority.eleve,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  _buildPriorityButton(
                    label: 'NORMAL',
                    priority: AlertPriority.normal,
                    color: Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnel)',
                  hintText: 'Détails sur l\'urgence, le patient, etc.',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Bouton d'envoi
              ElevatedButton(
                onPressed: _isLoading ? null : _createAlert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        '🚨 LANCER L\'ALERTE',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityButton({
    required String label,
    required AlertPriority priority,
    required Color color,
  }) {
    final isSelected = _selectedPriority == priority;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPriority = priority;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createAlert() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      // Récupérer les données de l'hôpital
      final hospitalDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final hospitalData = hospitalDoc.data() as Map<String, dynamic>;

      // Créer l'alerte
      final alertData = {
        'hospitalId': user.uid,
        'hospitalName': hospitalData['hospitalName'] ?? 'Hôpital',
        'hospitalAddress': hospitalData['hospitalAddress'] ?? '',
        'bloodGroup': _selectedBloodGroup,
        'quantityNeeded': int.parse(_quantityController.text),
        'priority': _selectedPriority.toString(),
        'description': _descriptionController.text.trim(),
        'latitude': hospitalData['latitude'] ?? 0.0,
        'longitude': hospitalData['longitude'] ?? 0.0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': null,
        'respondedDonors': [],
        'confirmedDonors': [],
        'responseCount': 0,
      };

      await FirebaseFirestore.instance
          .collection('alerts')
          .add(alertData);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Alerte créée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        // Réinitialiser le formulaire
        setState(() {
          _selectedBloodGroup = null;
          _quantityController.clear();
          _descriptionController.clear();
          _selectedPriority = AlertPriority.normal;
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

// ============================================================
// 📋 TAB 3 : HISTORIQUE DES ALERTES
// ============================================================

class AlertsHistoryTab extends StatelessWidget {
  const AlertsHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('alerts')
            .where('hospitalId', isEqualTo: user?.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          final alerts = snapshot.data?.docs ?? [];

          if (alerts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune alerte',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final doc = alerts[index];
              final data = doc.data() as Map<String, dynamic>;
              final alert = Alert.fromFirestore(data, doc.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: alert.isActive
                        ? Colors.red.withOpacity(0.1)
                        : Colors.green.withOpacity(0.1),
                    child: Icon(
                      alert.isActive
                          ? Icons.notifications_active
                          : Icons.check_circle,
                      color: alert.isActive ? Colors.red : Colors.green,
                    ),
                  ),
                  title: Text(
                    'Groupe ${alert.bloodGroup} - ${alert.quantityNeeded} poches',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${alert.timeAgo} • ${alert.responseCount} réponses'),
                      Text(
                        '${alert.confirmedDonors.length} dons confirmés',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: alert.priorityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          alert.priorityLabel,
                          style: TextStyle(
                            color: alert.priorityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.isActive ? 'Actif' : 'Fermé',
                        style: TextStyle(
                          fontSize: 10,
                          color: alert.isActive ? Colors.green : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// 👤 TAB 4 : PROFIL
// ============================================================

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Erreur de chargement'));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_hospital,
                  size: 50,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                data['hospitalName'] ?? 'Nom non défini',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                data['email'] ?? 'Email non défini',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // Informations
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildProfileRow(
                        'Responsable',
                        data['directorName'] ?? 'Non renseigné',
                      ),
                      _buildDivider(),
                      _buildProfileRow(
                        'Téléphone',
                        data['phoneNumber'] ?? 'Non renseigné',
                      ),
                      _buildDivider(),
                      _buildProfileRow(
                        'Adresse',
                        data['hospitalAddress'] ?? 'Non renseignée',
                      ),
                      _buildDivider(),
                      _buildProfileRow(
                        'Agrément',
                        data['licenseNumber'] ?? 'Non renseigné',
                      ),
                      _buildDivider(),
                      _buildProfileRow(
                        'Statut',
                        _getStatusLabel(data['status'] ?? 'en_attente'),
                        color: _getStatusColor(data['status'] ?? 'en_attente'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 8);
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approuvé':
        return '✅ Approuvé';
      case 'en_attente':
        return '⏳ En attente';
      case 'rejeté':
        return '❌ Rejeté';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approuvé':
        return Colors.green;
      case 'en_attente':
        return Colors.orange;
      case 'rejeté':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}