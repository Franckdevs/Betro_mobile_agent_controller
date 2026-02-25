import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:betro_agent_controller/screens/login_page.dart';
import 'package:betro_agent_controller/services/auth_service.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          'Aide & Support',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildSectionHeader('Centre d\'aide'),
            const SizedBox(height: 16),
            _buildInfoCard(
              icon: Icons.help_outline,
              title: 'Comment ça marche ?',
              description:
                  'Découvrez comment utiliser l\'application en quelques étapes simples.',
              onTap: () {
                // Navigation vers la page d'aide détaillée
                _showHelpDialog(context);
              },
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              icon: Icons.video_library,
              title: 'Tutoriels vidéo',
              description:
                  'Regardez nos tutoriels pour une prise en main rapide.',
              onTap: () {
                // Lien vers les tutoriels vidéo
                _launchURL('https://example.com/tutoriels');
              },
            ),
            const SizedBox(height: 30),

            // _buildSectionHeader('Support technique'),
            // const SizedBox(height: 16),
            // _buildContactOption(
            //   icon: Icons.phone,
            //   title: 'Appeler le support',
            //   subtitle: '+261 XX XXX XX XX',
            //   onTap: () => _launchURL('tel:+261XXXXXXXX'),
            // ),
            // const Divider(),
            // _buildContactOption(
            //   icon: Icons.email,
            //   title: 'Envoyer un email',
            //   subtitle: 'support@betro.mg',
            //   onTap: () => _launchURL('mailto:support@betro.mg'),
            // ),
            const SizedBox(height: 30),
            _buildSectionHeader('Questions fréquentes'),
            const SizedBox(height: 8),
            _buildFAQItem(
              question: 'Comment réinitialiser mon mot de passe ?',
              answer:
                  'Allez dans "Modifier le mot de passe" dans les paramètres de votre compte.',
            ),
            _buildFAQItem(
              question: 'Comment contacter un administrateur ?',
              answer:
                  'Utilisez les coordonnées de support ci-dessus ou envoyez un email à admin@betro.mg',
            ),
            _buildFAQItem(
              question: 'L\'application ne se met pas à jour',
              answer:
                  'Vérifiez votre connexion internet ou réinstallez l\'application depuis le store.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      color: Colors.green, // Ajout de la couleur de fond verte
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.black87)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: Colors.black87,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer, style: TextStyle(color: Colors.grey[700])),
        ),
      ],
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Impossible d\'ouvrir $url';
    }
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            width: MediaQuery.of(context).size.width * 0.9,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Guide d\'utilisation',
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildHelpStep(
                    '1. Configuration initiale',
                    'L\'administrateur doit vous inscrire via le tableau de bord web avant votre première utilisation.',
                  ),
                  _buildHelpStep(
                    '2. Validation des billets',
                    'Scannez le QR code des voyageurs pour valider leur billet rapidement et efficacement.',
                  ),
                  _buildHelpStep(
                    '3. Saisie manuelle',
                    'Si le QR code n\'est pas disponible, vous pouvez saisir manuellement le code de réservation dans la section prévue à cet effet.',
                  ),
                  _buildHelpStep(
                    '4. Gestion du compte',
                    'Modifiez votre mot de passe dans les paramètres pour sécuriser votre compte.',
                  ),
                  _buildHelpStep(
                    '5. Historique',
                    'Consultez l\'historique des réservations scannées et des clients dans les sections dédiées.',
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('J\'ai compris'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpStep(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(fontSize: 14.0, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Colors.black26),
        ],
      ),
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Text(
            'Déconnexion',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout_rounded, color: Colors.orange, size: 48),
              SizedBox(height: 16),
              Text(
                'Êtes-vous sûr de vouloir vous déconnecter ?',
                style: TextStyle(color: Colors.black54, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      AuthService.logout().then((_) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Déconnexion'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
