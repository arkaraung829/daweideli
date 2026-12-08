import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// C1b — one-time phone capture after first Google sign-in.
/// Google gives identity; a phone is still needed (drivers call it).
class AddPhoneScreen extends StatefulWidget {
  const AddPhoneScreen({super.key});
  @override
  State<AddPhoneScreen> createState() => _AddPhoneScreenState();
}

class _AddPhoneScreenState extends State<AddPhoneScreen> {
  final _controller = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    final phone = _controller.text.trim();
    if (phone.length < 7) return;
    setState(() => _saving = true);
    await context.read<AuthProvider>().savePhone('+95$phone');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('One last thing')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text('Add your phone number',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const Text('Drivers call this to reach you about pickups.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixText: '🇲🇲 +95  ',
                hintText: '9 xxx xxx xxx',
                border: const OutlineInputBorder(),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        splashRadius: 18,
                        onPressed: () => setState(_controller.clear),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? '...' : 'သိမ်းမည် · Save & continue'),
            ),
          ],
        ),
      ),
    );
  }
}
