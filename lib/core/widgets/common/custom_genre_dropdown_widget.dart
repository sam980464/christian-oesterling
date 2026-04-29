import 'package:flutter/material.dart';
import 'package:music_swap/core/di/service_locator.dart';
import 'package:music_swap/core/widgets/common/custom_dropdown_widget.dart';
import 'package:music_swap/domain/repositories/i_music_repository.dart';

class CustomGenreDropdown extends StatelessWidget {
  final String label;
  final int index;

  final List<String> allGenres;
  final List<String?> selectedGenres;

  final String? currentValue;
  final bool isRequired;

  final ValueChanged<String?> onChanged;

  const CustomGenreDropdown({
    super.key,
    required this.label,
    required this.index,
    required this.allGenres,
    required this.selectedGenres,
    required this.currentValue,
    required this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final musicRepo = sl<IMusicRepository>();
    

    final filteredGenres = musicRepo.getFilteredGenres(
      allGenres: allGenres,
      selectedGenres: selectedGenres,
      currentValue: currentValue,
    );

    final safeValue =
    filteredGenres.contains(currentValue) ? currentValue : null;

    return CustomDropdownField<String>(
      label: label,
      value: safeValue,

      hintText: "Genre auswählen",

      isRequired: isRequired,
      items: filteredGenres
          .map(
            (g) => DropdownMenuItem<String>(
              value: g,
              child: Text(g),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}
