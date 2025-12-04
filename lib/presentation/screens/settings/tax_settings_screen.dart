import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/tax_settings_service.dart';
import '../../widgets/common/custom_button.dart';

class TaxSettingsScreen extends StatefulWidget {
  const TaxSettingsScreen({Key? key}) : super(key: key);

  @override
  State<TaxSettingsScreen> createState() => _TaxSettingsScreenState();
}

class _TaxSettingsScreenState extends State<TaxSettingsScreen> {
  final _taxSettingsService = TaxSettingsService();
  final _labelController = TextEditingController();
  
  bool _taxEnabled = true;
  double _taxPercentage = 10.0;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final settings = await _taxSettingsService.getTaxSettings();
      
      setState(() {
        _taxEnabled = settings.enabled;
        _taxPercentage = settings.percentage;
        _labelController.text = settings.label;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load settings: ${e.toString()}';
      });
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);

    try {
      final request = UpdateTaxSettingsRequest(
        enabled: _taxEnabled,
        percentage: _taxPercentage,
        label: _labelController.text.isEmpty ? 'Tax' : _labelController.text,
      );

      await _taxSettingsService.updateTaxSettings(request);

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tax settings saved successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading settings...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: AppColors.error),
                      SizedBox(height: 16),
                      Text(_errorMessage!, style: TextStyle(color: AppColors.error)),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadSettings,
                        icon: Icon(Icons.refresh),
                        label: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Enable Tax Toggle
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calculate,
                              color: _taxEnabled ? AppColors.primary : AppColors.textSecondary,
                              size: 28,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Enable Tax',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _taxEnabled
                                        ? 'Tax will be added to orders'
                                        : 'Tax will not be calculated',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _taxEnabled,
                              onChanged: (value) {
                                setState(() => _taxEnabled = value);
                              },
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Tax Percentage
                      if (_taxEnabled) ...[
                        const Text(
                          'Tax Percentage',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_taxPercentage.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    'Example: ₹${(100 * _taxPercentage / 100).toStringAsFixed(2)} on ₹100',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Slider(
                                value: _taxPercentage,
                                min: 0,
                                max: 30,
                                divisions: 60,
                                label: '${_taxPercentage.toStringAsFixed(1)}%',
                                activeColor: AppColors.primary,
                                onChanged: (value) {
                                  setState(() => _taxPercentage = value);
                                },
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: () => setState(() => _taxPercentage = 5.0),
                                    child: const Text('5%'),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() => _taxPercentage = 10.0),
                                    child: const Text('10%'),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() => _taxPercentage = 12.0),
                                    child: const Text('12%'),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() => _taxPercentage = 18.0),
                                    child: const Text('18%'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Tax Label
                        const Text(
                          'Tax Label',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _labelController,
                          decoration: InputDecoration(
                            hintText: 'e.g., GST, VAT, Sales Tax',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: 'Save Settings',
                          onPressed: _isSaving ? null : _saveSettings,
                          isLoading: _isSaving,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
