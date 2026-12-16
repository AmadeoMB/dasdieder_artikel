import 'package:dasdieder_artikel/controllers/landing_controller.dart';
import 'package:dasdieder_artikel/theme/cetta_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LandingScreen extends StatelessWidget {
  final LandingController controller = Get.put(LandingController());

  LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: _buildContent(context),
        bottomNavigationBar: _buildVersionText(),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(context),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      width: double.infinity,
      height: MediaQuery.sizeOf(context).height * 0.4,
      decoration: BoxDecoration(
        color: CettaColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'landing_title'.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CettaColors.light,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () {
              if (controller.isLoading.value) {
                return const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: CettaColors.secondary,
                  ),
                );
              }
              return _buildResultText(controller.resultText.value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultText(String result) {
    if (result.isEmpty) {
      return const Text(
        '',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: CettaColors.secondary,
        ),
      );
    }

    final parts = result.split(' ');
    final hasArticle = parts.length > 1 &&
        const {'der', 'die', 'das', 'des', 'dem', 'den'}
            .contains(parts.first.toLowerCase());
    final article = hasArticle ? '${parts.first} ' : '';
    final word = hasArticle ? parts.sublist(1).join(' ') : result;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                if (article.isNotEmpty)
                  TextSpan(
                    text: article,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: CettaColors.blue,
                    ),
                  ),
                TextSpan(
                  text: word,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: CettaColors.secondary,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: _textToSpeech(article: article, word: word),
          icon: const Icon(
            Icons.volume_up_rounded,
            color: CettaColors.light,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        _buildTab(),
        _buildTextField(),
        const SizedBox(height: 16),
        _buildTable(),
      ],
    );
  }

  Widget _buildTab() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(controller.tabs.length, (index) {
          final isSelected = controller.selectedTabIndex.value == index;
          return InkWell(
            onTap: () => controller.selectTab(index),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? CettaColors.secondary
                        : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                controller.tabs[index],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? CettaColors.textPrimary
                      : CettaColors.textPrimary.withValues(alpha: 0.5),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTextField() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: controller.textController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => controller.searchArticle(),
        decoration: InputDecoration(
          hintText: 'search_hint'.tr,
          suffixIcon: IconButton(
            icon: const Icon(Icons.search, color: CettaColors.secondary),
            onPressed: () => controller.searchArticle(),
          ),
        ),
      ),
    );
  }

  Widget _buildTable() {
    return Obx(() {
      final entry = controller.currentEntry.value;
      if (entry == null) {
        return const SizedBox();
      }

      final rows = entry.declensionRows;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            color: Colors.transparent,
            child: Table(
              border: TableBorder.all(
                color: CettaColors.border,
                borderRadius: BorderRadius.circular(12),
              ),
              columnWidths: const {
                0: FlexColumnWidth(1.1),
                1: FlexColumnWidth(1.4),
                2: FlexColumnWidth(1.4),
              },
              children: [
                TableRow(
                  decoration: const BoxDecoration(
                    color: CettaColors.primary,
                  ),
                  children: [
                    _buildTableHeaderCell(''),
                    _buildTableHeaderCell('Singular'),
                    _buildTableHeaderCell('Plural'),
                  ],
                ),
                ...rows.asMap().entries.map((item) {
                  final isEven = item.key.isEven;
                  final row = item.value;
                  return TableRow(
                    decoration: BoxDecoration(
                      color: isEven
                          ? Colors.white
                          : CettaColors.background,
                    ),
                    children: [
                      _buildTableCell(row.kasus, isBold: true),
                      _buildTableCell(
                        row.singular,
                        onTap: () => controller.selectDeclension(row.singular),
                      ),
                      _buildTableCell(
                        row.plural,
                        onTap: row.plural == '-'
                            ? null
                            : () => controller.selectDeclension(row.plural),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTableHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: CettaColors.light,
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text, {
    bool isBold = false,
    VoidCallback? onTap,
  }) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          color: CettaColors.textPrimary,
        ),
      ),
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      child: content,
    );
  }

  VoidCallback _textToSpeech({
    required String article,
    required String word,
  }) {
    final phrase = '${article.trim()} ${word.trim()}'.trim();
    return () => controller.speakGerman(phrase);
  }

  Widget _buildVersionText() {
    return Obx(() {
      if (controller.appVersion.value.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        child: Text(
          controller.appVersion.value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: CettaColors.textPrimary.withValues(alpha: 0.5),
          ),
        ),
      );
    });
  }
}