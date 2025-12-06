import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';

class DealerCampaignPage extends StatefulWidget {
  const DealerCampaignPage({super.key});

  @override
  State<DealerCampaignPage> createState() => _DealerCampaignPageState();
}

class _DealerCampaignPageState extends State<DealerCampaignPage> {
  final SupabaseDealerService _dealerService = SupabaseDealerService();
  List<Map<String, dynamic>> _campaigns = [];
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final dealerId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final campaigns = await _dealerService.fetchCampaigns(dealerId);
    final products = await _dealerService.fetchProducts(dealerId);
    setState(() {
      _campaigns = campaigns;
      _products = products;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          "Kampanyalar",
          style: GoogleFonts.interTight(
            textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        backgroundColor: white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _campaigns.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _campaigns.length,
                itemBuilder: (context, index) {
                  return _buildCampaignCard(_campaigns[index]);
                },
              ),
            ),
      floatingActionButton: _campaigns.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showAddCampaignFlow(),
              backgroundColor: teal,
              icon: const Icon(Icons.add, color: white),
              label: Text(
                'Yeni Kampanya',
                style: GoogleFonts.interTight(
                  color: white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.campaign_outlined, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 24),
          Text(
            'Henüz Kampanya Oluşturulmadı',
            style: GoogleFonts.interTight(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Müşterilerinize özel kampanyalar oluşturarak\nsatışlarınızı artırın.',
            textAlign: TextAlign.center,
            style: GoogleFonts.interTight(
              fontSize: 14,
              color: Colors.grey[500],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddCampaignFlow(),
            icon: const Icon(Icons.add, color: white),
            label: Text(
              'İlk Kampanyanı Oluştur',
              style: GoogleFonts.interTight(
                color: white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: teal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignCard(Map<String, dynamic> campaign) {
    final productIds = List<int>.from(campaign['product_ids'] ?? []);
    final endDate = DateTime.tryParse(campaign['end_date'] ?? '');
    final isExpired = endDate != null && endDate.isBefore(DateTime.now());

    return Card(
      elevation: 4,
      color: white,
      shadowColor: blackSoft,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // You can navigate to a detail page here if you want.
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isExpired ? Colors.grey[200] : teal,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      campaign['title'] ?? 'Başlıksız Kampanya',
                      style: GoogleFonts.interTight(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isExpired ? Colors.grey[700] : white,
                      ),
                    ),
                  ),
                  _buildStatusBadge(isExpired),
                ],
              ),
            ),
            // Subtitle and details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campaign['subtitle'] ?? 'Açıklama yok.',
                    style: GoogleFonts.interTight(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: blackSoft),
                  const SizedBox(height: 16),

                  // Details: End date and product count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDetailItem(
                        Icons.calendar_today_outlined,
                        'Bitiş Tarihi',
                        endDate != null
                            ? "${endDate.day}/${endDate.month}/${endDate.year}"
                            : "N/A",
                      ),
                      _buildDetailItem(
                        Icons.inventory_2_outlined,
                        'Ürün Sayısı',
                        '${productIds.length} adet',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => _showEditCampaignFlow(campaign),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Düzenle'),
                        style: TextButton.styleFrom(
                          foregroundColor: black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _showDeleteConfirmation(campaign),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Sil'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isExpired) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isExpired ? Colors.grey[400] : white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isExpired ? 'SÜRESİ DOLDU' : 'AKTİF',
        style: GoogleFonts.interTight(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: isExpired ? white : teal,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.interTight(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.interTight(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Yeni kampanya ekleme akışı - Adım adım
  void _showAddCampaignFlow() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _AddCampaignFlow(
          products: _products,
          onComplete: () {
            _loadData();
          },
        ),
      ),
    );
  }

  // Kampanya düzenleme akışı
  void _showEditCampaignFlow(Map<String, dynamic> campaign) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _AddCampaignFlow(
          products: _products,
          existingCampaign: campaign,
          onComplete: () {
            _loadData();
          },
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> campaign) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Kampanyayı Sil',
              style: GoogleFonts.interTight(
                fontWeight: FontWeight.bold,
                color: black,
              ),
            ),
          ],
        ),
        content: Text(
          'Bu kampanyayı silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
          style: GoogleFonts.inter(color: textGrey, fontSize: 15),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: borderGrey),
                    ),
                  ),
                  child: Text(
                    'İptal',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: black,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await _dealerService.deleteCampaign(
                      campaign['id'],
                    );

                    if (context.mounted) {
                      Navigator.pop(context);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Kampanya başarıyla silindi'),
                            backgroundColor: teal,
                          ),
                        );
                        _loadData();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Bir hata oluştu'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Sil',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Kampanya ekleme/düzenleme akışı - Ayrı sayfa
class _AddCampaignFlow extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final Map<String, dynamic>? existingCampaign;
  final VoidCallback onComplete;

  const _AddCampaignFlow({
    required this.products,
    this.existingCampaign,
    required this.onComplete,
  });

  @override
  State<_AddCampaignFlow> createState() => _AddCampaignFlowState();
}

class _AddCampaignFlowState extends State<_AddCampaignFlow> {
  final PageController _pageController = PageController();
  final SupabaseDealerService _dealerService = SupabaseDealerService();

  // Step 1: Product selection
  List<int> _selectedProductIds = [];

  // Step 2: Campaign details
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingCampaign != null) {
      _selectedProductIds = List<int>.from(
        widget.existingCampaign!['product_ids'] ?? [],
      );
      _titleController.text = widget.existingCampaign!['title'] ?? '';
      _subtitleController.text = widget.existingCampaign!['subtitle'] ?? '';
      _selectedDate =
          DateTime.tryParse(widget.existingCampaign!['end_date'] ?? '') ??
          DateTime.now();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        title: Text(
          widget.existingCampaign != null
              ? 'Kampanyayı Düzenle'
              : 'Yeni Kampanya',
          style: GoogleFonts.interTight(
            textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        backgroundColor: white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: black),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {},
        children: [_buildProductSelectionPage(), _buildCampaignDetailsPage()],
      ),
    );
  }

  // Step 1: Ürün seçimi
  Widget _buildProductSelectionPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            "Ürünleri Seçin",
            style: GoogleFonts.interTight(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: black,
            ),
          ),
          Text(
            "Kampanyaya dahil edilecek ürünleri seçin.",
            style: GoogleFonts.interTight(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Ürün listesi
          Expanded(
            child: widget.products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Henüz ürününüz yok',
                          style: GoogleFonts.interTight(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Kampanya oluşturmak için önce ürün eklemelisiniz.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.interTight(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.7,
                        ),
                    itemCount: widget.products.length,
                    itemBuilder: (context, index) {
                      final product = widget.products[index];
                      final productId = product['id'] as int;
                      final isSelected = _selectedProductIds.contains(
                        productId,
                      );

                      return _ProductCard(
                        product: product,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedProductIds.remove(productId);
                            } else {
                              _selectedProductIds.add(productId);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),

          // Devam Et butonu
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedProductIds.isEmpty
                      ? Colors.grey[400]
                      : teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.interTight(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _selectedProductIds.isEmpty
                    ? null
                    : () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      },
                child: const Text("Devam Et", style: TextStyle(color: white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Step 2: Kampanya detayları
  Widget _buildCampaignDetailsPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            "Kampanya Detayları",
            style: GoogleFonts.interTight(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: black,
            ),
          ),
          Text(
            "Kampanyanız için bir başlık, açıklama ve bitiş tarihi belirleyin.",
            style: GoogleFonts.interTight(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Başlık
                  _buildTextField(
                    controller: _titleController,
                    hintText: "Kampanya Başlığı",
                    icon: Icons.title,
                  ),
                  const SizedBox(height: 16),

                  // Açıklama
                  _buildTextField(
                    controller: _subtitleController,
                    hintText: "Kampanya Açıklaması",
                    icon: Icons.description_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Tarih seçici
                  _buildDatePicker(),
                  const SizedBox(height: 24),

                  // Seçili ürünler özeti
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: tealLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tealMediumLow),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: teal,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${_selectedProductIds.length} ürün kampanyaya dahil edildi.',
                            style: GoogleFonts.interTight(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Butonlar
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          },
                    child: Text(
                      "Geri",
                      style: GoogleFonts.interTight(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: GoogleFonts.interTight(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _isLoading ? null : _saveCampaign,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            widget.existingCampaign != null
                                ? "Güncelle"
                                : "Kaydet",
                            style: const TextStyle(color: white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      cursorColor: teal,
      style: GoogleFonts.interTight(fontSize: 14, color: black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.interTight(color: Colors.grey[500]),
        prefixIcon: Icon(icon, color: Colors.grey[500], size: 20),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: teal,
                  onPrimary: white,
                  onSurface: black,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(foregroundColor: teal),
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          setState(() => _selectedDate = date);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              color: Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 16),
            Text(
              'Bitiş Tarihi: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: GoogleFonts.interTight(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: black,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCampaign() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kampanya başlığı gerekli')));
      return;
    }

    setState(() => _isLoading = true);

    bool success;
    if (widget.existingCampaign != null) {
      // Güncelleme
      success = await _dealerService.updateCampaign(
        widget.existingCampaign!['id'],
        _titleController.text.trim(),
        _subtitleController.text.trim(),
        _selectedProductIds,
        _selectedDate,
      );
    } else {
      // Yeni ekleme
      final dealerId = Supabase.instance.client.auth.currentUser?.id ?? '';
      success = await _dealerService.addCampaign(
        dealerId,
        _titleController.text.trim(),
        _subtitleController.text.trim(),
        _selectedProductIds,
        _selectedDate,
      );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingCampaign != null
                  ? 'Kampanya başarıyla güncellendi'
                  : 'Kampanya başarıyla oluşturuldu',
            ),
            backgroundColor: teal,
          ),
        );
        widget.onComplete();
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isSelected,
    required this.onTap,
  });

  final Map<String, dynamic> product;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? teal : Colors.grey[200]!,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? tealSoft : blackVeryLow,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      product["image_url"],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: surfaceColor,
                        child: const Icon(
                          Icons.image_not_supported_rounded,
                          color: textGrey,
                          size: 32,
                        ),
                      ),
                    ),
                    // Selection Overlay
                    if (isSelected)
                      Container(
                        color: tealMedium,
                        child: const Center(
                          child: Icon(
                            Icons.check_circle,
                            color: white,
                            size: 48,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Content Section
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  product["title"],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.interTight(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: black,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
