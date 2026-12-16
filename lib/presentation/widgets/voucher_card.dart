import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/voucher_model.dart';
import '../providers/voucher_provider.dart';

class VoucherCard extends ConsumerWidget {
  final VoucherModel voucher;
  const VoucherCard({Key? key, required this.voucher}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedVouchersProvider).maybeWhen(
      data: (l) => l.any((v) => v.id == voucher.id),
      orElse: () => false,
    );
    final pc = const Color(0xFFFE2C55);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: pc.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(voucher.category, style: TextStyle(color: pc, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, color: saved ? pc : Colors.grey),
                  onPressed: () {
                    ref.read(savedVouchersProvider.notifier).toggleSave(voucher);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? 'Đã xóa' : 'Đã lưu!')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(voucher.discountText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(voucher.title, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300, style: BorderStyle.dashed)),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MÃ', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                      Text(voucher.code, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: pc)),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('ĐIỀU KIỆN', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                      Text(voucher.minSpend == 0 ? '0Đ' : '${voucher.minSpend.toStringAsFixed(0)}đ', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text('HSD: ${voucher.expiryDate}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: pc, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 10)),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: voucher.code));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã chép: ${voucher.code}'), backgroundColor: Colors.green));
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('SAO CHÉP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.black87, side: BorderSide(color: Colors.grey.shade400), padding: const EdgeInsets.symmetric(vertical: 10)),
                    onPressed: () async {
                      final url = voucher.affiliateUrl;
                      final uri = Uri.parse(url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        await launchUrl(Uri.parse('https://www.tiktok.com'), mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('MỞ TIKTOK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
