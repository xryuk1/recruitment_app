import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../data/models/job.dart';
import '../../providers/application_provider.dart';
import '../../core/widgets/custom_button.dart';

class JobDetailsScreen extends StatefulWidget {
  final Job job;

  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  final TextEditingController _coverLetterController = TextEditingController();
  Uint8List? _selectedCvBytes;
  String? _selectedCvName;

  @override
  void dispose() {
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _pickCV() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _selectedCvBytes = result.files.single.bytes;

        _selectedCvName = result.files.single.name;
      });

      if (_selectedCvBytes == null &&
          result.files.single.path != null &&
          !kIsWeb) {

        _selectedCvBytes = await File(result.files.single.path!).readAsBytes();
      }
    }
  }

  Future<void> _applyToJob() async {
    if (_selectedCvBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner votre CV'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final applicationProvider = context.read<ApplicationProvider>();
    final success = await applicationProvider.applyToJob(
      jobId: widget.job.id,
      cvBytes: _selectedCvBytes!,
      cvFilename: _selectedCvName ?? 'cv.pdf',
      coverLetter: _coverLetterController.text.trim().isNotEmpty
          ? _coverLetterController.text.trim()
          : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Candidature envoyée avec succès !'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            applicationProvider.errorMessage ?? 'Erreur lors de la candidature',
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _showApplyDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [

            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Postuler',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.job.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'CV (PDF) *',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickCV,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.borderColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.upload_file,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedCvName ?? 'Sélectionner votre CV',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Format PDF uniquement',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppTheme.textSecondaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Lettre de motivation (optionnel)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _coverLetterController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText:
                            'Parlez-nous de vous et de votre motivation...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppTheme.borderColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Consumer<ApplicationProvider>(
                      builder: (context, applicationProvider, _) {
                        return CustomButton(
                          text: 'Envoyer ma candidature',
                          onPressed: _applyToJob,
                          isLoading: applicationProvider.isLoading,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.job.companyLogo != null)
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                widget.job.companyLogo!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.business),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          widget.job.title,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.job.companyName ?? 'Entreprise',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildInfoCard(
                        icon: Icons.work_outline,
                        label: 'Contrat',
                        value: widget.job.contract,
                        widthPercentage: 0.45,
                      ),
                      _buildInfoCard(
                        icon: Icons.location_on_outlined,
                        label: 'Lieu',
                        value: widget.job.city ?? widget.job.location,
                        widthPercentage: 0.45,
                      ),
                      _buildInfoCard(
                        icon: Icons.map_outlined,
                        label: 'Adresse',
                        value: widget.job.address,
                        widthPercentage: 1.0,
                      ),
                      _buildInfoCard(
                        icon: Icons.attach_money,
                        label: 'Salaire',
                        value:
                            '${widget.job.price} € / ${widget.job.pricingType}',
                        widthPercentage: 0.45,
                      ),
                      _buildInfoCard(
                        icon: Icons.schedule,
                        label: 'Horaires',
                        value: widget.job.workHours,
                        widthPercentage: 0.45,
                      ),
                      _buildInfoCard(
                        icon: Icons.timelapse,
                        label: 'Durée',
                        value: widget.job.duration,
                        widthPercentage: 0.45,
                      ),
                      _buildInfoCard(
                        icon: Icons.access_time,
                        label: 'Quotidien',
                        value:
                            '${widget.job.startTime} - ${widget.job.endTime}',
                        widthPercentage: 0.45,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (widget.job.salary != null &&
                      widget.job.salary!.isNotEmpty)
                    _buildInfoCard(
                      icon: Icons.info_outline,
                      label: 'Détails salaire',
                      value: widget.job.salary!,
                      widthPercentage: 1.0,
                    ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.event,
                          label: 'Début',
                          value: DateFormat(
                            'dd/MM/yy',
                          ).format(widget.job.startDate),
                          widthPercentage: 1.0,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.event_available,
                          label: 'Fin',
                          value: DateFormat(
                            'dd/MM/yy',
                          ).format(widget.job.endDate),
                          widthPercentage: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.job.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),

                  if (widget.job.requirements.isNotEmpty) ...[
                    Text(
                      'Exigences',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...widget.job.requirements.map(
                      (req) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppTheme.successColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                req,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  if (widget.job.responsibilities.isNotEmpty) ...[
                    Text(
                      'Responsabilités',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...widget.job.responsibilities.map(
                      (resp) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.arrow_right,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                resp,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  if (widget.job.deadline != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: widget.job.isExpired
                            ? AppTheme.errorColor.withOpacity(0.1)
                            : AppTheme.warningColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: widget.job.isExpired
                                ? AppTheme.errorColor
                                : AppTheme.warningColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.job.isExpired
                                      ? 'Offre expirée'
                                      : 'Date limite',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(
                                  DateFormat(
                                    'dd MMMM yyyy',
                                    'fr_FR',
                                  ).format(widget.job.deadline!),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: !widget.job.isExpired
          ? FloatingActionButton.extended(
              onPressed: _showApplyDialog,
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.send),
              label: const Text('Postuler'),
            )
          : null,
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    double widthPercentage = 0.45,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * widthPercentage - 24,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 24),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}